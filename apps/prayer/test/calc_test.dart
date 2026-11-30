import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_app/data/calc/prayer_times.dart';
import 'package:prayer_app/data/places.dart';
import 'package:prayer_app/data/zones.dart';

void main() {
  ensureTimeZones();
  final db = CityDatabase.parse(
    File('assets/data/cities.tsv').readAsStringSync(),
  );
  const istanbul = Place(
    name: 'Istanbul',
    names: {'tr': 'İstanbul'},
    country: 'TR',
    lat: 41.0138,
    lng: 28.9497,
    zone: 'Europe/Istanbul',
  );
  const berlin = Place(
    name: 'Berlin',
    country: 'DE',
    lat: 52.5244,
    lng: 13.4105,
    zone: 'Europe/Berlin',
  );
  const london = Place(
    name: 'London',
    country: 'GB',
    lat: 51.5085,
    lng: -0.1257,
    zone: 'Europe/London',
  );
  PrayerCalculator calc(Place p, [CalcSettings s = const CalcSettings()]) =>
      PrayerCalculator(p, s, highLatitudeCountries: db.highLatitudeCountries);

  String hm(PrayerCalculator c, DateTime t) {
    final l = c.local(t);
    return '${l.hour.toString().padLeft(2, '0')}:${l.minute.toString().padLeft(2, '0')}';
  }

  group('next and current prayer', () {
    final c = calc(istanbul);
    // 30 Nov 2026, İstanbul: 06:31 08:01 12:58 15:22 17:44 19:09.
    DateTime at(int h, int m, [int day = 30]) =>
        c.at(DateTime(2026, 11, day), h, m);

    test('during the day', () {
      final now = at(13, 30);
      expect(c.current(now).prayer, Prayer.dhuhr);
      final next = c.next(now);
      expect(next.prayer, Prayer.asr);
      expect(hm(c, next.at), '15:22');
      expect(next.at.difference(now), const Duration(minutes: 112));
    });

    test('exactly at a time, that time is current', () {
      final now = at(15, 22);
      expect(c.current(now).prayer, Prayer.asr);
      expect(c.next(now).prayer, Prayer.maghrib);
    });

    test('after Isha the next is tomorrow\'s Fajr, across midnight', () {
      final evening = at(23, 50);
      expect(c.current(evening).prayer, Prayer.isha);
      final next = c.next(evening);
      expect(next.prayer, Prayer.fajr);
      expect(next.day.date, DateTime(2026, 12, 1));
      expect(next.at, c.day(DateTime(2026, 12, 1))[Prayer.fajr]);
      expect(hm(c, next.at), anyOf('06:31', '06:32')); // Diyanet: 06:31
      // After midnight, before Fajr: still last night's Isha.
      final night = c.at(DateTime(2026, 12, 1), 2, 10);
      final current = c.current(night);
      expect(current.prayer, Prayer.isha);
      expect(current.day.date, DateTime(2026, 11, 30));
      expect(c.next(night).at, next.at);
    });

    test('sunrise can be skipped (it is not a prayer)', () {
      final now = at(7, 0);
      expect(c.next(now).prayer, Prayer.sunrise);
      expect(c.next(now, includeSunrise: false).prayer, Prayer.dhuhr);
    });
  });

  group('time zones and daylight saving', () {
    test('Istanbul keeps UTC+3 all year', () {
      final c = calc(istanbul);
      for (final d in [DateTime(2027, 1, 15), DateTime(2027, 7, 15)]) {
        expect(c.local(c.day(d)[Prayer.dhuhr]).timeZoneOffset.inHours, 3);
      }
    });

    for (final (place, spring, autumn) in [
      (berlin, DateTime(2027, 3, 28), DateTime(2027, 10, 31)),
      (london, DateTime(2027, 3, 28), DateTime(2027, 10, 31)),
    ]) {
      test('${place.name}: last Sundays of March and October', () {
        final c = calc(place, const CalcSettings(method: CalcMethod.mwl));
        for (final change in [spring, autumn]) {
          final before = c.day(Dates.addDays(change, -1));
          final on = c.day(change);
          final after = c.day(Dates.addDays(change, 1));
          // Every time is on its own calendar day, in order.
          for (final d in [before, on, after]) {
            for (var i = 0; i < Prayer.values.length; i++) {
              final t = c.local(d[Prayer.values[i]]);
              expect(DateTime(t.year, t.month, t.day), d.date);
              if (i > 0) {
                expect(
                  d[Prayer.values[i]].isAfter(d[Prayer.values[i - 1]]),
                  isTrue,
                );
              }
            }
          }
          // Dhuhr moves by about an hour on the clock, never by a day.
          final shift =
              c.local(after[Prayer.dhuhr]).hour -
              c.local(before[Prayer.dhuhr]).hour;
          expect(shift.abs(), 1);
          expect(
            after[Prayer.dhuhr].difference(before[Prayer.dhuhr]).inHours,
            inInclusiveRange(47, 49),
          );
        }
      });
    }

    test('a city far away shows its own clock, not the phone\'s', () {
      const jakarta = Place(
        name: 'Jakarta',
        country: 'ID',
        lat: -6.2146,
        lng: 106.8451,
        zone: 'Asia/Jakarta',
      );
      final c = calc(jakarta, const CalcSettings(method: CalcMethod.kemenag));
      final day = c.day(DateTime(2027, 2, 20));
      expect(c.local(day[Prayer.maghrib]).timeZoneOffset.inHours, 7);
      expect(c.local(day[Prayer.maghrib]).hour, 18);
      expect(c.dateAt(day[Prayer.fajr]), DateTime(2027, 2, 20));
    });
  });

  group('high latitudes', () {
    const oslo = Place(
      name: 'Oslo',
      country: 'NO',
      lat: 59.9127,
      lng: 10.7461,
      zone: 'Europe/Oslo',
    );
    const tromso = Place(
      name: 'Tromsø',
      country: 'NO',
      lat: 69.6496,
      lng: 18.957,
      zone: 'Europe/Oslo',
    );

    void sane(PrayerCalculator c, DateTime date) {
      final day = c.day(date);
      for (var i = 0; i < Prayer.values.length; i++) {
        final t = day[Prayer.values[i]];
        expect(t.millisecondsSinceEpoch.isFinite, isTrue);
        if (i > 0) {
          expect(
            t.isAfter(day[Prayer.values[i - 1]]),
            isTrue,
            reason: '${c.place.name} $date ${Prayer.values[i]}: $day',
          );
        }
      }
    }

    for (final method in [
      CalcMethod.diyanet,
      CalcMethod.mwl,
      CalcMethod.isna,
      CalcMethod.moonsighting,
      CalcMethod.uoif,
    ]) {
      for (final rule in HighLatitudeRule.values) {
        test('Oslo all of June, ${method.name}, ${rule.name}: no gaps', () {
          final c = calc(
            oslo,
            CalcSettings(method: method, highLatitude: rule),
          );
          for (var d = 1; d <= 30; d++) {
            sane(c, DateTime(2027, 6, d));
          }
          // The twilight never ends there in June: estimates.
          expect(c.day(DateTime(2027, 6, 21)).highLatitude, isTrue);
          if (rule == HighLatitudeRule.auto) {
            expect(c.day(DateTime(2027, 1, 21)).highLatitude, isFalse);
          }
        });
      }
    }

    test('above the Arctic circle: midnight sun and polar night', () {
      for (final method in [CalcMethod.diyanet, CalcMethod.mwl]) {
        final c = calc(tromso, CalcSettings(method: method));
        sane(c, DateTime(2027, 6, 21));
        sane(c, DateTime(2027, 12, 21));
        expect(
          c.day(DateTime(2027, 6, 21)).highLatitude,
          isTrue,
          reason: '${method.name} ${c.day(DateTime(2027, 6, 21))}',
        );
      }
    });
  });

  test('user adjustments move each time by whole minutes', () {
    final plain = calc(istanbul).day(DateTime(2026, 11, 30));
    final adjusted = calc(
      istanbul,
      const CalcSettings(adjustments: {Prayer.fajr: -5, Prayer.isha: 10}),
    ).day(DateTime(2026, 11, 30));
    expect(
      adjusted[Prayer.fajr].difference(plain[Prayer.fajr]),
      const Duration(minutes: -5),
    );
    expect(
      adjusted[Prayer.isha].difference(plain[Prayer.isha]),
      const Duration(minutes: 10),
    );
    expect(adjusted[Prayer.dhuhr], plain[Prayer.dhuhr]);
  });

  test('Hanafi Asr is later than the standard one', () {
    final std = calc(istanbul).day(DateTime(2026, 11, 30));
    final hanafi = calc(
      istanbul,
      const CalcSettings(madhab: Madhab.hanafi),
    ).day(DateTime(2026, 11, 30));
    expect(
      hanafi[Prayer.asr].difference(std[Prayer.asr]).inMinutes,
      inInclusiveRange(30, 60),
    );
  });

  test('settings survive a round trip', () {
    const s = CalcSettings(
      method: CalcMethod.kemenag,
      madhab: Madhab.hanafi,
      highLatitude: HighLatitudeRule.seventhOfTheNight,
      adjustments: {Prayer.maghrib: 3, Prayer.fajr: 0},
    );
    expect(CalcSettings.fromMap(s.toMap()), s);
    expect(CalcSettings.fromMap(const {}), const CalcSettings());
    // Out-of-range offsets are clamped.
    expect(
      CalcSettings.fromMap(const {
        'adjustments': {'fajr': 99},
      }).adjustment(Prayer.fajr),
      10,
    );
  });

  test('default method per app language', () {
    expect(CalcMethodX.defaultFor('tr'), CalcMethod.diyanet);
    expect(CalcMethodX.defaultFor('de'), CalcMethod.diyanet);
    expect(CalcMethodX.defaultFor('id'), CalcMethod.kemenag);
    expect(CalcMethodX.defaultFor('fr'), CalcMethod.uoif);
    for (final l in ['en', 'es', 'pt']) {
      expect(CalcMethodX.defaultFor(l), CalcMethod.mwl);
    }
  });

  test('Qibla from Istanbul: south-east, about 2,400 km', () {
    final c = calc(istanbul);
    expect(c.qibla, closeTo(151.6, 0.5));
    expect(c.kaabaKm, closeTo(2390, 30));
  });
}
