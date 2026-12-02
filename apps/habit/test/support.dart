// Shared helpers for the widget tests.
import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_app/config.dart';
import 'package:habit_app/data/habit.dart';
import 'package:habit_app/data/habit_repository.dart';
import 'package:habit_app/l10n/gen/app_localizations.dart';
import 'package:habit_app/routes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart' as sb;

/// Services for a returning user (onboarding done).
Future<CoreServices> createServices(
  WidgetTester tester, {
  NotificationService? notifications,
  String? locale,
}) async {
  late CoreServices services;
  await tester.runAsync(() async {
    services = await CoreServices.create(
      habitConfig,
      dbFactory: sb.newDatabaseFactoryMemory(),
      platformInfo: const PlatformInfo(
        platform: 'android',
        version: '1.0.0',
        buildNumber: 1,
        osVersion: 'test',
        deviceModel: 'test',
      ),
      ads: NoopAdsService(),
      notifications: notifications ?? NoopNotificationService(),
      startTimers: false,
    );
    await services.kv.set('settings_onboarding_done', true);
    if (locale != null) await services.kv.set('settings_locale', locale);
  });
  return services;
}

/// Saves [habits] (and their check-ins: habit id → day → count).
Future<void> seedHabits(
  WidgetTester tester,
  CoreServices services,
  List<Habit> habits, {
  Map<String, Map<DateTime, int>> counts = const {},
}) async {
  final repo = HabitRepository(services.db);
  await tester.runAsync(() async {
    for (final h in habits) {
      await repo.save(h);
    }
    for (final MapEntry(key: id, value: days) in counts.entries) {
      for (final MapEntry(key: day, value: count) in days.entries) {
        await repo.setCount(id, day, count);
      }
    }
  });
}

Habit habit(
  String id,
  String name, {
  int order = 0,
  List<int> weekdays = const [],
  int goal = 1,
  int? reminderMinutes,
  DateTime? createdAt,
}) => Habit(
  id: id,
  name: name,
  emoji: '✅',
  color: 0xFF7C5CFF,
  createdAt: createdAt ?? Dates.addDays(Dates.today(), -20),
  order: order,
  weekdays: weekdays,
  goal: goal,
  reminderMinutes: reminderMinutes,
);

/// Lets real async work (database I/O) finish, then advances frames.
/// The UI has endless ambient animations, so never pumpAndSettle.
Future<void> pumpFrames(WidgetTester tester, [int frames = 12]) async {
  for (var i = 0; i < frames; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<ProviderContainer> launchApp(
  WidgetTester tester,
  CoreServices services, {
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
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
  await pumpFrames(tester, 20);
  return ProviderScope.containerOf(tester.element(find.byType(FactoryApp)));
}

/// Unmounts the app so timers/streams are disposed before the test ends.
Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 1));
}

Finder get pageScrollable => find
    .byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    )
    .last;

/// Scrolls the page (lazy lists) until [finder] is built: down first,
/// then up.
Future<void> reveal(WidgetTester tester, Finder finder) async {
  bool found() {
    try {
      return finder.evaluate().isNotEmpty;
    } on StateError {
      return false; // a `.first` / `.last` finder without matches
    }
  }

  if (found()) return;
  for (final delta in [300.0, -300.0]) {
    for (var i = 0; i < 30 && !found(); i++) {
      await tester.drag(pageScrollable, Offset(0, -delta));
      await tester.pump(const Duration(milliseconds: 50));
    }
    if (found()) break;
  }
  await pumpFrames(tester, 2);
}

/// Brings [finder] on screen (scrolling the page), then taps it.
Future<void> tap(WidgetTester tester, Finder finder, [int frames = 8]) async {
  await reveal(tester, finder);
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await pumpFrames(tester, frames);
}

/// The system back button (Android) or back gesture.
Future<void> back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await pumpFrames(tester, 10);
}

/// Simulates leaving the app and coming back.
Future<void> resume(WidgetTester tester) async {
  for (final s in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(s);
  }
  await pumpFrames(tester, 6);
}

/// Analytics events queued locally (name → props), oldest first.
Future<List<(String, Map<String, Object?>)>> events(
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
