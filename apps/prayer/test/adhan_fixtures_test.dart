import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_app/data/calc/prayer_times.dart';
import 'package:prayer_app/data/places.dart';
import 'package:prayer_app/data/zones.dart';
import 'package:timezone/timezone.dart' as tz;

/// adhan-js' reference times (test/fixtures/adhan, MIT): our calculation
/// layer must match every day within each file's variance.
void main() {
  ensureTimeZones();

  CalcMethod method(String name) => switch (name) {
    'Turkey' => CalcMethod.diyanet,
    'Dubai' => CalcMethod.dubai,
    'Kuwait' => CalcMethod.kuwait,
    'Qatar' => CalcMethod.qatar,
    'MoonsightingCommittee' => CalcMethod.moonsighting,
    'UmmAlQura' => CalcMethod.ummAlQura,
    'Singapore' => CalcMethod.singapore,
    'Tehran' => CalcMethod.tehran,
    _ => throw ArgumentError(name),
  };

  DateTime parse(String date, String time, tz.Location loc) {
    final d = DateTime.parse(date);
    final m = RegExp(r'^(\d+):(\d+) (AM|PM)$').firstMatch(time)!;
    var hour = int.parse(m[1]!) % 12;
    if (m[3] == 'PM') hour += 12;
    return tz.TZDateTime(loc, d.year, d.month, d.day, hour, int.parse(m[2]!));
  }

  final files =
      Directory('test/fixtures/adhan')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  test('all eight reference cities are there', () {
    expect(files, hasLength(8));
  });

  for (final file in files) {
    final name = file.uri.pathSegments.last;
    test(name, () {
      final data = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
      final params = data['params']! as Map<String, Object?>;
      final variance = (data['variance'] as num?)?.toInt() ?? 0;
      final zone = params['timezone']! as String;
      final loc = tz.getLocation(zone);
      final calc = PrayerCalculator(
        Place(
          name: name,
          country: 'XX',
          lat: (params['latitude']! as num).toDouble(),
          lng: (params['longitude']! as num).toDouble(),
          zone: zone,
        ),
        CalcSettings(
          method: method(params['method']! as String),
          madhab: params['madhab'] == 'Hanafi'
              ? Madhab.hanafi
              : Madhab.standard,
          highLatitude: switch (params['highLatitudeRule']) {
            'SeventhOfTheNight' => HighLatitudeRule.seventhOfTheNight,
            'TwilightAngle' => HighLatitudeRule.twilightAngle,
            _ => HighLatitudeRule.middleOfTheNight,
          },
        ),
      );
      final times = (data['times']! as List).cast<Map<String, Object?>>();
      expect(times, isNotEmpty);
      for (final t in times) {
        final date = DateTime.parse(t['date']! as String);
        final day = calc.day(date);
        const keys = ['fajr', 'sunrise', 'dhuhr', 'asr', 'maghrib', 'isha'];
        for (var i = 0; i < 6; i++) {
          final expected = parse(
            t['date']! as String,
            t[keys[i]]! as String,
            loc,
          );
          final ours = day[Prayer.values[i]];
          expect(
            ours.difference(expected).inMinutes.abs(),
            lessThanOrEqualTo(variance),
            reason:
                '$name ${t['date']} ${keys[i]}: ${calc.local(ours)} vs $expected',
          );
        }
      }
    });
  }
}
