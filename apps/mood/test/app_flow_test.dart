import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mood_app/config.dart';
import 'package:mood_app/data/models.dart';
import 'package:mood_app/demo.dart';
import 'package:mood_app/l10n/gen/app_localizations.dart';
import 'package:mood_app/routes.dart';
import 'package:mood_app/services/mood_reminders.dart';
import 'package:mood_app/state/providers.dart';
import 'package:mood_app/ui/entries.dart';
import 'package:mood_app/ui/mood_picker.dart';
import 'package:mood_app/ui/tags.dart';
import 'package:sembast/sembast_memory.dart' as sb;

Future<CoreServices> _services(WidgetTester tester) async {
  late CoreServices services;
  await tester.runAsync(() async {
    services = await CoreServices.create(
      moodConfig,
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
        appRoutesProvider.overrideWithValue(moodRoutes),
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

Finder _face(String label, {Type within = MoodPicker}) =>
    find.descendant(of: find.byType(within), matching: find.text(label));

Future<Set<int>> _pending(WidgetTester tester, CoreServices services) async =>
    (await tester.runAsync(services.notifications.pendingIds))!;

/// Seeds check-ins (newest last) straight into the database.
Future<void> _seed(
  WidgetTester tester,
  CoreServices services,
  List<MoodEntry> entries,
) => tester.runAsync(
  () =>
      MoodRepository(services.db).entries
          .putAll({for (final e in entries) e.id: e}),
);

void main() {
  testWidgets('check in with tags and a note → calendar and insights', (
    tester,
  ) async {
    final services = await _services(tester);
    final container = await _launch(tester, services);

    expect(find.text('How are you feeling?'), findsOneWidget);
    expect(find.text('Tap a face to check in'), findsOneWidget);
    // The daily reminder is on by default.
    expect(await _pending(tester, services), isNotEmpty);

    // One tap saves the check-in.
    await _tap(tester, _face('Good'));
    final saved = container.read(allEntriesProvider).single;
    expect(saved.mood, 4);
    expect(find.textContaining('Nice, glad to hear it'), findsOneWidget);
    expect(find.text('What have you been up to?'), findsOneWidget);

    // Changing your mind while the panel is open edits the same check-in.
    await _tap(tester, _face('Great'));
    expect(container.read(allEntriesProvider).single.mood, 5);
    expect(container.read(allEntriesProvider).single.id, saved.id);

    // Activities are saved as you tap; the note on Done.
    await _tap(tester, find.widgetWithText(TagChip, 'Exercise'));
    await _tap(tester, find.widgetWithText(TagChip, 'Slept well'));
    expect(container.read(allEntriesProvider).single.tags, [
      'exercise',
      'sleep',
    ]);
    await tester.enterText(find.byType(TextField), 'Morning run by the sea');
    await _tap(tester, find.text('Done'), 12);
    expect(find.text('What have you been up to?'), findsNothing);
    final entry = container.read(allEntriesProvider).single;
    expect(entry.note, 'Morning run by the sea');
    expect(entry.tags, ['exercise', 'sleep']);

    // Analytics know a check-in happened, never what it said.
    final logged = (await _events(
      tester,
      services,
    )).where((e) => e.$1 == 'mood_logged').toList();
    expect(logged.single.$2, {'has_note': true, 'tag_count': 2});
    // Today's reminder is skipped now that there is a check-in.
    final pending = await _pending(tester, services);
    expect(pending.length, lessThan(kReminderDays));

    // It is listed under Today.
    await tester.ensureVisible(find.byType(EntryTile));
    await _pump(tester, 2);
    expect(
      find.descendant(
        of: find.byType(EntryTile),
        matching: find.text('Morning run by the sea'),
      ),
      findsOneWidget,
    );

    // Calendar: in this month's list (and the day in color).
    await tester.tap(find.text('Calendar'));
    await _pump(tester, 16);
    expect(find.text('Check-ins this month'), findsOneWidget);
    final tile = find.byType(EntryTile);
    await tester.ensureVisible(tile);
    await _pump(tester, 4);
    expect(
      find.descendant(of: tile, matching: find.textContaining('Exercise')),
      findsOneWidget,
    );
    expect(find.text('1 / ${daysInMonth(DateTime.now())}'), findsOneWidget);

    // Insights: streak, check-ins, average; tag insights are premium.
    await tester.tap(find.text('Insights'));
    await _pump(tester, 20);
    expect(find.text('Current streak'), findsOneWidget);
    expect(find.text('1 day'), findsNWidgets(2)); // current and best
    expect(find.text('5.0'), findsWidgets);
    final events = await _events(tester, services);
    expect(events.where((e) => e.$1 == 'insights_open'), hasLength(1));
    await _scrollTo(tester, find.text('Find what lifts your mood'));
    await tester.tap(find.text('Unlock'));
    await _pump(tester, 20);
    expect(find.text('Unlock Premium'), findsOneWidget);

    await _unmount(tester);
  });

  testWidgets('edit a check-in, delete it and undo', (tester) async {
    final services = await _services(tester);
    final now = DateTime.now();
    final at = now.subtract(const Duration(minutes: 5));
    await _seed(tester, services, [
      MoodEntry(
        id: 'a',
        at: Dates.isSameDay(at, now) ? at : now,
        mood: 2,
        tags: const ['work'],
        note: 'Long meetings',
      ),
    ]);
    final container = await _launch(tester, services);

    await _tap(tester, find.byType(EntryTile));
    expect(find.text('Edit check-in'), findsOneWidget);
    await _tap(tester, _face('Okay', within: EntrySheet));
    await _tap(tester, find.widgetWithText(TagChip, 'Rest'));
    await _tap(tester, find.text('Save'), 12);
    expect(find.text('Edit check-in'), findsNothing);
    expect(find.text('Check-in updated'), findsOneWidget);
    final edited = container.read(allEntriesProvider).single;
    expect(edited.mood, 3);
    expect(edited.tags, ['work', 'rest']);
    expect(edited.note, 'Long meetings');
    final props = (await _events(
      tester,
      services,
    )).firstWhere((e) => e.$1 == 'entry_edited').$2;
    expect(props, {'has_note': true, 'tag_count': 2});

    // Delete, then undo (after the toast has gone).
    await _pump(tester, 40);
    await _tap(tester, find.byType(EntryTile));
    await _tap(tester, find.text('Delete check-in'), 12);
    expect(container.read(allEntriesProvider), isEmpty);
    expect(find.text('Check-in deleted'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await _pump(tester, 10);
    expect(container.read(allEntriesProvider).single, edited);

    await _unmount(tester);
  });

  testWidgets('older months, longer ranges and more tags lead to the paywall', (
    tester,
  ) async {
    final services = await _services(tester);
    final today = Dates.today();
    final old = Dates.addDays(addMonths(monthOf(today), -3), 9);
    await _seed(tester, services, [
      MoodEntry(
        id: 'old',
        at: old.copyWith(hour: 20),
        mood: 4,
        note: 'Picnic at the lake',
      ),
    ]);
    final container = await _launch(tester, services);
    expect(container.read(monthUnlockedProvider(monthOf(today))), isTrue);
    expect(container.read(monthUnlockedProvider(monthOf(old))), isFalse);

    // Calendar, three months back: the colors are locked…
    await tester.tap(find.text('Calendar'));
    await _pump(tester, 12);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byTooltip('Previous'));
      await _pump(tester, 8);
    }
    final title = DateFormat.yMMMM('en').format(monthOf(old));
    expect(find.text(title), findsOneWidget);
    expect(find.text('See every month in color'), findsOneWidget);
    // The year view and back keeps the month.
    await tester.tap(find.text('Year'));
    await _pump(tester, 10);
    expect(find.text('${today.year}'), findsOneWidget);
    await tester.tap(find.text('Month'));
    await _pump(tester, 10);
    expect(find.text(title), findsOneWidget);
    // …but the check-in itself is still listed.
    await tester.ensureVisible(find.byType(EntryTile));
    await _pump(tester, 2);
    expect(find.text('Picnic at the lake'), findsOneWidget);
    await tester.ensureVisible(find.text('Unlock'));
    await tester.tap(find.text('Unlock'));
    await _pump(tester, 20);
    expect(find.text('Unlock Premium'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await _pump(tester, 20);

    // Insights: 90 days is premium.
    await tester.tap(find.text('Insights'));
    await _pump(tester, 16);
    await tester.tap(find.text('90 days'));
    await _pump(tester, 20);
    expect(find.text('Unlock Premium'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await _pump(tester, 20);

    // Custom activities: three are free (remote config mood.freeTags).
    await tester.runAsync(() async {
      final repo = MoodRepository(services.db);
      for (final name in ['Yoga', 'Tea', 'Garden']) {
        await repo.addTag('🌿', name);
      }
    });
    await _pump(tester, 4);
    expect(container.read(canAddCustomTagProvider), isFalse);
    await tester.tap(find.text('Today'));
    await _pump(tester, 12);
    await _tap(tester, _face('Good'));
    await _tap(tester, find.widgetWithText(TagChip, 'New'), 20);
    expect(find.text('Unlock Premium'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await _pump(tester, 20);

    // Premium: everything opens.
    await tester.runAsync(() => services.purchases.debugSetPremium(true));
    await _pump(tester, 4);
    expect(container.read(monthUnlockedProvider(monthOf(old))), isTrue);
    expect(container.read(canAddCustomTagProvider), isTrue);
    await _tap(tester, find.widgetWithText(TagChip, 'New'), 10);
    expect(find.byType(NewTagSheet), findsOneWidget);

    await _unmount(tester);
  });

  testWidgets('streak milestones: confetti on good days, gentle on hard ones', (
    tester,
  ) async {
    final services = await _services(tester);
    final today = Dates.today();
    await _seed(tester, services, [
      for (var back = 1; back <= 2; back++)
        MoodEntry(
          id: 'd$back',
          at: Dates.addDays(today, -back).copyWith(hour: 21),
          mood: 3,
        ),
    ]);
    final container = await _launch(tester, services);
    expect(container.read(streakProvider), 2);

    await _tap(tester, _face('Bad'), 6);
    expect(container.read(streakProvider), 3);
    expect(
      find.text('3 days of checking in. Be kind to yourself today 💛'),
      findsOneWidget,
    );
    expect(find.text('3-day check-in streak! 🎉'), findsNothing);
    final milestone = (await _events(
      tester,
      services,
    )).firstWhere((e) => e.$1 == 'streak_milestone').$2;
    expect(milestone, {'days': 3});
    await _tap(tester, find.text('Done'));

    // A second check-in the same day is not a new milestone.
    await _tap(tester, _face('Great'), 6);
    expect(find.text('3-day check-in streak! 🎉'), findsNothing);
    expect(container.read(todayEntriesProvider), hasLength(2));

    await _unmount(tester);
  });

  testWidgets('a good-day milestone celebrates', (tester) async {
    final services = await _services(tester);
    final today = Dates.today();
    await _seed(tester, services, [
      for (var back = 1; back <= 6; back++)
        MoodEntry(
          id: 'd$back',
          at: Dates.addDays(today, -back).copyWith(hour: 21),
          mood: 4,
        ),
    ]);
    await _launch(tester, services);
    await _tap(tester, _face('Good'), 6);
    expect(find.text('7-day check-in streak! 🎉'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('reminder setting drives the scheduled notifications', (
    tester,
  ) async {
    final services = await _services(tester);
    final container = await _launch(tester, services);
    expect(await _pending(tester, services), isNotEmpty);
    expect(
      (await _pending(tester, services)).every(
        (id) => id >= kReminderIdBase && id < kReminderIdBase + kReminderDays,
      ),
      isTrue,
    );

    await tester.tap(find.text('Settings'));
    await _pump(tester, 12);
    await _tap(tester, find.text('Daily reminder'));
    expect(container.read(currentProfileProvider).reminderOn, isFalse);
    await _pump(tester, 8);
    expect(await _pending(tester, services), isEmpty);

    await _unmount(tester);
  });

  testWidgets('demo data on a small phone, large text, German: no overflow', (
    tester,
  ) async {
    final services = await _services(tester);
    await tester.runAsync(() async {
      await seedMoodDemo(services);
      await services.kv.set('settings_locale', 'de');
    });
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _launch(tester, services);
    tester.view.physicalSize = const Size(1080, 1920); // 360 × 640
    await _pump(tester, 6);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(FactoryApp)),
    );
    // Ten weeks of check-ins with a streak running into today.
    expect(container.read(daysProvider).length, greaterThan(55));
    expect(container.read(streakProvider), greaterThanOrEqualTo(25));
    expect(container.read(todayEntriesProvider), isNotEmpty);

    Future<void> scrollThrough() async {
      final scrollable = find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      );
      for (var i = 0; i < 8; i++) {
        await tester.drag(scrollable.first, const Offset(0, -500));
        await _pump(tester, 3);
      }
    }

    await _tap(tester, _face('Super'));
    expect(find.text('Was hast du gemacht?'), findsOneWidget);
    await scrollThrough();
    for (final tab in ['Kalender', 'Einblicke', 'Optionen']) {
      await tester.tap(find.text(tab).last);
      await _pump(tester, 16);
      await scrollThrough();
    }
    await tester.tap(find.text('Kalender').last);
    await _pump(tester, 6);
    await tester.drag(
      find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first,
      const Offset(0, 5000),
    );
    await _pump(tester, 6);
    await tester.tap(find.text('Jahr'));
    await _pump(tester, 12);
    await scrollThrough();

    await _unmount(tester);
  });
}
