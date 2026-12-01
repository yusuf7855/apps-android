// Shared helpers for the widget tests.
import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prayer_app/config.dart';
import 'package:prayer_app/data/calc/prayer_times.dart';
import 'package:prayer_app/data/high_latitude.dart';
import 'package:prayer_app/data/models.dart';
import 'package:prayer_app/data/places.dart';
import 'package:prayer_app/data/zones.dart';
import 'package:prayer_app/l10n/gen/app_localizations.dart';
import 'package:prayer_app/routes.dart';
import 'package:prayer_app/services/compass_sensors.dart';
import 'package:prayer_app/services/location_service.dart';
import 'package:prayer_app/state/compass.dart';
import 'package:prayer_app/state/permissions.dart';
import 'package:prayer_app/state/providers.dart';
import 'package:sembast/sembast_memory.dart' as sb;

const kIstanbul = Place(
  name: 'Istanbul',
  names: {'tr': 'İstanbul'},
  country: 'TR',
  region: 'Istanbul',
  regionNames: {'tr': 'İstanbul'},
  lat: 41.0138,
  lng: 28.9497,
  zone: 'Europe/Istanbul',
  population: 15701602,
);

/// A clock the test moves by hand.
class FakeClock {
  FakeClock(this.now);

  /// [hour]:[minute] on [date] in Istanbul.
  factory FakeClock.istanbul(DateTime date, int hour, [int minute = 0]) {
    ensureTimeZones();
    final calc = PrayerCalculator(
      kIstanbul,
      const CalcSettings(),
      highLatitudeCountries: kHighLatitudeCountries,
    );
    return FakeClock(calc.at(date, hour, minute));
  }

  DateTime now;

  void advance(Duration d) => now = now.add(d);

  DateTime call() => now;
}

/// Location that answers what the test says.
class FakeLocation extends LocationService {
  FakeLocation([
    this.result = const LocationResult(LocationOutcome.unavailable),
  ]);

  LocationResult result;
  int calls = 0;
  int settingsOpened = 0;

  @override
  Future<LocationResult> current() async {
    calls++;
    return result;
  }

  @override
  Future<void> openSettings() async => settingsOpened++;
}

Future<CoreServices> createServices(
  WidgetTester tester, {
  FakeNotificationService? notifications,
  bool onboarded = true,
  PrayerProfile? profile,
  bool cardsDismissed = true,
  String platform = 'android',
  bool sellsPremium = true,
}) async {
  ensureTimeZones();
  late CoreServices services;
  await tester.runAsync(() async {
    services = await CoreServices.create(
      appConfig,
      dbFactory: sb.newDatabaseFactoryMemory(),
      platformInfo: PlatformInfo(
        platform: platform,
        version: '1.0.0',
        buildNumber: 1,
        osVersion: 'test',
        deviceModel: 'test',
      ),
      ads: NoopAdsService(),
      notifications: notifications ?? FakeNotificationService(),
      // Without store keys a release build sells nothing.
      purchases: sellsPremium
          ? null
          : FakePurchaseService(
              await KvStore.open(
                (await sb.newDatabaseFactoryMemory().openDatabase('p.db')),
              ),
              simulateDelay: false,
              configured: false,
            ),
      startTimers: false,
    );
    if (onboarded) await services.kv.set('settings_onboarding_done', true);
    if (cardsDismissed) {
      await services.kv.set(Dismissed.notifications, true);
      await services.kv.set(Dismissed.exact, true);
    }
    if (profile != null) {
      await PrayerRepository(services.db).saveProfile(profile);
    }
  });
  return services;
}

/// Lets real async work (database I/O, asset loading) finish, then
/// advances frames. The UI has ambient animations: never pumpAndSettle.
Future<void> pumpFrames(WidgetTester tester, [int frames = 12]) async {
  for (var i = 0; i < frames; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<ProviderContainer> launchApp(
  WidgetTester tester,
  CoreServices services, {
  required FakeClock clock,
  LocationService? location,

  /// The language picked in settings; null = none picked (Vakit's
  /// default, Turkish).
  Locale? locale = const Locale('en'),
  ({String? country, String? zone}) region = (country: null, zone: null),
  CompassSensors? compass,
}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.runAsync(
    () => services.kv.set('settings_locale', locale?.languageCode),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...services.overrides,
        appRoutesProvider.overrideWithValue(appRoutes),
        clockProvider.overrideWithValue(clock.call),
        locationServiceProvider.overrideWithValue(location ?? FakeLocation()),
        // The phone's region (city suggestions): none unless a test says.
        deviceRegionProvider.overrideWithValue(AsyncData(region)),
        compassSensorsProvider.overrideWithValue(
          compass ?? NoopCompassSensors(),
        ),
      ],
      child: const FactoryApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
      ),
    ),
  );
  // The verse and city assets load for real.
  await pumpFrames(tester, 30);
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

Future<void> tap(WidgetTester tester, Finder finder, [int frames = 10]) async {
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

/// Scrolls the page (lazy slivers) until [finder] is built.
Future<void> reveal(WidgetTester tester, Finder finder) async {
  bool found() {
    try {
      return finder.evaluate().isNotEmpty;
    } on StateError {
      return false;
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

Future<void> scrollToTop(WidgetTester tester) async {
  await tester.drag(pageScrollable, const Offset(0, 6000));
  await pumpFrames(tester, 6);
}

/// Text of a widget found by [finder] (Text or RichText).
String textOf(WidgetTester tester, Finder finder) {
  final w = tester.widget(finder);
  if (w is Text) return w.data ?? w.textSpan!.toPlainText();
  if (w is RichText) return w.text.toPlainText();
  throw ArgumentError('$w');
}

PrayerProfile istanbulProfile({
  CalcMethod method = CalcMethod.diyanet,
  NotificationPrefs notifications = const NotificationPrefs(),
}) => PrayerProfile(
  place: kIstanbul,
  calc: CalcSettings(method: method),
  notifications: notifications,
);
