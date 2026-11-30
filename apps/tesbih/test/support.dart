// Shared helpers for the tests.
import 'package:app_core/app_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart' as sb;
import 'package:tesbih_app/config.dart';
import 'package:tesbih_app/data/days.dart';
import 'package:tesbih_app/data/dhikr.dart';
import 'package:tesbih_app/data/profile.dart';
import 'package:tesbih_app/l10n/gen/app_localizations.dart';
import 'package:tesbih_app/routes.dart';
import 'package:tesbih_app/services/reminders.dart';
import 'package:tesbih_app/state/providers.dart';

const testPlatform = PlatformInfo(
  platform: 'android',
  version: '1.0.0',
  buildNumber: 1,
  osVersion: 'test',
  deviceModel: 'test',
);

/// A notification service that remembers the daily reminders.
class RecordingNotifications extends NoopNotificationService {
  final daily = <int, ({int hour, int minute, String title, String body})>{};

  @override
  Future<void> scheduleDaily({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {
    daily[id] = (hour: hour, minute: minute, title: title, body: body);
    await super.scheduleDaily(
      id: id,
      hour: hour,
      minute: minute,
      title: title,
      body: body,
    );
  }

  @override
  Future<void> cancel(int id) async {
    daily.remove(id);
    await super.cancel(id);
  }

  @override
  Future<void> cancelAll() async {
    daily.clear();
    await super.cancelAll();
  }
}

/// An ads service that records interstitial requests and banner slots.
class RecordingAds extends NoopAdsService {
  final actions = <String>[];
  final banners = <String>[];

  @override
  Future<void> onAction(String placement) async => actions.add(placement);

  @override
  Widget banner(String placement) {
    banners.add(placement);
    return SizedBox(height: 50, key: ValueKey('banner-$placement'));
  }
}

/// Services on an in-memory database. Pass the same [dbFactory] again to
/// "restart" the app on the data it left behind.
Future<CoreServices> openServices({
  sb.DatabaseFactory? dbFactory,
  NotificationService? notifications,
  AdsService? ads,
  bool onboarded = true,
}) async {
  final services = await CoreServices.create(
    tesbihConfig,
    dbFactory: dbFactory ?? sb.newDatabaseFactoryMemory(),
    platformInfo: testPlatform,
    ads: ads ?? NoopAdsService(),
    notifications: notifications ?? NoopNotificationService(),
    startTimers: false,
  );
  if (onboarded) {
    // Returning user: onboarding and the first-run reminder check done.
    await services.kv.set('settings_onboarding_done', true);
    await services.kv.set(kReminderOfferedKey, true);
  }
  return services;
}

/// A container on [services] (unit tests drive the notifiers directly).
ProviderContainer containerFor(
  CoreServices services, {
  List<Override> overrides = const [],
}) {
  final c = ProviderContainer(
    overrides: [
      ...services.overrides,
      appRoutesProvider.overrideWithValue(tesbihRoutes),
      ...overrides,
    ],
  );
  addTearDown(c.dispose);
  return c;
}

/// Day totals straight from the database.
Future<Map<String, DayTotal>> storedDays(CoreServices services) async => {
  for (final d in await TesbihRepository(services.db).days.getAll()) d.key: d,
};

Future<void> seedDays(CoreServices services, List<DayTotal> days) =>
    TesbihRepository(services.db).days.putAll({for (final d in days) d.key: d});

// ---------------------------------------------------------------------------
// Widget tests

/// Services for a widget test (database work runs outside the fake clock).
Future<CoreServices> createServices(
  WidgetTester tester, {
  NotificationService? notifications,
  AdsService? ads,
  bool firstRun = false,
  TesbihProfile? profile,
  List<DayTotal> days = const [],
  List<Dhikr> custom = const [],
  bool premium = false,
  String? language,
}) async {
  late CoreServices services;
  await tester.runAsync(() async {
    services = await openServices(
      notifications: notifications,
      ads: ads,
      onboarded: !firstRun,
    );
    final repo = TesbihRepository(services.db);
    if (profile != null) await repo.saveProfile(profile);
    if (days.isNotEmpty) await seedDays(services, days);
    for (final d in custom) {
      await repo.saveCustom(d);
    }
    if (premium) await services.purchases.debugSetPremium(true);
    // The language picked in the settings (not the device's).
    if (language != null) await services.kv.set('settings_locale', language);
  });
  return services;
}

/// Scrolls the page (lazy slivers) until [finder] is built: down first,
/// then back up.
Future<void> reveal(WidgetTester tester, Finder finder) async {
  bool found() {
    try {
      return finder.evaluate().isNotEmpty;
    } on StateError {
      return false;
    }
  }

  if (found()) return;
  final page = find
      .byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      )
      .first;
  for (final delta in [300.0, -300.0]) {
    for (var i = 0; i < 40 && !found(); i++) {
      await tester.drag(page, Offset(0, -delta));
      await tester.pump(const Duration(milliseconds: 50));
    }
    if (found()) break;
  }
  await pumpFrames(tester, 2);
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
  Size size = const Size(390, 844),
  double textScale = 1,
  Locale? locale,
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  if (locale != null) tester.platformDispatcher.localeTestValue = locale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...services.overrides,
        appRoutesProvider.overrideWithValue(tesbihRoutes),
        ...overrides,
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
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 20)),
  );
}

/// Analytics events queued locally (name → props), oldest first.
Future<List<(String, Map<String, Object?>)>> events(
  CoreServices services,
) async {
  final records = await sb.intMapStoreFactory
      .store('analytics_queue')
      .find(services.db.database);
  return [
    for (final r in records)
      (
        r.value['n']! as String,
        Map<String, Object?>.from(r.value['p']! as Map),
      ),
  ];
}

Future<List<Map<String, Object?>>> eventProps(
  WidgetTester tester,
  CoreServices services,
  String name,
) async => [
  for (final e in (await tester.runAsync(() => events(services)))!)
    if (e.$1 == name) e.$2,
];

Future<void> tap(WidgetTester tester, Finder finder, [int frames = 8]) async {
  await reveal(tester, finder);
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await pumpFrames(tester, frames);
}

/// Records the haptic feedback the app asks the platform for.
List<String> recordHaptics(WidgetTester tester) {
  final calls = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'HapticFeedback.vibrate') {
        calls.add('${call.arguments}'.replaceFirst('HapticFeedbackType.', ''));
      } else if (call.method == 'SystemSound.play') {
        calls.add('sound:${call.arguments}');
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return calls;
}
