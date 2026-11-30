import 'methods.dart';
import 'solar.dart';

/// Turkey's Presidency of Religious Affairs (Diyanet İşleri Başkanlığı)
/// prayer times, reproduced from its published tables.
///
/// adhan_dart's `turkiye()` preset is off by up to 2 minutes for Asr,
/// Maghrib and Isha (spring vs autumn) because it interpolates the sun's
/// position to each event. Diyanet takes the sun's declination and the
/// equation of time once per day, at 0h UT, and uses them for every time
/// of that day. With that, its "temkin" safety minutes and rounding to the
/// nearest minute, this engine matches Diyanet's 2026 tables for every day
/// within ±1 minute (the remaining minute is the difference between
/// Diyanet's reference point for a city and its GeoNames centre) in Turkey,
/// Europe below 45°, the Americas, Africa, Asia and Australia
/// (test/diyanet_test.dart, test/fixtures/diyanet_2026.json).
///
/// Two rules for places abroad, read off the same tables:
/// * Isha at 16° instead of 17° in countries that reach beyond 45° of
///   latitude (Germany, France, the UK, the Benelux, Scandinavia,
///   Switzerland, Austria, Italy, the USA, Canada…; Spain, Bulgaria,
///   Azerbaijan, Egypt, Indonesia and Australia keep 17°).
/// * Above 45° in summer Diyanet softens Fajr and Isha (from about the time
///   the sun stops going 27° below the horizon). Its rule isn't published
///   and doesn't follow any standard formula; the closest simple model is
///   that the twilight angle shrinks to ⅔ of the sun's lowest depression
///   for Fajr and 0.62 of it for Isha. That stays within ~4 minutes of the
///   tables in Germany, the Netherlands and the UK and within 5–12 minutes
///   further north or south (Brussels 6, Vienna 7, Stockholm 8, Paris 9,
///   Oslo 10, Zürich 12); the app marks those days (sun no lower than 28°
///   below the horizon) as estimates.
class DiyanetCalculator {
  const DiyanetCalculator._();

  /// Temkin (safety) minutes Diyanet adds to the astronomical moments.
  static const temkin = {
    Prayer.fajr: 0,
    Prayer.sunrise: -7,
    Prayer.dhuhr: 5,
    Prayer.asr: 4,
    Prayer.maghrib: 7,
    Prayer.isha: 0,
  };

  static const fajrAngle = 18.0;
  static const sunriseAltitude = -0.8333;

  /// Fraction of the sun's lowest depression used for Fajr / Isha in the
  /// high-latitude summer (fitted to Diyanet's 2026 tables).
  static const highLatitudeFajr = 2 / 3;
  static const highLatitudeIsha = 0.62;

  /// Isha's angle in [countryCode]: 16° where the country reaches beyond
  /// 45° of latitude ([highLatitudeCountries]), 17° elsewhere.
  static double ishaAngle(
    String countryCode,
    Set<String> highLatitudeCountries,
  ) => highLatitudeCountries.contains(countryCode) ? 16 : 17;

  /// Times of [year]-[month]-[day] as minutes after 0h UT of that date
  /// (unrounded, before temkin), or null when the sun doesn't rise or set.
  /// [utcOffsetHours] (the zone's offset at local noon) keeps solar noon
  /// on the local date also near the date line.
  static DiyanetDay? compute({
    required int year,
    required int month,
    required int day,
    required double latitude,
    required double longitude,
    required double utcOffsetHours,
    required double ishaAngle,
    Madhab madhab = Madhab.standard,
    HighLatitudeRule rule = HighLatitudeRule.auto,
  }) {
    final sun = sunAt(DateTime.utc(year, month, day));
    final decl = sun.declination;
    var transit = 12 - longitude / 15 - sun.equationOfTime / 60;
    final localNoon = transit + utcOffsetHours;
    if (localNoon >= 24) transit -= 24;
    if (localNoon < 0) transit += 24;

    final hs = hourAngle(sunriseAltitude, latitude, decl);
    if (hs == null) return null; // polar day or night
    final sunrise = transit - hs;
    final sunset = transit + hs;
    final night = 24 - 2 * hs;

    final low = lowestAltitude(latitude, decl);
    var fajrAlt = -fajrAngle;
    var ishaAlt = -ishaAngle;
    var softened = false;
    if (rule == HighLatitudeRule.auto && latitude.abs() > 45) {
      // Diyanet's summer rule starts a few days before ⅔ of the depression
      // reaches 18°: those days are estimates too.
      if (low > -28) softened = true;
      final f = highLatitudeFajr * low;
      final i = highLatitudeIsha * low;
      if (f > fajrAlt) {
        fajrAlt = f;
        softened = true;
      }
      if (i > ishaAlt) {
        ishaAlt = i;
        softened = true;
      }
    }
    final hf = hourAngle(fajrAlt, latitude, decl);
    final hi = hourAngle(ishaAlt, latitude, decl);
    var fajr = hf == null ? double.nan : transit - hf;
    var isha = hi == null ? double.nan : transit + hi;

    if (rule != HighLatitudeRule.auto || hf == null || hi == null) {
      // Night-portion rules (and the fallback when even the softened angle
      // is never reached): Fajr no earlier, Isha no later than a share of
      // the night from sunrise / sunset.
      final (pf, pi) = switch (rule) {
        HighLatitudeRule.seventhOfTheNight => (1 / 7, 1 / 7),
        HighLatitudeRule.twilightAngle => (fajrAngle / 60, ishaAngle / 60),
        _ => (1 / 2, 1 / 2),
      };
      final safeFajr = sunrise - pf * night;
      final safeIsha = sunset + pi * night;
      if (fajr.isNaN || safeFajr > fajr) {
        fajr = safeFajr;
        softened = true;
      }
      if (isha.isNaN || safeIsha < isha) {
        isha = safeIsha;
        softened = true;
      }
    }

    final shadow = madhab == Madhab.hanafi ? 2 : 1;
    final ha = hourAngle(asrAltitude(shadow, latitude, decl), latitude, decl);
    final asr = ha == null ? transit + (sunset - transit) * 0.6 : transit + ha;

    double m(double hours) => hours * 60;
    return DiyanetDay(
      minutes: {
        Prayer.fajr: m(fajr) + temkin[Prayer.fajr]!,
        Prayer.sunrise: m(sunrise) + temkin[Prayer.sunrise]!,
        Prayer.dhuhr: m(transit) + temkin[Prayer.dhuhr]!,
        Prayer.asr: m(asr) + temkin[Prayer.asr]!,
        Prayer.maghrib: m(sunset) + temkin[Prayer.maghrib]!,
        Prayer.isha: m(isha) + temkin[Prayer.isha]!,
      },
      highLatitude: softened,
    );
  }
}

/// One day of Diyanet times: minutes after 0h UT of the date.
class DiyanetDay {
  const DiyanetDay({required this.minutes, required this.highLatitude});

  final Map<Prayer, double> minutes;

  /// Fajr/Isha come from a high-latitude rule (estimates).
  final bool highLatitude;
}
