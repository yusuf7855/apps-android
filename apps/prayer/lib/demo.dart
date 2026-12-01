import 'dart:ui';

import 'package:app_core/app_core.dart';
import 'package:timezone/timezone.dart' as tz;

import 'data/calc/prayer_times.dart';
import 'data/high_latitude.dart';
import 'data/models.dart';
import 'data/places.dart';
import 'state/permissions.dart';
import 'state/providers.dart';

/// The city each app language's screenshots show.
const kDemoPlaces = <String, Place>{
  'tr': Place(
    name: 'Istanbul',
    names: {'tr': 'İstanbul'},
    country: 'TR',
    region: 'Istanbul',
    regionNames: {'tr': 'İstanbul'},
    lat: 41.0138,
    lng: 28.9497,
    zone: 'Europe/Istanbul',
    population: 15701602,
  ),
  'en': Place(
    name: 'London',
    country: 'GB',
    region: 'England',
    lat: 51.5085,
    lng: -0.1257,
    zone: 'Europe/London',
    population: 8961989,
  ),
  'de': Place(
    name: 'Berlin',
    country: 'DE',
    region: 'Berlin',
    lat: 52.5244,
    lng: 13.4105,
    zone: 'Europe/Berlin',
    population: 3426354,
  ),
  'fr': Place(
    name: 'Paris',
    country: 'FR',
    region: 'Île-de-France',
    lat: 48.8534,
    lng: 2.3488,
    zone: 'Europe/Paris',
    population: 2138551,
  ),
  'es': Place(
    name: 'Madrid',
    country: 'ES',
    region: 'Madrid',
    lat: 40.4165,
    lng: -3.7026,
    zone: 'Europe/Madrid',
    population: 3255944,
  ),
  'pt': Place(
    name: 'Lisbon',
    names: {'pt': 'Lisboa', 'tr': 'Lizbon', 'es': 'Lisboa'},
    country: 'PT',
    region: 'Lisbon',
    regionNames: {'pt': 'Lisboa'},
    lat: 38.7251,
    lng: -9.1498,
    zone: 'Europe/Lisbon',
    population: 517802,
  ),
  'id': Place(
    name: 'Jakarta',
    country: 'ID',
    region: 'Jakarta',
    lat: -6.2146,
    lng: 106.8451,
    zone: 'Asia/Jakarta',
    population: 8540121,
  ),
};

/// Verses the demo has saved.
const kDemoFavorites = ['94:5-6', '2:186', '13:28', '39:53'];

/// `--dart-define=DEMO_DATA=true`: a city for the device language,
/// onboarding done, a few favourites — and a fixed "now":
/// `--dart-define=DEMO_NOW=2027-02-20T16:40` is read as that city's clock
/// (store screenshots of Ramadan with an iftar countdown); without it, a
/// moment 1:12:30 before today's Asr.
class DemoSetup {
  DemoSetup._(this.lang, this.place, this.start);

  factory DemoSetup.forDevice({String? lang, String? demoNow}) {
    final code = lang ?? PlatformDispatcher.instance.locale.languageCode;
    final place = kDemoPlaces[code] ?? kDemoPlaces['en']!;
    final key = kDemoPlaces.containsKey(code) ? code : 'en';
    final now = demoNow ?? const String.fromEnvironment('DEMO_NOW');
    return DemoSetup._(key, place, startFor(place, now));
  }

  /// `--dart-define=DEMO_FRESH=true`: no seeding, as on a first launch.
  static const fresh = bool.fromEnvironment('DEMO_FRESH');

  final String lang;
  final Place place;

  /// The instant "now" starts at.
  final DateTime start;

  /// [demoNow] ("2027-02-20T16:40") in the city's zone, or today's Asr
  /// minus 1:12:30 there.
  static DateTime startFor(Place place, String demoNow) {
    final location = tz.getLocation(place.zone);
    final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})T(\d{2}):(\d{2})')
        .firstMatch(demoNow);
    if (m != null) {
      return tz.TZDateTime(
        location,
        int.parse(m[1]!),
        int.parse(m[2]!),
        int.parse(m[3]!),
        int.parse(m[4]!),
        int.parse(m[5]!),
      ).toUtc();
    }
    final calc = PrayerCalculator(
      place,
      CalcSettings(method: CalcMethodX.defaultFor(_langOf(place))),
      highLatitudeCountries: kHighLatitudeCountries,
    );
    final today = calc.dateAt(DateTime.now());
    return calc
        .day(today)[Prayer.asr]
        .subtract(const Duration(hours: 1, minutes: 12, seconds: 30));
  }

  static String _langOf(Place place) =>
      kDemoPlaces.entries.firstWhere((e) => e.value == place).key;

  /// A clock that starts at [start] and runs.
  DateTime Function() get clock {
    final origin = DateTime.now();
    return () => start.add(DateTime.now().difference(origin));
  }

  /// Writes the demo profile, favourites and recents (once).
  Future<void> seed(CoreServices services) async {
    if (services.kv.getBool('demo_seeded')) return;
    final repo = PrayerRepository(services.db);
    await repo.saveProfile(
      PrayerProfile(
        place: place,
        calc: CalcSettings(method: CalcMethodX.defaultFor(lang)),
        notifications: const NotificationPrefs().withPreAlert(
          Prayer.maghrib,
          15,
        ),
      ),
    );
    for (final (i, ref) in kDemoFavorites.indexed) {
      await repo.addFavorite(ref, start.subtract(Duration(days: 3 * i + 1)));
    }
    final others = kDemoPlaces.values.where((p) => p != place).take(2);
    for (final (i, p) in [place, ...others].indexed) {
      await repo.addRecent(p, start.subtract(Duration(days: i)));
    }
    await services.kv.set('settings_onboarding_done', true);
    // Screenshots in the browser's language (the app itself starts in
    // Turkish until a language is picked).
    if (services.kv.getString('settings_locale') == null) {
      await services.kv.set('settings_locale', lang);
    }
    // Clean screenshots: no permission cards.
    await services.kv.set(Dismissed.notifications, true);
    await services.kv.set(Dismissed.exact, true);
    await services.kv.set('demo_seeded', true);
  }
}
