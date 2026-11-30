import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_app/config.dart';
import 'package:habit_app/data/habit.dart';
import 'package:habit_app/data/habit_repository.dart';
import 'package:habit_app/l10n/gen/app_localizations.dart';
import 'package:habit_app/routes.dart';
import 'package:habit_app/state/providers.dart';
import 'package:habit_app/ui/reorder_habits_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart' as sb;

const _info = PlatformInfo(
  platform: 'android',
  version: '1.0.0',
  buildNumber: 1,
  osVersion: 'test',
  deviceModel: 'test',
);

Future<CoreServices> _services(WidgetTester tester) async {
  late CoreServices services;
  await tester.runAsync(() async {
    services = await CoreServices.create(
      habitConfig,
      dbFactory: sb.newDatabaseFactoryMemory(),
      platformInfo: _info,
      ads: NoopAdsService(),
      notifications: NoopNotificationService(),
      startTimers: false,
    );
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

void main() {
  testWidgets('onboarding → paywall → create habit → check in', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final services = await _services(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...services.overrides,
          appRoutesProvider.overrideWithValue(habitRoutes),
        ],
        child: const FactoryApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
        ),
      ),
    );
    await _pump(tester);

    // Onboarding is shown on first launch.
    expect(find.text('Build habits that stick'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await _pump(tester, 20);

    // Soft paywall after onboarding (store simulator in debug).
    expect(find.text('Unlock Premium'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await _pump(tester, 20);

    // Empty state → create the first habit.
    expect(find.text('Plant your first habit'), findsOneWidget);
    await tester.tap(find.text('Add habit'));
    await _pump(tester, 20);
    expect(find.text('New habit'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Read a book');
    await tester.tap(find.text('Save'));
    await _pump(tester, 20);

    expect(find.text('Read a book'), findsOneWidget);
    expect(find.text('No streak yet'), findsOneWidget);
    // Reordering needs at least two habits.
    expect(find.byTooltip('Reorder habits'), findsNothing);

    // Check in → streak starts.
    await tester.tap(find.bySemanticsLabel('Mark Read a book as done'));
    await _pump(tester, 20);
    expect(find.text('1-day streak'), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(FactoryApp)),
    );
    final logs = container.read(habitLogsProvider).value!;
    expect(logs.values.single.values.single, 1);

    // Detail page renders (regression: a banner slot used as a Scaffold's
    // bottomNavigationBar once swallowed the whole screen).
    await tester.tap(find.text('Read a book'));
    await _pump(tester, 20);
    expect(find.text('Current streak'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);

    // Unmount so timers/streams are disposed before the test ends.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('reorder habits from the Today header', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final services = await _services(tester);
    final repo = HabitRepository(services.db);
    final created = Dates.addDays(Dates.today(), -3);
    await tester.runAsync(() async {
      // Returning user: onboarding already done.
      await services.kv.set('settings_onboarding_done', true);
      for (final (i, name) in ['Read', 'Walk', 'Stretch'].indexed) {
        await repo.save(
          Habit(
            id: 'h$i',
            name: name,
            emoji: '✅',
            color: 0xFF7C5CFF,
            createdAt: created,
            order: i,
          ),
        );
      }
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...services.overrides,
          appRoutesProvider.overrideWithValue(habitRoutes),
        ],
        child: const FactoryApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
        ),
      ),
    );
    await _pump(tester, 20);

    List<String> todayOrder() {
      final names = ['Read', 'Walk', 'Stretch'];
      return names..sort(
        (a, b) => tester
            .getTopLeft(find.text(a))
            .dy
            .compareTo(tester.getTopLeft(find.text(b)).dy),
      );
    }

    expect(todayOrder(), ['Read', 'Walk', 'Stretch']);

    await tester.tap(find.byTooltip('Reorder habits'));
    await _pump(tester, 10);
    final sheet = find.byType(ReorderHabitsSheet);
    expect(sheet, findsOneWidget);

    // Drag "Read" (first) below "Stretch" (last) by its handle.
    Finder inSheet(String name) =>
        find.descendant(of: sheet, matching: find.text(name));
    final handle = find
        .descendant(of: sheet, matching: find.byIcon(Icons.drag_handle_rounded))
        .first;
    final distance =
        tester.getCenter(inSheet('Stretch')).dy -
        tester.getCenter(inSheet('Read')).dy +
        30;
    final gesture = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(const Duration(milliseconds: 50));
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(Offset(0, distance / 10));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await _pump(tester, 10);

    // Persisted through the repository…
    final stored = await tester.runAsync(() => repo.habits.getAll());
    stored!.sort((a, b) => a.order.compareTo(b.order));
    expect(stored.map((h) => h.name), ['Walk', 'Stretch', 'Read']);

    // …and reflected on the Today screen once the sheet is closed.
    await tester.tap(find.text('Done'));
    await _pump(tester, 10);
    expect(sheet, findsNothing);
    expect(todayOrder(), ['Walk', 'Stretch', 'Read']);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });
}
