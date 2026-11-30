import 'dart:math' as math;

import 'package:adhan_dart/adhan_dart.dart' as adhan;
// adhan_dart is pinned to an exact version; its solar internals give the
// corrected Asr below.
// ignore: implementation_imports
import 'package:adhan_dart/src/Astronomical.dart';
// ignore: implementation_imports
import 'package:adhan_dart/src/DateUtils.dart';
// ignore: implementation_imports
import 'package:adhan_dart/src/SolarTime.dart';
// ignore: implementation_imports
import 'package:adhan_dart/src/TimeComponents.dart';
import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:timezone/timezone.dart' as tz;

import '../places.dart';
import 'diyanet.dart';
import 'methods.dart';
import 'solar.dart';

export 'methods.dart';

/// The six times of one calendar day in the city.
@immutable
class PrayerDay {
  const PrayerDay({
    required this.date,
    required this.times,
    this.highLatitude = false,
  });

  /// The city's calendar date (year, month, day; no time).
  final DateTime date;

  /// Exact instants (UTC), already rounded to the minute and adjusted.
  final Map<Prayer, DateTime> times;

  /// Fajr/Isha come from a high-latitude rule (shown as estimates).
  final bool highLatitude;

  DateTime operator [](Prayer p) => times[p]!;

  @override
  String toString() =>
      'PrayerDay(${Dates.dayKey(date)}: ${[for (final p in Prayer.values) times[p]].join(', ')})';
}

/// A prayer time and the instant it starts.
typedef PrayerAt = ({Prayer prayer, DateTime at, PrayerDay day});

/// Prayer times for one place with one set of settings, in the place's own
/// time zone (a city chosen by hand shows its own times even when the
/// phone is elsewhere).
class PrayerCalculator {
  PrayerCalculator(
    this.place,
    this.settings, {
    Set<String> highLatitudeCountries = const {},
  }) : location = tz.getLocation(place.zone),
       _ishaAngle = DiyanetCalculator.ishaAngle(
         place.country,
         highLatitudeCountries,
       );

  final Place place;
  final CalcSettings settings;
  final tz.Location location;
  final double _ishaAngle;
  final _cache = <int, PrayerDay>{};

  /// The city's local time at [instant].
  tz.TZDateTime local(DateTime instant) =>
      tz.TZDateTime.from(instant, location);

  /// The city's calendar date at [instant].
  DateTime dateAt(DateTime instant) {
    final l = local(instant);
    return DateTime(l.year, l.month, l.day);
  }

  /// The instant of [hour]:[minute] on [date] in the city.
  DateTime at(DateTime date, int hour, [int minute = 0]) =>
      tz.TZDateTime(location, date.year, date.month, date.day, hour, minute);

  PrayerDay day(DateTime date) {
    final key = date.year * 10000 + date.month * 100 + date.day;
    return _cache[key] ??= _compute(DateTime(date.year, date.month, date.day));
  }

  /// The time whose period [now] is in (Isha of the previous day before
  /// Fajr).
  PrayerAt current(DateTime now) {
    final today = day(dateAt(now));
    for (final p in Prayer.values.reversed) {
      if (!now.isBefore(today[p])) return (prayer: p, at: today[p], day: today);
    }
    final yesterday = day(Dates.addDays(today.date, -1));
    return (prayer: Prayer.isha, at: yesterday[Prayer.isha], day: yesterday);
  }

  /// The next time after [now] (tomorrow's Fajr after Isha).
  PrayerAt next(DateTime now, {bool includeSunrise = true}) {
    var d = day(dateAt(now));
    for (var i = 0; i < 3; i++) {
      for (final p in Prayer.values) {
        if (!includeSunrise && p == Prayer.sunrise) continue;
        if (d[p].isAfter(now)) return (prayer: p, at: d[p], day: d);
      }
      d = day(Dates.addDays(d.date, 1));
    }
    throw StateError('no prayer time ahead of $now');
  }

  double _offsetHours(DateTime date) =>
      at(date, 12).timeZoneOffset.inMinutes / 60;

