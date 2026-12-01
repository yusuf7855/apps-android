import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart' as sb;
import 'package:sleep_app/config.dart';
import 'package:sleep_app/data/models.dart';
import 'package:sleep_app/demo.dart';
import 'package:sleep_app/l10n/gen/app_localizations.dart';
import 'package:sleep_app/routes.dart';
import 'package:sleep_app/services/sleep_reminders.dart';
import 'package:sleep_app/state/providers.dart';
import 'package:sleep_app/ui/moon.dart';
import 'package:sleep_app/ui/night_sheet.dart';
import 'package:sleep_app/ui/widgets.dart';

Future<CoreServices> _services(WidgetTester tester) async {
  late CoreServices services;
  await tester.runAsync(() async {
    services = await CoreServices.create(
      sleepConfig,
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
        appRoutesProvider.overrideWithValue(sleepRoutes),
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

Future<void> _tap(WidgetTester tester, Finder finder, [int frames = 8]) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await _pump(tester, frames);
}

/// Scrolls the visible page (lazy slivers) until [finder] is built.
Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    300,
    scrollable: find
        .byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        )
        .first,
  );
  await _pump(tester, 2);
}

Future<Set<int>> _pending(WidgetTester tester, CoreServices services) async =>
    (await tester.runAsync(services.notifications.pendingIds))!;

/// Writes nights straight into the database.
Future<void> _seed(
  WidgetTester tester,
  CoreServices services,
  List<Night> nights,
) => tester.runAsync(
  () =>
      SleepRepository(services.db).nights
          .putAll({for (final n in nights) n.id: n}),
);

Finder _quality(String label, {Type within = QualityPicker}) =>
    find.descendant(of: find.byType(within), matching: find.text(label));

Finder _tag(String label) => find.widgetWithText(TagChip, label);

/// A finished night that ended a minute ago (still today) after [length].
/// Whole milliseconds, like the database keeps them.
Night _endedJustNow(String id, Duration length, {int? quality}) {
  final now = DateTime.fromMillisecondsSinceEpoch(
    DateTime.now().millisecondsSinceEpoch,
  );
  var wake = now.subtract(const Duration(minutes: 1));
  if (!Dates.isSameDay(wake, now)) wake = now;
  return Night(
    id: id,
    bedtime: wake.subtract(length),
    wake: wake,
    quality: quality,
    tags: const ['caffeine'],
    note: 'Neighbours had a party',
  );
}

