import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_app/data/calc/prayer_times.dart';
import 'package:prayer_app/data/places.dart';
import 'package:prayer_app/data/zones.dart';
import 'package:timezone/timezone.dart' as tz;

/// Diyanet's official 2026 tables (test/fixtures/diyanet_2026.json, fetched
/// once by tool/diyanet_fixture.py) against our Diyanet method.
void main() {
  ensureTimeZones();
  final db = CityDatabase.parse(
    File('assets/data/cities.tsv').readAsStringSync(),
  );
  final fixture = jsonDecode(
    File('test/fixtures/diyanet_2026.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final cities = (fixture['cities']! as List).cast<Map<String, Object?>>();
  const countries = {
    'İstanbul': 'TR', 'Ankara': 'TR', 'İzmir': 'TR', 'Antalya': 'TR', //
    'Erzurum': 'TR', 'Van': 'TR', 'Berlin': 'DE', 'Hamburg': 'DE',
    'Amsterdam': 'NL', 'London': 'GB', 'Oslo': 'NO', 'Paris': 'FR',
    'Vienna': 'AT', 'Madrid': 'ES', 'Baku': 'AZ', 'New York': 'US',
    'Cairo': 'EG', 'Jakarta': 'ID', 'Sydney': 'AU', 'Brussels': 'BE',
    'Zürich': 'CH', 'Rome': 'IT', 'Sofia': 'BG', 'Stockholm': 'SE',
    'Toronto': 'CA',
  };

  int minutes(String hm) =>
      int.parse(hm.substring(0, 2)) * 60 + int.parse(hm.substring(3));

  /// Per city: the largest deviation (minutes) per time, on ordinary days
  /// and on days we mark as high-latitude estimates.
  final report = <String, (List<int>, List<int>, int)>{};
  for (final c in cities) {
    final name = c['name']! as String;
    final calc = PrayerCalculator(
      Place(
        name: name,
        country: countries[name]!,
        lat: (c['lat']! as num).toDouble(),
        lng: (c['lng']! as num).toDouble(),
        zone: c['tz']! as String,
      ),
      const CalcSettings(),
      highLatitudeCountries: db.highLatitudeCountries,
    );
    final normal = List.filled(6, 0);
    final estimated = List.filled(6, 0);
    var estimatedDays = 0;
    for (final row in (c['days']! as List).cast<List<Object?>>()) {
      final day = calc.day(DateTime.parse(row[0]! as String));
      if (day.highLatitude) estimatedDays++;
      for (var i = 0; i < 6; i++) {
        final l = calc.local(day[Prayer.values[i]]);
        var ours = l.hour * 60 + l.minute;
        final theirs = minutes(row[i + 1]! as String);
        // Isha after midnight.
        if (ours - theirs > 720) ours -= 1440;
        if (theirs - ours > 720) ours += 1440;
        final d = (ours - theirs).abs();
        final into = day.highLatitude ? estimated : normal;
        if (d > into[i]) into[i] = d;
      }
    }
    report[name] = (normal, estimated, estimatedDays);
  }

  test('every city and day of 2026 is in the fixture', () {
    expect(cities, hasLength(countries.length));
    for (final c in cities) {
      expect((c['days']! as List), hasLength(365), reason: '${c['name']}');
    }
  });

  test('±1 minute on every ordinary day, everywhere', () {
    for (final e in report.entries) {
      expect(
        e.value.$1.every((d) => d <= 1),
        isTrue,
        reason: '${e.key}: ${e.value.$1}',
      );
    }
  });

  test('Turkey and every city up to 45° never needs an estimate', () {
    for (final c in cities) {
      if (((c['lat']! as num).abs()) > 45) continue;
      expect(report[c['name']]!.$3, 0, reason: '${c['name']}');
    }
  });

  test('high-latitude summer: estimates stay close to Diyanet', () {
    for (final e in report.entries) {
      final (_, estimated, days) = e.value;
      if (days == 0) continue;
      // Sunrise, Dhuhr, Asr and Maghrib keep to the minute; Diyanet moves
      // sunrise by a few minutes only around midsummer far north.
      final far = const {'Oslo', 'Stockholm'}.contains(e.key);
      expect(estimated[1], lessThanOrEqualTo(far ? 8 : 1), reason: e.key);
      for (final i in [2, 3, 4]) {
        expect(estimated[i], lessThanOrEqualTo(1), reason: '${e.key} $i');
      }
      // Fajr and Isha: Diyanet's own summer rule, approximated.
      expect(estimated[0], lessThanOrEqualTo(12), reason: '${e.key} fajr');
      expect(estimated[5], lessThanOrEqualTo(12), reason: '${e.key} isha');
    }
  });

  test('the fixture Hijri column agrees on Ramadan 1447', () {
    final ist = cities.first;
    final starts = {
      for (final row in (ist['days']! as List).cast<List<Object?>>())
        if ((row[7]! as String).startsWith('1 '))
          (row[7]! as String).split(' ')[1]: row[0],
    };
    expect(starts['Ramazan'], '2026-02-19');
    expect(starts['Şevval'], '2026-03-20');
  });

  test('times are in the city zone, whatever the device zone', () {
    // Istanbul has no DST (UTC+3 all year).
    final ist = PrayerCalculator(
      const Place(
        name: 'İstanbul',
        country: 'TR',
        lat: 41.01384,
        lng: 28.94966,
        zone: 'Europe/Istanbul',
      ),
      const CalcSettings(),
      highLatitudeCountries: db.highLatitudeCountries,
    );
    final day = ist.day(DateTime(2026, 11, 30));
    String hm(DateTime t) {
      final l = tz.TZDateTime.from(t, ist.location);
      return '${l.hour.toString().padLeft(2, '0')}:${l.minute.toString().padLeft(2, '0')}';
    }

    // Diyanet, İstanbul, 30 Nov 2026.
    expect(
      [for (final p in Prayer.values) hm(day[p])],
      ['06:31', '08:01', '12:58', '15:22', '17:44', '19:09'],
    );
    expect(day[Prayer.dhuhr].isUtc, isTrue);
    expect(day[Prayer.dhuhr], DateTime.utc(2026, 11, 30, 9, 58));
  });

  // The summary that goes into the docs:
  //   flutter test test/diyanet_test.dart --plain-name report
  test('report', () {
    for (final e in report.entries) {
      // ignore: avoid_print
      print(
        '${e.key.padRight(10)} ordinary max ${e.value.$1}  '
        'estimated (${e.value.$3} days) max ${e.value.$2}',
      );
    }
  });
}