  PrayerDay _compute(DateTime date) {
    PrayerDay? raw(DateTime d) {
      try {
        final day = settings.method == CalcMethod.diyanet
            ? _diyanet(d)
            : _adhan(d);
        return _inOrder(day) ? day : null;
      } catch (_) {
        return null; // the sun never rises or sets: see below
      }
    }

    var result = raw(date);
    if (result == null) {
      // Midnight sun / polar night: the times of the nearest day that has
      // them all (aqrab al-ayyam), at the same clock times.
      for (var i = 1; result == null && i <= 190; i++) {
        for (final d in [Dates.addDays(date, i), Dates.addDays(date, -i)]) {
          final found = raw(d);
          if (found == null) continue;
          final shift = Dates.daysBetween(d, date);
          result = PrayerDay(
            date: date,
            highLatitude: true,
            times: {
              for (final e in found.times.entries)
                e.key: _shiftDays(e.value, shift),
            },
          );
          break;
        }
      }
    }
    if (result == null) throw StateError('no prayer times near $date');
    final day = result;
    return PrayerDay(
      date: day.date,
      highLatitude: day.highLatitude,
      times: {
        for (final e in day.times.entries)
          e.key: e.value.add(Duration(minutes: settings.adjustment(e.key))),
      },
    );
  }

  static bool _inOrder(PrayerDay day) {
    for (var i = 0; i < Prayer.values.length; i++) {
      final t = day.times[Prayer.values[i]];
      if (t == null) return false;
      if (i > 0 && !t.isAfter(day.times[Prayer.values[i - 1]]!)) return false;
    }
    return true;
  }

  PrayerDay _diyanet(DateTime date) {
    final result = DiyanetCalculator.compute(
      year: date.year,
      month: date.month,
      day: date.day,
      latitude: place.lat,
      longitude: place.lng,
      utcOffsetHours: _offsetHours(date),
      ishaAngle: _ishaAngle,
      madhab: settings.madhab,
      rule: settings.highLatitude,
    );
    if (result == null) throw StateError('no sunrise on $date');
    final base = DateTime.utc(date.year, date.month, date.day);
    return PrayerDay(
      date: date,
      highLatitude: result.highLatitude,
      times: {
        for (final e in result.minutes.entries)
          e.key: base.add(Duration(minutes: e.value.round())),
      },
    );
  }

  /// Moves [instant] by [days] keeping its clock time in the city.
  DateTime _shiftDays(DateTime instant, int days) {
    if (days == 0) return instant;
    final l = local(instant);
    return tz.TZDateTime(
      location,
      l.year,
      l.month,
      l.day + days,
      l.hour,
      l.minute,
    ).toUtc();
  }

  PrayerDay _adhan(DateTime date) {
    final coordinates = adhan.Coordinates(place.lat, place.lng);
    final params = settings.method.adhanParameters()
      ..madhab = settings.madhab == Madhab.hanafi
          ? adhan.Madhab.hanafi
          : adhan.Madhab.shafi
      ..highLatitudeRule = switch (settings.highLatitude) {
        HighLatitudeRule.auto => adhan.HighLatitudeRule.recommended(
          coordinates,
        ),
        HighLatitudeRule.middleOfTheNight =>
          adhan.HighLatitudeRule.middleOfTheNight,
        HighLatitudeRule.seventhOfTheNight =>
          adhan.HighLatitudeRule.seventhOfTheNight,
        HighLatitudeRule.twilightAngle => adhan.HighLatitudeRule.twilightAngle,
      }
      ..polarCircleResolution = adhan.PolarCircleResolution.aqrabYaum;
    final t = adhan.PrayerTimes(
      coordinates: coordinates,
      date: DateTime.utc(date.year, date.month, date.day),
      calculationParameters: params,
    );
    final decl = sunAt(DateTime.utc(date.year, date.month, date.day, 12));
    final low = lowestAltitude(place.lat, decl.declination);
    final ishaByAngle = (params.ishaInterval ?? 0) == 0;
    return PrayerDay(
      date: date,
      highLatitude:
          low > -params.fajrAngle || (ishaByAngle && low > -params.ishaAngle),
      times: {
        Prayer.fajr: t.fajr,
        Prayer.sunrise: t.sunrise,
        Prayer.dhuhr: t.dhuhr,
        Prayer.asr: _asr(date, coordinates, params) ?? t.asr,
        Prayer.maghrib: t.maghrib,
        Prayer.isha: t.isha,
      },
    );
  }

