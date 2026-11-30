import 'package:app_core/app_core.dart';
import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:fasting_app/config.dart';
import 'package:fasting_app/l10n/gen/app_localizations.dart';
import 'package:fasting_app/routes.dart';
import 'package:fasting_app/services/fasting_notifications.dart';
import 'package:fasting_app/state/providers.dart';
import 'package:fasting_app/ui/edit_fast_sheet.dart';
import 'package:fasting_app/ui/plan_sheet.dart';
import 'package:fasting_app/ui/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart' as sb;

Future<CoreServices> _services(WidgetTester tester) async {
  late CoreServices services;
  await tester.runAsync(() async {
    services = await CoreServices.create(
      fastingConfig,
      dbFactory: sb.newDatabaseFactoryMemory(),
      platformInfo: const PlatformInfo(
        platform: 'android',
        version: '1.0.0',
        buildNumber: 1,
        osVersion: 'test',
        deviceModel: 'test',
      ),
      ads: NoopAdsService(),
      notifications: NoopNotificationService(),
      startTimers: false,
    );
    // Returning user: onboarding already done.
    await services.kv.set('settings_onboarding_done', true);
  });
  return services;
}

/// Lets real async work (database I/O) finish, then advances frames.
/// The UI has endless ambient animations, so never pumpAndSettle.
Future<void> _pump(WidgetTester tester, [int frames = 12]) async {
  for (var i = 0; i < frames; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<ProviderContainer> _launch(
  WidgetTester tester,
  CoreServices services,
) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...services.overrides,
        appRoutesProvider.overrideWithValue(fastingRoutes),
      ],
      child: const FactoryApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
      ),
    ),
  );
  await _pump(tester, 20);
  return ProviderScope.containerOf(tester.element(find.byType(FactoryApp)));
}

/// Unmounts the app so timers/streams are disposed before the test ends.
Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 1));
}

/// Analytics events queued locally (name → props), oldest first.
Future<List<(String, Map<String, Object?>)>> _events(
  WidgetTester tester,
  CoreServices services,
) async {
  final records = await tester.runAsync(
    () => sb.intMapStoreFactory
        .store('analytics_queue')
        .find(services.db.database),
  );
  return [
    for (final r in records!)
      (
        r.value['n']! as String,
        Map<String, Object?>.from(r.value['p']! as Map),
      ),
  ];
}

Future<Set<int>> _pending(WidgetTester tester, CoreServices services) async =>
    (await tester.runAsync(services.notifications.pendingIds))!;