void main() {
  testWidgets('going to bed → woke up → quality and tags → history', (
    tester,
  ) async {
    final services = await _services(tester);
    final container = await _launch(tester, services);

    expect(find.text('Going to bed'), findsOneWidget);
    expect(find.text('Target bedtime'), findsOneWidget);
    // The bedtime reminder and morning nudge are on by default.
    expect(await _pending(tester, services), isNotEmpty);

    // An accidental tap: going to bed and up again at once is discarded.
    await _tap(tester, find.text('Going to bed'));
    expect(container.read(openNightProvider), isNotNull);
    await _tap(tester, find.text('Woke up'));
    expect(find.text('That was quick'), findsOneWidget);
    await _tap(tester, find.text('Discard night'));
    expect(container.read(allNightsProvider), isEmpty);
    expect(find.text('Going to bed'), findsOneWidget);
    await _pump(tester, 40); // let the snackbar go

    // Tonight, for real.
    await _tap(tester, find.text('Going to bed'));
    final open = container.read(openNightProvider)!;
    expect(find.textContaining('Asleep since'), findsOneWidget);
    expect(find.text('Woke up'), findsOneWidget);
    expect(
      (await _events(tester, services)).where((e) => e.$1 == 'bedtime_start'),
      hasLength(2),
    );
    // The night passes: 7.5 hours earlier.
    await tester.runAsync(
      () => SleepRepository(services.db).save(
        open.copyWith(
          bedtime: open.bedtime.subtract(const Duration(hours: 7, minutes: 30)),
        ),
      ),
    );
    await _pump(tester, 4);

    await _tap(tester, find.text('Woke up'), 12);
    final woke = container.read(pastNightsProvider).single;
    expect(woke.id, open.id);
    expect(woke.duration().inMinutes, inInclusiveRange(450, 451));
    expect(find.text('How did you sleep?'), findsOneWidget);
    expect(find.textContaining('under your goal'), findsOneWidget);

    // Quality and tags are saved as you tap; the note on Done.
    await _tap(tester, _quality('Good'));
    await _tap(tester, _tag('Exercise'));
    await _tap(tester, _tag('Screen in bed'));
    final mid = container.read(pastNightsProvider).single;
    expect(mid.quality, 4);
    expect(mid.tags, ['exercise', 'screen']);
    await tester.enterText(find.byType(TextField), 'Read before sleep');
    await _tap(tester, find.text('Done'), 12);
    expect(find.text('How did you sleep?'), findsNothing);
    final night = container.read(pastNightsProvider).single;
    expect(night.note, 'Read before sleep');
    expect(night.dayKey, Dates.dayKey(DateTime.now()));

    // Analytics know a night was logged, never what it said.
    final logged = (await _events(
      tester,
      services,
    )).where((e) => e.$1 == 'night_logged').toList();
    expect(logged.single.$2, {'has_note': true, 'tag_count': 2});

    // Shown as last night…
    expect(find.text('Last night'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(NightTile),
        matching: find.text('Read before sleep'),
      ),
      findsOneWidget,
    );

    // …in the history…
    await tester.tap(find.text('History'));
    await _pump(tester, 16);
    final tile = find.byType(NightTile);
    expect(tile, findsOneWidget);
    expect(
      find.descendant(of: tile, matching: find.textContaining('Exercise')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: tile, matching: find.text('7 h 30 min')),
      findsOneWidget,
    );

    // …and in the insights.
    await tester.tap(find.text('Insights'));
    await _pump(tester, 20);
    expect(find.text('Average sleep'), findsOneWidget);
    expect(find.text('7 h 30 min'), findsOneWidget);
    expect(find.text('1 night'), findsOneWidget); // logged in a row
    final events = await _events(tester, services);
    expect(events.where((e) => e.$1 == 'insights_open'), hasLength(1));

    await _unmount(tester);
  });

  testWidgets('edit a night, delete it and undo', (tester) async {
    final services = await _services(tester);
    final original = _endedJustNow('a', const Duration(hours: 6), quality: 2);
    await _seed(tester, services, [original]);
    final container = await _launch(tester, services);

    expect(find.text('Last night'), findsOneWidget);
    await _tap(tester, find.byType(NightTile));
    expect(find.text('Edit night'), findsOneWidget);
    await _tap(tester, _quality('Okay', within: NightSheet));
    await _tap(tester, _tag('Alcohol'));
    await _tap(tester, find.text('Save'), 12);
    expect(find.text('Edit night'), findsNothing);
    expect(find.text('Night updated'), findsOneWidget);
    final edited = container.read(pastNightsProvider).single;
    expect(edited.quality, 3);
    expect(edited.tags, ['caffeine', 'alcohol']);
    expect(edited.note, 'Neighbours had a party');
    // Untouched wheels keep the exact times.
    expect(edited.bedtime, original.bedtime);
    expect(edited.wake, original.wake);
    final props = (await _events(
      tester,
      services,
    )).firstWhere((e) => e.$1 == 'night_edited').$2;
    expect(props, {'has_note': true, 'tag_count': 2});

    // Delete (confirmed), then undo after the toast has gone.
    await _pump(tester, 40);
    await _tap(tester, find.byType(NightTile));
    await _tap(tester, find.text('Delete night'));
    expect(find.text('Delete this night?'), findsOneWidget);
    await _tap(tester, find.text('Delete'), 12);
    expect(container.read(allNightsProvider), isEmpty);
    expect(find.text('Night deleted'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await _pump(tester, 10);
    expect(container.read(pastNightsProvider).single, edited);

    await _unmount(tester);
  });

  testWidgets('log a missed night from the history', (tester) async {
    final services = await _services(tester);
    final container = await _launch(tester, services);
    await tester.tap(find.text('History'));
    await _pump(tester, 12);
    expect(find.text('No nights yet'), findsOneWidget);
    await _tap(tester, find.byTooltip('Log a night'), 12);
    expect(find.text('Log a night'), findsWidgets);
    // One day back the whole night is in the past, so the wheels show the
    // usual (target) times, 23:00 → 07:00, whatever the time is now (last
    // night's would stop at "now" before 07:00).
    await _tap(tester, find.byTooltip('Previous day'));
    expect(find.text('8 h'), findsWidgets);
    await _tap(tester, _quality('Great', within: NightSheet));
    await _tap(tester, find.text('Save'), 12);
    final night = container.read(pastNightsProvider).single;
    // Offered: last night (or, before 05:00, the one before); then one
    // day back.
    final day = Dates.addDays(
      missedNightDay(DateTime.now(), loggedToday: false),
      -1,
    );
    expect(night.dayKey, Dates.dayKey(day));
    expect(night.wake, day.copyWith(hour: 7));
    expect(night.bedtime, Dates.addDays(day, -1).copyWith(hour: 23));
    expect(night.quality, 5);
    expect(find.byType(NightTile), findsOneWidget);
    final logged = (await _events(
      tester,
      services,
    )).firstWhere((e) => e.$1 == 'night_logged').$2;
    expect(logged, {'has_note': false, 'tag_count': 0, 'manual': true});
    await _unmount(tester);
  });

  testWidgets('longer ranges and "what affects your sleep" are premium', (
    tester,
  ) async {
    final services = await _services(tester);
    await _seed(tester, services, [
      _endedJustNow('a', const Duration(hours: 7), quality: 3),
    ]);
    final container = await _launch(tester, services);
    expect(container.read(rangeUnlockedProvider(InsightRange.week)), isTrue);
    expect(container.read(rangeUnlockedProvider(InsightRange.month)), isFalse);

    await tester.tap(find.text('Insights'));
    await _pump(tester, 16);
    for (final range in ['30 days', '90 days']) {
      await _tap(tester, find.text(range), 20);
      expect(find.text('Unlock Premium'), findsOneWidget, reason: range);
      await tester.tap(find.byTooltip('Close'));
      await _pump(tester, 20);
    }
    await _scrollTo(tester, find.text('Unlock'));
    expect(find.text('See what affects your sleep'), findsOneWidget);
    await tester.tap(find.text('Unlock'));
    await _pump(tester, 20);
    expect(find.text('Unlock Premium'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await _pump(tester, 20);

    // Premium: everything opens.
    await tester.runAsync(() => services.purchases.debugSetPremium(true));
    await _pump(tester, 4);
    expect(container.read(impactsUnlockedProvider), isTrue);
    await tester.scrollUntilVisible(
      find.text('90 days'),
      -300,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first,
    );
    await _tap(tester, find.text('90 days'), 12);
    expect(find.text('Unlock Premium'), findsNothing);
    expect(find.text('See what affects your sleep'), findsNothing);
    expect(find.byIcon(Icons.lock_rounded), findsNothing);

    await _unmount(tester);
  });

  testWidgets('hitting the goal three nights in a row celebrates', (
    tester,
  ) async {
    final services = await _services(tester);
    final today = Dates.today();
    final now = DateTime.now();
    await _seed(tester, services, [
      for (var back = 1; back <= 2; back++)
        Night(
          id: 'd$back',
          bedtime: Dates.addDays(today, -back - 1).copyWith(hour: 22),
          wake: Dates.addDays(today, -back).copyWith(hour: 7),
          quality: 4,
        ),
      // In bed since 8 h 20 min ago.
      Night(
        id: 'open',
        bedtime: now.subtract(const Duration(hours: 8, minutes: 20)),
      ),
    ]);
    final container = await _launch(tester, services);
    expect(container.read(goalStreakProvider), 2);
    expect(find.textContaining('of your goal'), findsNothing);
    expect(find.text('Goal reached'), findsOneWidget); // on the ring

    await _tap(tester, find.text('Woke up'), 6);
    expect(container.read(goalStreakProvider), 3);
    expect(find.text('3 nights in a row on goal! 🎉'), findsOneWidget);
    final milestone = (await _events(
      tester,
      services,
    )).firstWhere((e) => e.$1 == 'goal_streak').$2;
    expect(milestone, {'nights': 3});
    await _tap(tester, _quality('Great'));
    await _tap(tester, find.text('Done'));
    expect(container.read(lastNightProvider)!.quality, 5);

    await _unmount(tester);
  });

  testWidgets('a forgotten "Woke up" asks for the time', (tester) async {
    final services = await _services(tester);
    final bed = Dates.addDays(Dates.today(), -2).copyWith(hour: 23);
    await _seed(tester, services, [Night(id: 'open', bedtime: bed)]);
    final container = await _launch(tester, services);
    await _tap(tester, find.text('Woke up'), 12);
    expect(find.text('When did you wake up?'), findsOneWidget);
    await _tap(tester, find.text('Save'), 12);
    final night = container.read(pastNightsProvider).single;
    expect(container.read(openNightProvider), isNull);
    // The usual wake-up (07:00) the morning after going to bed.
    expect(night.bedtime, bed);
    expect(night.wake, Dates.addDays(bed, 1).copyWith(hour: 7));
    await _unmount(tester);
  });

  testWidgets('reminder settings drive the scheduled notifications', (
    tester,
  ) async {
    final services = await _services(tester);
    final container = await _launch(tester, services);
    await _pump(tester, 8);
    bool isBedtime(int id) =>
        id >= kBedtimeIdBase && id < kBedtimeIdBase + kReminderDays;
    bool isMorning(int id) =>
        id >= kMorningIdBase && id < kMorningIdBase + kReminderDays;
    var pending = await _pending(tester, services);
    expect(pending.where(isBedtime), isNotEmpty);
    expect(pending.where(isMorning), isNotEmpty);
    expect(pending.every((id) => isBedtime(id) || isMorning(id)), isTrue);

    await tester.tap(find.text('Settings'));
    await _pump(tester, 12);
    await _tap(tester, find.text('Bedtime reminder'));
    expect(container.read(profileProvider).bedtimeReminder, isFalse);
    await _pump(tester, 8);
    pending = await _pending(tester, services);
    expect(pending.where(isBedtime), isEmpty);
    expect(pending.where(isMorning), isNotEmpty);

    await _tap(tester, find.text('Morning nudge'));
    await _pump(tester, 8);
    expect(await _pending(tester, services), isEmpty);

    // The goal is part of the profile too.
    await _tap(tester, find.text('Sleep goal'));
    await _tap(tester, find.byTooltip('Less'));
    await _tap(tester, find.text('Save'), 12);
    expect(container.read(profileProvider).goalMinutes, 8 * 60 - 15);

    await _unmount(tester);
  });

  testWidgets('demo data on a small phone, large text, German: no overflow', (
    tester,
  ) async {
    final services = await _services(tester);
    await tester.runAsync(() async {
      await seedSleepDemo(services);
      await services.kv.set('settings_locale', 'de');
    });
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final container = await _launch(tester, services);
    tester.view.physicalSize = const Size(1080, 1920); // 360 × 640
    await _pump(tester, 6);
    // Ten weeks of nights with a streak running into today (once the
    // morning has come).
    expect(container.read(daysProvider).length, greaterThan(55));
    expect(container.read(loggedStreakProvider), greaterThanOrEqualTo(20));

    Future<void> scrollThrough() async {
      final scrollable = find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      );
      for (var i = 0; i < 8; i++) {
        await tester.drag(scrollable.first, const Offset(0, -500));
        await _pump(tester, 3);
      }
    }

    Future<void> scrollBack() async {
      await tester.drag(
        find
            .byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            )
            .first,
        const Offset(0, 6000),
      );
      await _pump(tester, 6);
    }

    await scrollThrough();
    await scrollBack();

    // Asleep: the ring.
    await _tap(tester, find.text('Schlafen gehen'));
    expect(container.read(openNightProvider), isNotNull);
    expect(find.text('Aufgewacht'), findsOneWidget);
    await scrollThrough();
    await scrollBack();
    // Five hours later: the morning panel.
    final open = container.read(openNightProvider)!;
    await tester.runAsync(
      () => SleepRepository(services.db).save(
        open.copyWith(bedtime: open.bedtime.subtract(const Duration(hours: 5))),
      ),
    );
    await _pump(tester, 4);
    await _tap(tester, find.text('Aufgewacht'), 12);
    expect(find.text('Wie hast du geschlafen?'), findsOneWidget);
    await _tap(tester, _quality('Furchtbar'));
    await scrollThrough();
    await scrollBack();

    // The history and the edit sheet with its wheels.
    await tester.tap(find.text('Verlauf').last);
    await _pump(tester, 16);
    await _tap(tester, find.byType(NightTile).first, 12);
    expect(find.text('Nacht bearbeiten'), findsOneWidget);
    await scrollThrough();
    // A sheet taller than this small screen leaves no barrier to tap:
    // close it the way the back gesture does. Scrolling through may have
    // turned a wheel: then back asks first.
    await tester.binding.handlePopRoute();
    await _pump(tester, 12);
    if (find.text('Änderungen verwerfen?').evaluate().isNotEmpty) {
      await _tap(tester, find.text('Verwerfen'), 12);
    }
    expect(find.text('Nacht bearbeiten'), findsNothing);
    await scrollBack();

    for (final tab in ['Verlauf', 'Einblicke', 'Optionen']) {
      await tester.tap(find.text(tab).last);
      await _pump(tester, 16);
      await scrollThrough();
    }
    // Premium insights over 90 days.
    await tester.runAsync(() => services.purchases.debugSetPremium(true));
    await tester.tap(find.text('Einblicke').last);
    await _pump(tester, 12);
    await scrollBack();
    await tester.tap(find.text('90 Tage'));
    await _pump(tester, 12);
    await scrollThrough();

    await _unmount(tester);
  });
}
