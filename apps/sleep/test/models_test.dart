import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_app/data/models.dart';

/// A finished night from [bed] lasting [length].
Night _night(
  String id,
  DateTime bed,
  Duration length, {
  int? quality,
  List<String> tags = const [],
}) => Night(
  id: id,
  bedtime: bed,
  wake: bed.add(length),
  quality: quality,
  tags: tags,
);

/// A night that ended on [day] at 07:00 after [hours] hours.
Night _endingOn(String id, DateTime day, {double hours = 8, int? quality}) {
  final wake = DateTime(day.year, day.month, day.day, 7);
  return Night(
    id: id,
    bedtime: wake.subtract(Duration(minutes: (hours * 60).round())),
    wake: wake,
    quality: quality,
  );
}

/// The zone the tests run in: DST checks with concrete numbers only make
/// sense in a zone with clock changes. Run them with
///   TZ=Europe/Berlin flutter test test/models_test.dart
///   TZ=America/New_York flutter test test/models_test.dart
final _winterZone = DateTime(2026, 1, 15).timeZoneName;
final _inEurope = _winterZone == 'CET';
final _inUs = _winterZone == 'EST';

void main() {
  group('night', () {
    test('duration, open nights and the day it counts for', () {
      final open = Night(id: 'a', bedtime: DateTime(2026, 11, 29, 23, 10));
      expect(open.isOpen, isTrue);
      expect(open.dayKey, isNull);
      expect(
        open.duration(DateTime(2026, 11, 30, 6, 40)),
        const Duration(hours: 7, minutes: 30),
      );
      // Never negative (e.g. the clock was moved back).
      expect(open.duration(DateTime(2026, 11, 29, 22)), Duration.zero);
      expect(open.metGoal(1), isFalse);

      final done = open.copyWith(wake: DateTime(2026, 11, 30, 7, 25));
      expect(done.isOpen, isFalse);
      expect(done.duration(), const Duration(hours: 8, minutes: 15));
      expect(done.metGoal(8 * 60), isTrue);
      expect(done.metGoal(8 * 60 + 16), isFalse);
      expect(Night(id: 'q', bedtime: open.bedtime, quality: 9).quality, 5);
      expect(Night(id: 'q', bedtime: open.bedtime, quality: 0).quality, 1);
    });

    test('a night crossing midnight belongs to the wake-up day', () {
      final night = _night(
        'nye',
        DateTime(2026, 12, 31, 23, 30),
        const Duration(hours: 7, minutes: 40),
      );
      expect(night.wake, DateTime(2027, 1, 1, 7, 10));
      expect(night.dayKey, '20270101');
      expect(night.toMap()['day'], '20270101');
      // An afternoon nap ends the same day.
      final nap = _night(
        'nap',
        DateTime(2026, 11, 30, 14),
        const Duration(minutes: 40),
      );
      expect(nap.dayKey, '20261130');
    });

    test('documents survive a JSON round trip (backups)', () {
      final night = Night(
        id: 'x',
        bedtime: DateTime(2026, 5, 1, 23, 12),
        wake: DateTime(2026, 5, 2, 6, 58),
        quality: 4,
        tags: const ['exercise', 'screen'],
        note: 'Slept with the window open',
      );
      final json = jsonDecode(jsonEncode(night.toMap())) as Map;
      expect(Night.fromMap('x', Map<String, Object?>.from(json)), night);
      final open = Night(id: 'o', bedtime: DateTime(2026, 5, 2, 23));
      expect(Night.fromMap('o', open.toMap()), open);
      // Junk and over-long notes are cleaned up.
      final odd = Night.fromMap('y', {
        'bed': 0,
        'tags': ['ok', 3, null],
        'note': 'x' * 900,
      });
      expect(odd.tags, ['ok']);
      expect(odd.note.length, kMaxNoteLength);
      expect(odd.quality, isNull);
    });
  });

  group('daylight saving', () {
    // EU: spring forward 2026-03-29, back 2026-10-25.
    // US: spring forward 2026-03-08, back 2026-11-01.
    final days = [
      DateTime(2026, 3, 29),
      DateTime(2026, 10, 25),
      DateTime(2026, 3, 8),
      DateTime(2026, 11, 1),
    ];

    test('durations are real time, whatever the wall clock says', () {
      for (final day in days) {
        final t = nightTimes(
          wakeDay: day,
          bedMinutes: 23 * 60,
          wakeMinutes: 7 * 60,
        );
        // Wall-clock times are what the user picked…
        expect(t.bedtime.hour, 23, reason: '$day');
        expect(Dates.addDays(t.bedtime, 1), Dates.dateOnly(day));
        expect((t.wake.hour, t.wake.minute), (7, 0));
        // …and the duration is the real time in between.
        final night = Night(id: 'd', bedtime: t.bedtime, wake: t.wake);
        final shift = t.wake.timeZoneOffset - t.bedtime.timeZoneOffset;
        expect(night.duration(), const Duration(hours: 8) - shift);
        expect(night.dayKey, Dates.dayKey(day));
      }
    });

    test(
      'Europe: 7 h when the clocks spring forward, 9 h when they fall back',
      skip: _inEurope ? null : 'run with TZ=Europe/Berlin',
      () {
        Duration slept(DateTime day) {
          final t = nightTimes(
            wakeDay: day,
            bedMinutes: 23 * 60,
            wakeMinutes: 7 * 60,
          );
          return Night(id: 'd', bedtime: t.bedtime, wake: t.wake).duration();
        }

        expect(slept(DateTime(2026, 3, 29)), const Duration(hours: 7));
        expect(slept(DateTime(2026, 10, 25)), const Duration(hours: 9));
        expect(slept(DateTime(2026, 3, 8)), const Duration(hours: 8));
        // A night is still a single day's sleep on the short night.
        final short = _endingOn('s', DateTime(2026, 3, 29));
        expect(short.duration(), const Duration(hours: 8));
        expect(short.dayKey, '20260329');
      },
    );

    test(
      'US: 7 h when the clocks spring forward, 9 h when they fall back',
      skip: _inUs ? null : 'run with TZ=America/New_York',
      () {
        Duration slept(DateTime day) {
          final t = nightTimes(
            wakeDay: day,
            bedMinutes: 23 * 60,
            wakeMinutes: 7 * 60,
          );
          return Night(id: 'd', bedtime: t.bedtime, wake: t.wake).duration();
        }

        expect(slept(DateTime(2026, 3, 8)), const Duration(hours: 7));
        expect(slept(DateTime(2026, 11, 1)), const Duration(hours: 9));
        expect(slept(DateTime(2026, 3, 29)), const Duration(hours: 8));
      },
    );

    test('streaks walk calendar days across DST weekends', () {
      for (final end in [DateTime(2026, 4, 2), DateTime(2026, 11, 4)]) {
        final nights = [
          for (var back = 0; back < 10; back++)
            _endingOn('d$back', Dates.addDays(end, -back)),
        ];
        final byDay = groupByDay(nights);
        expect(byDay, hasLength(10));
        expect(loggedStreak(byDay.keys, end), 10);
        expect(goalStreak(byDay, end, 8 * 60), 10);
      }
    });
  });

  group('times from the wheels', () {
    test('bedtime is the latest one before waking up', () {
      final day = DateTime(2026, 11, 30);
      var t = nightTimes(
        wakeDay: day,
        bedMinutes: 23 * 60 + 15,
        wakeMinutes: 7 * 60,
      );
      expect(t.bedtime, DateTime(2026, 11, 29, 23, 15));
      expect(t.wake, DateTime(2026, 11, 30, 7));

      t = nightTimes(wakeDay: day, bedMinutes: 90, wakeMinutes: 9 * 60);
      expect(t.bedtime, DateTime(2026, 11, 30, 1, 30));

      // A nap.
      t = nightTimes(wakeDay: day, bedMinutes: 13 * 60, wakeMinutes: 870);
      expect(t.bedtime, DateTime(2026, 11, 30, 13));
      expect(t.wake, DateTime(2026, 11, 30, 14, 30));

      // Across a month and a year.
      t = nightTimes(
        wakeDay: DateTime(2027, 1, 1),
        bedMinutes: 22 * 60,
        wakeMinutes: 6 * 60,
      );
      expect(t.bedtime, DateTime(2026, 12, 31, 22));
    });

    test('clock math on the 24-hour circle', () {
      expect(clockDelta(23 * 60 + 30, 15), 45);
      expect(clockDelta(15, 23 * 60 + 30), -45);
      expect(clockDelta(0, 12 * 60), 720);
      expect(meanClock([23 * 60 + 30, 30]), 0);
      expect(meanClock([22 * 60, 23 * 60]), 22 * 60 + 30);
      expect(meanClock([7 * 60]), 7 * 60);
      expect(meanClock(const []), isNull);
      // 23:00 ± 30 min: about 24 minutes of spread.
      expect(clockSpread([23 * 60, 23 * 60 + 30, 22 * 60 + 30]), 24);
      expect(clockSpread([23 * 60 + 50, 10]), 10);
      expect(clockSpread([23 * 60]), isNull);
      expect(roundClock(23 * 60 + 12), 23 * 60 + 10);
      expect(roundClock(23 * 60 + 58), 0);
      expect(minutesOfDay(DateTime(2026, 1, 1, 6, 45)), 405);
    });

    test('the bedtime ahead, or the one you are past in the small hours', () {
      // Target 23:00.
      expect(
        upcomingBedtime(DateTime(2026, 11, 30, 21), 23 * 60),
        DateTime(2026, 11, 30, 23),
      );
      expect(
        upcomingBedtime(DateTime(2026, 11, 30, 9), 23 * 60),
        DateTime(2026, 11, 30, 23),
      );
      expect(
        upcomingBedtime(DateTime(2026, 12, 1, 0, 40), 23 * 60),
        DateTime(2026, 11, 30, 23),
      );
      // Target 00:30: the next calendar date.
      expect(
        upcomingBedtime(DateTime(2026, 11, 30, 22), 30),
        DateTime(2026, 12, 1, 0, 30),
      );
      expect(
        upcomingBedtime(DateTime(2026, 12, 1, 0, 10), 30),
        DateTime(2026, 12, 1, 0, 30),
      );
      expect(
        upcomingBedtime(DateTime(2026, 12, 1, 6), 30),
        DateTime(2026, 12, 2, 0, 30),
      );
    });

    test('missed nights: last night, else the one before', () {
      expect(
        missedNightDay(DateTime(2026, 11, 30, 9), loggedToday: false),
        DateTime(2026, 11, 30),
      );
      expect(
        missedNightDay(DateTime(2026, 11, 30, 9), loggedToday: true),
        DateTime(2026, 11, 29),
      );
      // At 02:00 last night isn't over yet.
      expect(
        missedNightDay(DateTime(2026, 11, 30, 2), loggedToday: false),
        DateTime(2026, 11, 29),
      );
    });

    test('missed nights skip nights already logged', () {
      // Daily logger: today's and yesterday's nights are in, so the sheet
      // offers the night before (it used to open on a logged one and say
      // "overlaps another night" before anything was touched).
      expect(
        missedNightDay(
          DateTime(2026, 12, 1, 9),
          loggedToday: true,
          loggedDays: {'20261201', '20261130'},
        ),
        DateTime(2026, 11, 29),
      );
      // Across a month end.
      expect(
        missedNightDay(
          DateTime(2026, 3, 2, 9),
          loggedToday: false,
          loggedDays: {'20260302', '20260301', '20260228'},
        ),
        DateTime(2026, 2, 27),
      );
      // A whole week logged: the first candidate after all, not a night
      // from weeks ago.
      final all = {
        for (var i = 0; i < 8; i++)
          Dates.dayKey(Dates.addDays(DateTime(2026, 12, 1), -i)),
      };
      expect(
        missedNightDay(
          DateTime(2026, 12, 1, 9),
          loggedToday: true,
          loggedDays: all,
        ),
        DateTime(2026, 11, 30),
      );
    });

    test('a forgotten night ends at the usual wake-up, if plausible', () {
      DateTime suggest(DateTime bed) =>
          suggestedWake(bed, usualWakeMinutes: 7 * 60, goalMinutes: 8 * 60);
      expect(
        suggest(DateTime(2026, 11, 28, 23, 10)),
        DateTime(2026, 11, 29, 7),
      );
      expect(suggest(DateTime(2026, 11, 29, 1, 30)), DateTime(2026, 11, 29, 7));
      // A night-shift sleep from 08:00: goal length instead of 23 hours.
      expect(suggest(DateTime(2026, 11, 29, 8)), DateTime(2026, 11, 29, 16));
      // Just before the usual time: not a 1-hour night either.
      expect(suggest(DateTime(2026, 11, 29, 6)), DateTime(2026, 11, 29, 14));
    });

    test('usual times: circular means of recent nights, else the targets', () {
      expect(usualTimes(const [], fallbackBed: 1380, fallbackWake: 420), (
        bed: 1380,
        wake: 420,
      ));
      final day = DateTime(2026, 11, 30);
      final nights = [
        for (final (i, bed) in [23 * 60 + 40, 23 * 60 + 50, 20, 10].indexed)
          () {
            final t = nightTimes(
              wakeDay: Dates.addDays(day, -i),
              bedMinutes: bed,
              wakeMinutes: 7 * 60 + 3 * i,
            );
            return Night(id: '$i', bedtime: t.bedtime, wake: t.wake);
          }(),
        // An open night doesn't count.
        Night(id: 'open', bedtime: DateTime(2026, 11, 30, 21)),
      ];
      final usual = usualTimes(nights, fallbackBed: 1380, fallbackWake: 420);
      expect(usual.bed, 0); // around midnight, not noon
      expect(usual.wake, 7 * 60 + 5);
      // Only the most recent nights.
      final recent = usualTimes(
        nights,
        fallbackBed: 0,
        fallbackWake: 0,
        count: 2,
      );
      expect(recent.bed, 23 * 60 + 45);
    });
  });

  group('days and stats', () {
    final today = DateTime(2026, 11, 30);

    test('nights are grouped by wake-up day', () {
      final nights = [
        _endingOn('a', today, hours: 6, quality: 2),
        _night(
          'nap',
          DateTime(2026, 11, 30, 14),
          const Duration(minutes: 30),
          quality: 4,
        ),
        _endingOn('b', Dates.addDays(today, -1), hours: 8.5),
        Night(id: 'open', bedtime: DateTime(2026, 11, 30, 22)),
      ];
      final days = groupByDay(nights);
      expect(days.keys.toSet(), {'20261130', '20261129'});
      final d = days['20261130']!;
      expect(d.nights.map((n) => n.id), ['a', 'nap']);
      expect(d.total, const Duration(hours: 6, minutes: 30));
      expect(d.main.id, 'a');
      expect(d.quality, 3);
      expect(days['20261129']!.quality, isNull);
      expect(
        daysBetween(days, Dates.addDays(today, -1), today).map((d) => d.key),
        ['20261129', '20261130'],
      );
    });

    test('averages, consistency, sleep debt and goals over a range', () {
      final nights = [
        // Bedtimes 23:00, 23:30, 22:30, 00:00; lengths 8, 7, 9, 6 h.
        for (final (i, (bed, hours, q)) in [
          (23 * 60, 8, 4),
          (23 * 60 + 30, 7, 3),
          (22 * 60 + 30, 9, 5),
          (0, 6, 2),
        ].indexed)
          () {
            final wakeDay = Dates.addDays(today, -i);
            final t = nightTimes(
              wakeDay: wakeDay,
              bedMinutes: bed,
              wakeMinutes: (bed + hours * 60) % kMinutesPerDay,
            );
            return Night(
              id: '$i',
              bedtime: t.bedtime,
              wake: t.wake,
              quality: q,
            );
          }(),
        // Outside the range.
        _endingOn('old', Dates.addDays(today, -10), hours: 3, quality: 1),
      ];
      final days = groupByDay(nights);
      final stats = statsFor(
        days,
        from: Dates.addDays(today, -6),
        to: today,
        goalMinutes: 8 * 60,
      );
      expect(stats.days, 4);
      expect(stats.average, const Duration(hours: 7, minutes: 30));
      expect(stats.quality, 3.5);
      // Bedtimes spread around 23:15: sqrt((15² + 15² + 45² + 45²) / 4).
      expect(stats.bedtime, 23 * 60 + 15);
      expect(stats.spread, 34);
      // Debt: 1 h + 2 h short; the 9 h night doesn't pay it back.
      expect(stats.debt, const Duration(hours: 3));
      expect(stats.goalMet, 2);

      final empty = statsFor(
        days,
        from: Dates.addDays(today, -30),
        to: Dates.addDays(today, -20),
        goalMinutes: 480,
      );
      expect(empty.days, 0);
      expect(empty.average, isNull);
      expect(empty.spread, isNull);
      expect(empty.debt, Duration.zero);
    });

    test('duration buckets: per day, or weekly averages', () {
      final days = groupByDay([
        _endingOn('a', today, hours: 7),
        _endingOn('b', Dates.addDays(today, -2), hours: 9),
        _endingOn('c', Dates.addDays(today, -8), hours: 6),
      ]);
      final daily = durationBuckets(
        days,
        from: Dates.addDays(today, -6),
        to: today,
      );
      expect(daily, hasLength(7));
      expect(daily.map((b) => b.hours), [null, null, null, null, 9, null, 7]);
      final weekly = durationBuckets(
        days,
        from: Dates.addDays(today, -13),
        to: today,
        bucketDays: 7,
      );
      expect(weekly.map((b) => b.hours), [6, 8]);
      expect(weekly.last.start, Dates.addDays(today, -6));
    });
  });

  group('streaks', () {
    final today = DateTime(2026, 11, 30);

    test('nights logged in a row, ending today or yesterday', () {
      Iterable<String> keys(List<int> backs) => [
        for (final b in backs) Dates.dayKey(Dates.addDays(today, -b)),
      ];
      expect(loggedStreak(keys([0, 1, 2]), today), 3);
      // Tonight's log is still to come: yesterday's streak stands.
      expect(loggedStreak(keys([1, 2, 3, 4]), today), 4);
      expect(loggedStreak(keys([2, 3]), today), 0);
      expect(loggedStreak(keys([0, 1, 3]), today), 2);
      expect(loggedStreak(const [], today), 0);
    });

    test('goal streak and its milestones', () {
      final days = groupByDay([
        _endingOn('0', today, hours: 8.2),
        _endingOn('1', Dates.addDays(today, -1), hours: 8),
        _endingOn('2', Dates.addDays(today, -2), hours: 8.5),
        _endingOn('3', Dates.addDays(today, -3), hours: 6),
        _endingOn('4', Dates.addDays(today, -4), hours: 9),
      ]);
      expect(goalStreak(days, today, 8 * 60), 3);
      expect(goalStreak(days, today, 6 * 60), 5);
      expect(goalMilestone(before: 2, after: 3), 3);
      expect(goalMilestone(before: 3, after: 3), isNull); // edit, no growth
      expect(goalMilestone(before: 3, after: 4), isNull);
      expect(goalMilestone(before: 6, after: 7), 7);
    });
  });

  group('what affects your sleep', () {
    final today = DateTime(2026, 11, 30);

    List<Night> sample() => [
      for (var i = 0; i < 12; i++)
        () {
          final caffeine = i % 3 == 0;
          final exercise = i % 3 == 1;
          final hours = 7.5 - (caffeine ? 1 : 0) + (exercise ? 0.5 : 0);
          return Night(
            id: '$i',
            bedtime: Dates.addDays(
              today,
              -i,
            ).subtract(Duration(minutes: (hours * 60).round())),
            wake: Dates.addDays(today, -i),
            quality: 3 - (caffeine ? 1 : 0) + (exercise ? 1 : 0),
            tags: [if (caffeine) 'caffeine', if (exercise) 'exercise', 'nap'],
          );
        }(),
    ];

    test('averages with and without each tag, helpful first', () {
      final impacts = tagImpacts(sample());
      final byId = {for (final i in impacts) i.tagId: i};
      // Every night has "nap": nothing to compare with.
      expect(byId.keys, ['exercise', 'caffeine']);
      final caffeine = byId['caffeine']!;
      expect(caffeine.count, 4);
      expect(caffeine.qualityWith, 2);
      expect(caffeine.qualityWithout, 3.5);
      expect(caffeine.qualityDelta, closeTo(-1.5, 1e-9));
      expect(caffeine.durationWith, const Duration(hours: 6, minutes: 30));
      expect(caffeine.durationDelta.isNegative, isTrue);
      final exercise = byId['exercise']!;
      expect(exercise.qualityDelta, closeTo(1.5, 1e-9));
      expect(exercise.durationDelta, greaterThan(Duration.zero));
    });

    test('needs enough nights (and ratings) on both sides', () {
      final nights = sample();
      expect(tagImpacts(nights.take(4)), isEmpty);
      expect(tagImpacts(nights, minSamples: 5), isEmpty);
      // Without ratings there is still a duration comparison.
      final unrated = [
        for (final n in nights)
          Night(id: n.id, bedtime: n.bedtime, wake: n.wake, tags: n.tags),
      ];
      final caffeine = tagImpacts(unrated)
          .firstWhere((i) => i.tagId == 'caffeine');
      expect(caffeine.qualityDelta, isNull);
      expect(caffeine.durationDelta.isNegative, isTrue);
      // Open nights never count.
      expect(
        tagImpacts([
          ...nights.take(4),
          for (var i = 0; i < 8; i++)
            Night(
              id: 'o$i',
              bedtime: DateTime(2026, 12, 1),
              tags: const ['caffeine'],
            ),
        ]),
        isEmpty,
      );
    });

    test('nights since a day', () {
      final nights = sample();
      expect(nightsSince(nights, Dates.addDays(today, -2)), hasLength(3));
    });
  });

  group('validation', () {
    final now = DateTime(2026, 11, 30, 9);
    final existing = [
      _night('a', DateTime(2026, 11, 29, 23), const Duration(hours: 8)),
    ];

    test('future, too short, too long and overlapping nights', () {
      NightProblem? check(DateTime bed, DateTime? wake) => validateNight(
        Night(id: 'new', bedtime: bed, wake: wake),
        existing,
        now,
      );
      expect(check(DateTime(2026, 11, 30, 9, 30), null), NightProblem.future);
      expect(
        check(DateTime(2026, 11, 29, 1), DateTime(2026, 11, 30, 10)),
        NightProblem.future,
      );
      expect(
        check(DateTime(2026, 11, 28, 23), DateTime(2026, 11, 28, 23, 5)),
        NightProblem.tooShort,
      );
      expect(
        check(DateTime(2026, 11, 27, 1), DateTime(2026, 11, 27, 23)),
        NightProblem.tooLong,
      );
      expect(
        check(DateTime(2026, 11, 30, 6), DateTime(2026, 11, 30, 8)),
        NightProblem.overlap,
      );
      // Touching end-to-start is fine; so is the night itself.
      expect(
        check(DateTime(2026, 11, 30, 7), DateTime(2026, 11, 30, 8)),
        isNull,
      );
      expect(validateNight(existing.single, existing, now), isNull);
      // An open night lasts until now.
      final open = Night(id: 'o', bedtime: DateTime(2026, 11, 30, 8));
      expect(
        validateNight(
          Night(
            id: 'n',
            bedtime: DateTime(2026, 11, 30, 8, 30),
            wake: DateTime(2026, 11, 30, 8, 50),
          ),
          [open],
          now,
        ),
        NightProblem.overlap,
      );
    });
  });

  group('profile and ranges', () {
    test('defaults, clamping and a round trip', () {
      const p = SleepProfile();
      expect(p.goal, const Duration(hours: 8));
      expect(p.morningNudgeMinutes, 7 * 60 + 30);
      expect(SleepProfile.fromMap('me', p.toMap()), p);
      final odd = SleepProfile.fromMap('me', {
        'goalMinutes': 30,
        'bedtimeMinutes': 99999,
        'reminderLead': 17,
        'bedtimeReminder': false,
      });
      expect(odd.goalMinutes, kMinGoalMinutes);
      expect(odd.bedtimeMinutes, kMinutesPerDay - 1);
      expect(odd.reminderLead, kDefaultReminderLead);
      expect(odd.bedtimeReminder, isFalse);
      expect(odd.morningNudge, isTrue);
      expect(
        const SleepProfile(wakeMinutes: 23 * 60 + 45).morningNudgeMinutes,
        15,
      );
    });

    test('free users see the ranges up to sleep.freeHistoryDays', () {
      expect(
        isRangeUnlocked(InsightRange.week, freeDays: 7, premium: false),
        isTrue,
      );
      expect(
        isRangeUnlocked(InsightRange.month, freeDays: 7, premium: false),
        isFalse,
      );
      expect(
        isRangeUnlocked(InsightRange.month, freeDays: 30, premium: false),
        isTrue,
      );
      expect(
        isRangeUnlocked(InsightRange.quarter, freeDays: 7, premium: true),
        isTrue,
      );
      expect(
        InsightRange.week.since(DateTime(2026, 11, 30, 15)),
        DateTime(2026, 11, 24),
      );
    });
  });
}