void main() {
  testWidgets('start → edit start → end → appears in history', (tester) async {
    final services = await _services(tester);
    final container = await _launch(tester, services);

    expect(find.text('Ready to fast?'), findsOneWidget);
    expect(find.text('16:8'), findsWidgets);

    // Start.
    await tester.tap(find.text('Start fasting'));
    await _pump(tester, 12);
    expect(find.text("You're fasting"), findsOneWidget);
    final started = container.read(runningFastProvider)!;
    expect(started.target, const Duration(hours: 16));
    expect(find.text('End fast'), findsOneWidget);
    // Goal alert scheduled (debounced sync).
    expect(await _pending(tester, services), {alertId(FastingAlert.complete)});

    // Forgot to tap start: move it 17 hours back.
    await tester.tap(find.text('Edit start time'));
    await _pump(tester, 8);
    final sheet = find.byType(EditFastSheet);
    expect(sheet, findsOneWidget);
    final picker = tester.widget<cupertino.CupertinoDatePicker>(
      find.descendant(
        of: sheet,
        matching: find.byType(cupertino.CupertinoDatePicker),
      ),
    );
    // The wheel works in whole minutes.
    final now = DateTime.now();
    final newStart = DateTime(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute,
    ).subtract(const Duration(hours: 17));
    picker.onDateTimeChanged(newStart);
    await tester.pump();
    expect(
      find.descendant(of: sheet, matching: find.textContaining('17 h')),
      findsOneWidget,
    );
    await tester.tap(find.descendant(of: sheet, matching: find.text('Save')));
    // Up to a second for the next tick, then the toast swap.
    await _pump(tester, 20);
    expect(sheet, findsNothing);
    final edited = container.read(runningFastProvider)!;
    expect(edited.id, started.id);
    expect(edited.start, newStart);
    // The goal was crossed while the screen was open: celebration.
    expect(find.text('Goal reached! 🎉'), findsOneWidget);
    expect(find.text('You reached your 16 h goal! 🎉'), findsOneWidget);
    // Goal time is in the past now: nothing left to schedule.
    expect(await _pending(tester, services), isEmpty);

    // End: the goal is reached, so no confirmation.
    await tester.tap(find.text('End fast'));
    await _pump(tester, 30);
    expect(container.read(runningFastProvider), isNull);
    final done = container.read(lastFastProvider)!;
    expect(done.id, started.id);
    expect(done.completed, isTrue);
    expect(done.elapsed().inHours, 17);
    expect(find.textContaining('Fast complete: 17 h'), findsOneWidget);
    expect(find.text('Eating window'), findsWidgets);
    // Next: a reminder when the 8-hour eating window closes.
    expect(await _pending(tester, services), {alertId(FastingAlert.start)});

    final events = await _events(tester, services);
    expect(events.firstWhere((e) => e.$1 == 'fast_start').$2, {'plan': '16:8'});
    final end = events.firstWhere((e) => e.$1 == 'fast_end').$2;
    expect(end['completed'], isTrue);
    expect(end['hours'], closeTo(17, 0.1));

    // History lists it with its stats.
    await tester.tap(find.text('History'));
    await _pump(tester, 20);
    expect(find.text('Current streak'), findsOneWidget);
    expect(find.text('1 day'), findsOneWidget);
    await tester.ensureVisible(find.byType(FastTile, skipOffstage: false));
    await _pump(tester, 4);
    final tile = find.byType(FastTile);
    expect(tile, findsOneWidget);
    expect(
      find.descendant(of: tile, matching: find.textContaining('17 h')),
      findsOneWidget,
    );

    // Edit sheet from history: delete, then undo.
    await tester.tap(tile);
    await _pump(tester, 8);
    expect(find.text('Edit fast'), findsOneWidget);
    await tester.tap(find.text('Delete fast'));
    await _pump(tester, 6);
    expect(find.text('Delete this fast?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await _pump(tester, 10);
    expect(container.read(pastFastsProvider), isEmpty);
    expect(find.text('Fast deleted'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await _pump(tester, 10);
    expect(container.read(pastFastsProvider).single.id, started.id);

    await _unmount(tester);
  });

  testWidgets('ending early asks first and is saved as not completed', (
    tester,
  ) async {
    final services = await _services(tester);
    final container = await _launch(tester, services);

    await tester.tap(find.text('Start fasting'));
    await _pump(tester, 12);
    await tester.tap(find.text('End fast'));
    await _pump(tester, 6);
    expect(find.text('End your fast early?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await _pump(tester, 6);
    expect(container.read(runningFastProvider), isNotNull);

    await tester.tap(find.text('End fast'));
    await _pump(tester, 6);
    await tester.tap(find.widgetWithText(TextButton, 'End fast'));
    await _pump(tester, 12);
    expect(container.read(runningFastProvider), isNull);
    expect(container.read(lastFastProvider)!.completed, isFalse);
    expect(find.textContaining('Fast ended after'), findsOneWidget);
    final events = await _events(tester, services);
    expect(events.firstWhere((e) => e.$1 == 'fast_end').$2['completed'], false);

    // Free users get 7 days of stats; longer ranges open the paywall.
    await tester.tap(find.text('History'));
    await _pump(tester, 20);
    expect(find.text('0%'), findsNothing);
    expect(find.text('0% (0/1)'), findsOneWidget);
    await tester.tap(find.text('30 days'));
    await _pump(tester, 20);
    expect(find.text('Unlock Premium'), findsOneWidget);

    await _unmount(tester);
  });

  testWidgets('premium plans go to the paywall; premium can switch', (
    tester,
  ) async {
    final services = await _services(tester);
    final container = await _launch(tester, services);

    await tester.tap(find.byTooltip('Change plan'));
    await _pump(tester, 8);
    expect(find.byType(PlanSheet), findsOneWidget);
    expect(find.text('Choose your plan'), findsOneWidget);
    // 18:6 is not in the free set (remote config fasting.freePlans).
    expect(container.read(planUnlockedProvider('18:6')), isFalse);
    expect(container.read(planUnlockedProvider('14:10')), isTrue);
    await tester.tap(find.text('18:6'));
    await _pump(tester, 20);
    expect(find.text('Unlock Premium'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await _pump(tester, 20);
    expect(container.read(activePlanProvider).id, '16:8');

    // A free plan works without premium.
    await tester.tap(find.byTooltip('Change plan'));
    await _pump(tester, 8);
    await tester.tap(find.text('14:10'));
    await _pump(tester, 10);
    expect(container.read(activePlanProvider).id, '14:10');
    expect(find.text('Plan changed to 14:10'), findsOneWidget);

    await tester.runAsync(() => services.purchases.debugSetPremium(true));
    await _pump(tester, 4);

    // Premium: start a fast, then switch to 18:6 → the running goal follows.
    await tester.tap(find.text('Start fasting'));
    await _pump(tester, 12);
    await tester.tap(find.byTooltip('Change plan'));
    await _pump(tester, 8);
    await tester.tap(find.text('18:6'));
    await _pump(tester, 12);
    expect(container.read(activePlanProvider).id, '18:6');
    expect(
      container.read(runningFastProvider)!.target,
      const Duration(hours: 18),
    );
    final stored = await tester.runAsync(
      () => container.read(fastingRepositoryProvider).profile.get('me'),
    );
    expect(stored!.planId, '18:6');
    final events = await _events(tester, services);
    expect(
      [
        for (final e in events)
          if (e.$1 == 'plan_change') e.$2['plan'],
      ],
      ['14:10', '18:6'],
    );

    await _unmount(tester);
  });
}