  /// Asr as adhan-js computes it since its fix: the noon shadow from the
  /// sun's declination at transit (adhan_dart 2.0.1 still takes it at 0h
  /// UT and is up to a minute off; adhan-js' reference times need this).
  DateTime? _asr(
    DateTime date,
    adhan.Coordinates coordinates,
    adhan.CalculationParameters params,
  ) {
    final st = SolarTime(
      DateTime.utc(date.year, date.month, date.day),
      coordinates,
    );
    final noonDecl = Astronomical.interpolate(
      st.solar.declination!,
      st.prevSolar.declination,
      st.nextSolar.declination!,
      st.transit / 24,
    );
    if (noonDecl == null) return null;
    final shadow = params.madhab == adhan.Madhab.hanafi ? 2 : 1;
    final angle = asrAltitude(shadow, place.lat, noonDecl);
    final hours = _hoursWhenAltitude(st, angle);
    if (hours == null || hours <= st.transit) return null;
    final base = TimeComponents(hours).utcDate(date.year, date.month, date.day);
    final minutes =
        (params.adjustments[adhan.Prayer.asr] ?? 0) +
        (params.methodAdjustments[adhan.Prayer.asr] ?? 0);
    return roundedMinute(
      base.add(Duration(minutes: minutes)),
      precision: false,
      rounding: params.rounding,
    );
  }

  /// Hours (UT) after transit when the sun is at [h0] degrees: adhan-js'
  /// iterated corrected hour angle (Astronomical Algorithms p. 103, kept in
  /// a bracket as in Numerical Recipes' rtsafe); adhan_dart 2.0.1 stops
  /// after one correction step.
  static double? _hoursWhenAltitude(SolarTime st, double h0) {
    final theta0 = st.solar.apparentSiderealTime;
    final a2 = st.solar.rightAscension!;
    final a1 = st.prevSolar.rightAscension;
    final a3 = st.nextSolar.rightAscension!;
    final d2 = st.solar.declination!;
    final d1 = st.prevSolar.declination;
    final d3 = st.nextSolar.declination!;
    final lng = st.observer.longitude;
    final phi = st.observer.latitude;
    final m0 = st.approxTransit!;
    double rad(double d) => d * math.pi / 180;
    double deg(double r) => r * 180 / math.pi;
    double unwind(double a) => a - 360 * (a / 360).floorToDouble();
    ({double h, double delta, double hh}) altitudeAt(double m) {
      final theta = unwind(theta0 + 360.985647 * m);
      final a = unwind(Astronomical.interpolateAngles(a2, a1, a3, m)!);
      final delta = Astronomical.interpolate(d2, d1, d3, m)!;
      final hh = theta + lng - a;
      return (
        h: Astronomical.altitudeOfCelestialBody(phi, delta, hh),
        delta: delta,
        hh: hh,
      );
    }

    final transit =
        Astronomical.correctedTransit(m0, lng, theta0, a2, a1, a3) / 24;
    final lower =
        Astronomical.correctedTransit(
          transit + 0.5,
          lng + 180,
          theta0,
          a2,
          a1,
          a3,
        ) /
        24;
    if (!(altitudeAt(transit).h > h0) || !(altitudeAt(lower).h < h0)) {
      return null;
    }
    var lo = math.min(transit, lower);
    var hi = math.max(transit, lower);
    final cosH0 =
        (math.sin(rad(h0)) - math.sin(rad(phi)) * math.sin(rad(d2))) /
        (math.cos(rad(phi)) * math.cos(rad(d2)));
    var m = m0 + deg(math.acos(cosH0)) / 360;
    if (!(m > lo && m < hi)) m = (lo + hi) / 2;
    var dm = hi - lo;
    var previousDm = dm;
    for (var i = 0; i < 100; i++) {
      final at = altitudeAt(m);
      final f = at.h - h0;
      if (f == 0) break;
      if (f > 0) {
        lo = m;
      } else {
        hi = m;
      }
      final slope =
          -360 *
          math.cos(rad(at.delta)) *
          math.cos(rad(phi)) *
          math.sin(rad(at.hh));
      final leaves = ((m - hi) * slope - f) * ((m - lo) * slope - f) >= 0;
      final tooSlow = (2 * f).abs() > (previousDm * slope).abs();
      previousDm = dm;
      if (leaves || tooSlow) {
        dm = (hi - lo) / 2;
        m = lo + dm;
      } else {
        dm = -f / slope;
        m = m + dm;
      }
      if (dm.abs() < 1e-9) break;
    }
    return m * 24;
  }

  /// Qibla bearing (degrees from true north, clockwise).
  double get qibla =>
      adhan.Qibla.qibla(adhan.Coordinates(place.lat, place.lng));

  /// Distance to the Kaaba in kilometres.
  double get kaabaKm => distanceKm(
    place.lat,
    place.lng,
    adhan.Qibla.makkah.latitude,
    adhan.Qibla.makkah.longitude,
  );
}
