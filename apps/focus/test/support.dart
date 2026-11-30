// Shared helpers for the widget tests.
import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focus_app/config.dart';
import 'package:focus_app/data/models.dart';
import 'package:focus_app/l10n/gen/app_localizations.dart';
import 'package:focus_app/routes.dart';
import 'package:focus_app/state/providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart' as sb;

/// A notification service that remembers what is scheduled and when.
class RecordingNotifications extends NoopNotificationService {
  final scheduled = <int, DateTime>{};
  final titles = <int, String>{};
  final bodies = <int, String>{};

  @override
  Future<void> scheduleOnce({
    required int id,
    required DateTime at,
    required String title,
    required String body,
  }) async {
    scheduled[id] = at;
    titles[id] = title;
    bodies[id] = body;
    await super.scheduleOnce(id: id, at: at, title: title, body: body);
  }

  @override
  Future<void> cancel(int id) async {
    scheduled.remove(id);
    await super.cancel(id);
  }

  @override
  Future<void> cancelAll() async {
    scheduled.clear();
    await super.cancelAll();
  }
}

/// A clock the test moves forward by hand.
class FakeClock {
  FakeClock(this.now);

  /// Noon today: an hour of timer runs never crosses midnight.
  factory FakeClock.noon() {
    final today = Dates.today();
    return FakeClock(DateTime(today.year, today.month, today.day, 12));
  }

  DateTime now;

  void advance(Duration d) => now = now.add(d);

  DateTime call() => now;
}

Future<CoreServices> createServices(
  WidgetTester tester, {
  NotificationService? notifications,
}) async {
  late CoreServices services;
  await tester.runAsync(() async {
    services = await CoreServices.create(
      focusConfig,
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
    // Returning user: onboarding already done.
    await services.kv.set('settings_onboarding_done', true);
  });
  return services;
}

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
  FakeClock? clock,
}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...services.overrides,
        appRoutesProvider.overrideWithValue(focusRoutes),
        if (clock != null) clockProvider.overrideWithValue(clock.call),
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

Future<void> tap(WidgetTester tester, Finder finder, [int frames = 8]) async {
  await reveal(tester, finder);
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await pumpFrames(tester, frames);
}

/// The page's vertical scroll view (the first one: sheets come later).
Finder get pageScrollable => find
    .byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    )
    .first;

/// Scrolls the page (lazy slivers) until [finder] is built: down first,
/// then back up.
Future<void> reveal(WidgetTester tester, Finder finder) async {
  bool found() {
    try {
      return finder.evaluate().isNotEmpty;
    } on StateError {
      return false; // a `.first` finder without matches
    }
  }

  if (found()) return;
  for (final delta in [300.0, -300.0]) {
    for (var i = 0; i < 40 && !found(); i++) {
      await tester.drag(pageScrollable, Offset(0, -delta));
      await tester.pump(const Duration(milliseconds: 50));
    }
    if (found()) break;
  }
  await pumpFrames(tester, 2);
}

/// Back to the top of the page.
Future<void> scrollToTop(WidgetTester tester) async {
  await tester.drag(pageScrollable, const Offset(0, 6000));
  await pumpFrames(tester, 6);
}

/// Writes sessions straight into the database.
Future<void> seedSessions(
  WidgetTester tester,
  CoreServices services,
  List<FocusSession> sessions,
) => tester.runAsync(
  () => FocusRepository(
    services.db,
  ).sessions.putAll({for (final s in sessions) s.id: s}),
);

Future<Set<int>> pending(WidgetTester tester, CoreServices services) async =>
    (await tester.runAsync(services.notifications.pendingIds))!;
