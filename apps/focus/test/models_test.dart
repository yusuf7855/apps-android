import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focus_app/data/models.dart';

/// A session from [start] lasting [minutes] (no pauses).
FocusSession _s(
  String id,
  DateTime start, {
  int minutes = 25,
  String? label,
  bool completed = true,
}) => FocusSession(
  id: id,
  start: start,
  end: start.add(Duration(minutes: minutes)),
  seconds: minutes * 60,
  labelId: label,
  completed: completed,
);

/// [count] completed sessions on [day] from 09:00, half an hour apart.
List<FocusSession> _day(DateTime day, int count, {String? label}) => [
  for (var i = 0; i < count; i++)
    _s(
      '${Dates.dayKey(day)}-$i',
      DateTime(day.year, day.month, day.day, 9, 30 * i),
      label: label,
    ),
];

final _winterZone = DateTime(2026, 1, 15).timeZoneName;
final _inEurope = _winterZone == 'CET';
final _inUs = _winterZone == 'EST';

void main() {
  group('session', () {
    test('serializes, keeps the day it started and never goes negative', () {
      final s = _s('a', DateTime(2026, 11, 30, 23, 50), label: 'code');
      final back = FocusSession.fromMap(
        'a',
        Map<String, Object?>.from(jsonDecode(jsonEncode(s.toMap())) as Map),
      );
      expect(back, s);
      expect(back.dayKey, '20261130');
      expect(s.toMap()['day'], '20261130');
      expect(
        FocusSession(
          id: 'n',
          start: DateTime(2026),
          end: DateTime(2026),
          seconds: -5,
        ).seconds,
        0,
      );
      // Old/partial records: completed by default, end from the length.
      final bare = FocusSession.fromMap('b', {
        'start': DateTime(2026, 11, 30, 9).millisecondsSinceEpoch,
        'seconds': 600,
      });
      expect(bare.completed, isTrue);
      expect(bare.end, DateTime(2026, 11, 30, 9, 10));
      expect(bare.labelId, isNull);
    });

    test('manual sessions and re-timing', () {
      final m = FocusSession.manual(
        id: 'm',
        start: DateTime(2026, 11, 30, 14),
        minutes: 50,
        labelId: 'reading',
      );
      expect((m.manual, m.completed), (true, true));
      expect(m.end, DateTime(2026, 11, 30, 14, 50));
      final s = _s('t', DateTime(2026, 11, 30, 9), completed: false);
      final moved = s.retimed(start: DateTime(2026, 11, 29, 20), minutes: 30);
      expect(moved.dayKey, '20261129');
      expect(moved.duration, const Duration(minutes: 30));
      expect(moved.completed, isFalse);
      expect(moved.manual, isTrue);
      expect(s.copyWith(labelId: () => 'code').labelId, 'code');
      expect(
        s.copyWith(labelId: () => 'code').copyWith(labelId: () => null).labelId,
        isNull,
      );
    });

    test('validation: future, too short/long, overlaps', () {
      final now = DateTime(2026, 11, 30, 12);
      final others = [_s('x', DateTime(2026, 11, 30, 9))]; // 09:00–09:25
      SessionProblem? check(DateTime start, int minutes, {DateTime? running}) =>
          validateSession(
            FocusSession.manual(id: 'new', start: start, minutes: minutes),
            others,
            now,
            runningSince: running,
          );
      expect(check(DateTime(2026, 11, 30, 11, 50), 25), SessionProblem.future);
      expect(check(DateTime(2026, 11, 30, 10), 0), SessionProblem.tooShort);
      expect(check(DateTime(2026, 11, 29, 6), 300), SessionProblem.tooLong);
      expect(check(DateTime(2026, 11, 30, 9, 20), 25), SessionProblem.overlap);
      expect(check(DateTime(2026, 11, 30, 8, 40), 25), SessionProblem.overlap);
      // Touching end-to-start is fine; so is editing the session itself.
      expect(check(DateTime(2026, 11, 30, 9, 25), 25), isNull);
      expect(check(DateTime(2026, 11, 30, 8, 35), 25), isNull);
      expect(
        validateSession(others.single.retimed(
          start: DateTime(2026, 11, 30, 9, 5),
          minutes: 25,
        ), others, now),
        isNull,
      );
      // Not over the focus session running right now.
      expect(
        check(
          DateTime(2026, 11, 30, 11, 20),
          30,
          running: DateTime(2026, 11, 30, 11, 40),
        ),
        SessionProblem.overlap,
      );
    });
  });

  group('days and streaks', () {
    final today = DateTime(2026, 11, 30);

    test('day totals: completed sessions and all focused time', () {
      final days = groupByDay([
        ..._day(today, 3),
        _s('p', DateTime(2026, 11, 30, 15), minutes: 12, completed: false),
        ..._day(DateTime(2026, 11, 29), 1),
      ]);
      final t = days['20261130']!;
      expect(t.completed, 3);
      expect(t.focused, const Duration(minutes: 3 * 25 + 12));
      expect(t.metGoal(3), isTrue);
      expect(t.metGoal(4), isFalse);
      expect(t.sessions.first.start, DateTime(2026, 11, 30, 9));
      expect(days['20261129']!.completed, 1);
      expect(days.containsKey('20261128'), isFalse);
    });

    test('goal streak: in progress today, broken by a short day', () {
      final days = groupByDay([
        for (var back = 1; back <= 5; back++)
          ..._day(Dates.addDays(today, -back), 4),
        ..._day(Dates.addDays(today, -6), 2), // missed the goal
        ..._day(Dates.addDays(today, -7), 4),
        ..._day(today, 2), // today still going
      ]);
      expect(goalStreak(days, today, 4), 5);
      expect(goalStreak(days, today, 2), 8);
      expect(goalStreak(days, Dates.addDays(today, 3), 4), 0);
      expect(longestGoalStreak(days, 4), 5);
      expect(longestGoalStreak(days, 1), 8);
      // Reaching the goal today extends it.
      final done = groupByDay([
        ...days.values.expand((d) => d.sessions),
        ..._day(today, 4).skip(2).map((s) => _s('${s.id}x', s.start)),
      ]);
      expect(goalStreak(done, today, 4), 6);
    });

    test('streaks walk calendar days across DST weekends', () {
      final days = groupByDay([
        for (var d = 20; d <= 31; d++) ..._day(DateTime(2026, 3, d), 4),
        for (var d = 20; d <= 31; d++) ..._day(DateTime(2026, 10, d), 4),
      ]);
      expect(goalStreak(days, DateTime(2026, 3, 31), 4), 12);
      expect(goalStreak(days, DateTime(2026, 10, 31), 4), 12);
      expect(longestGoalStreak(days, 4), 12);
    });
  });

  group('stats', () {
    final today = DateTime(2026, 11, 30);

    test('range totals, goal days and an average from the first day', () {
      final days = groupByDay([
        ..._day(Dates.addDays(today, -2), 4, label: 'work'),
        ..._day(Dates.addDays(today, -1), 2),
        _s('p', DateTime(2026, 11, 30, 8), minutes: 10, completed: false),
      ]);
      final week = statsFor(
        days,
        from: Dates.addDays(today, -6),
        to: today,
        goal: 4,
        firstDay: Dates.addDays(today, -2),
      );
      expect(week.days, 3); // not before the first session
      expect(week.activeDays, 3);
      expect(week.sessions, 6);
      expect(week.goalMet, 1);
      expect(week.focused, const Duration(minutes: 160));
      expect(week.dailyAverage, const Duration(minutes: 160 ~/ 3, seconds: 20));
      final whole = statsFor(
        days,
        from: Dates.addDays(today, -6),
        to: today,
        goal: 4,
      );
      expect(whole.days, 7);
      final none = statsFor(const {}, from: today, to: today, goal: 4);
      expect(none.dailyAverage, Duration.zero);
    });

    test('day buckets: per day, and weekly averages', () {
      final days = groupByDay([
        for (var back = 0; back < 14; back++)
          ..._day(Dates.addDays(today, -back), back.isEven ? 4 : 2),
      ]);
      final daily = dayBuckets(
        days,
        from: Dates.addDays(today, -6),
        to: today,
      );
      expect(daily, hasLength(7));
      expect(daily.last.sessions, 4);
      expect(daily.last.focused, const Duration(minutes: 100));
      final weekly = dayBuckets(
        days,
        from: Dates.addDays(today, -13),
        to: today,
        bucketDays: 7,
      );
      expect(weekly, hasLength(2));
      expect(weekly.first.sessions, closeTo(20 / 7, 1e-9));
      // A partial last bucket averages over its own days.
      final odd = dayBuckets(
        days,
        from: Dates.addDays(today, -8),
        to: today,
        bucketDays: 7,
      );
      expect(odd, hasLength(2));
      expect(odd.last.sessions, (4 + 2) / 2);
      expect(odd.last.start, Dates.addDays(today, -1));
    });

    test('label totals: most time first, deleted labels as none', () {
      final totals = labelTotals(
        [
          _s('a', DateTime(2026, 11, 30, 9), label: 'work'),
          _s('b', DateTime(2026, 11, 30, 10), label: 'work', minutes: 50),
          _s('c', DateTime(2026, 11, 30, 12), label: 'reading'),
          _s('d', DateTime(2026, 11, 30, 13)),
          _s('e', DateTime(2026, 11, 30, 14), label: 'c-gone', minutes: 5),
        ],
        known: {'work', 'reading', 'code'},
      );
      expect(totals, [
        const LabelTotal('work', Duration(minutes: 75), 2),
        const LabelTotal(null, Duration(minutes: 30), 2),
        const LabelTotal('reading', Duration(minutes: 25), 1),
      ]);
      // Ties: labels before "no label".
      final tie = labelTotals([
        _s('a', DateTime(2026, 11, 30, 9)),
        _s('b', DateTime(2026, 11, 30, 10), label: 'code'),
      ]);
      expect(tie.map((t) => t.labelId), ['code', null]);
      expect(labelTotals(const []), isEmpty);
    });

    test('focus by hour: split across hours and past midnight', () {
      final hours = hourTotals([
        _s('a', DateTime(2026, 11, 30, 9, 40)), // 20 min at 9, 5 at 10
        _s('b', DateTime(2026, 11, 30, 23, 50)), // 10 at 23, 15 at 0
        // Paused for 20 of its 50 minutes: 30 focused, spread evenly.
        FocusSession(
          id: 'c',
          start: DateTime(2026, 11, 30, 14),
          end: DateTime(2026, 11, 30, 14, 50),
          seconds: 30 * 60,
        ),
      ]);
      expect(hours[9], const Duration(minutes: 20));
      expect(hours[10], const Duration(minutes: 5));
      expect(hours[23], const Duration(minutes: 10));
      expect(hours[0], const Duration(minutes: 15));
      expect(hours[14], const Duration(minutes: 30));
      expect(
        hours.fold(Duration.zero, (a, b) => a + b),
        const Duration(minutes: 80),
      );
      // 14–16 (30 min) beats 9–11 (25); on a tie the window that starts
      // with focus wins (not 13–15, which has the same 30 min).
      expect(bestHours(hours), 14);
      expect(bestHours([...hours]..[10] = const Duration(minutes: 30)), 9);
      expect(bestHours(hours, width: 1), 14);
      // The window wraps past midnight.
      final night = hourTotals([_s('n', DateTime(2026, 11, 30, 23, 30), minutes: 60)]);
      expect(bestHours(night), 23);
      expect(bestHours(List.filled(24, Duration.zero)), isNull);
    });

    test('focus by hour keeps every minute across clock changes', () {
      for (final start in [
        DateTime(2026, 3, 29, 1, 40),
        DateTime(2026, 10, 25, 1, 40),
        DateTime(2026, 3, 8, 1, 40),
        DateTime(2026, 11, 1, 0, 40),
      ]) {
        final hours = hourTotals([_s('d', start, minutes: 90)]);
        expect(
          hours.fold(Duration.zero, (a, b) => a + b),
          const Duration(minutes: 90),
          reason: '$start',
        );
      }
    });

    test(
      'the spring-forward hour never gets focus time',
      skip: _inEurope || _inUs ? null : 'run with TZ=Europe/Berlin or America/New_York',
      () {
        final start = _inEurope
            ? DateTime(2026, 3, 29, 1, 40)
            : DateTime(2026, 3, 8, 1, 40);
        final hours = hourTotals([_s('d', start, minutes: 40)]);
        expect(hours[1], const Duration(minutes: 20));
        expect(hours[2], Duration.zero); // 02:00–03:00 doesn't exist
        expect(hours[3], const Duration(minutes: 20));
      },
    );
  });

  group('profile', () {
    test('defaults, round trip and clamping', () {
      const p = FocusProfile();
      expect(p.hasCustomDurations, isFalse);
      expect(FocusProfile.fromMap('me', p.toMap()), p);
      final custom = p.copyWith(focusMinutes: 50, autoStartFocus: true);
      expect(custom.hasCustomDurations, isTrue);
      expect(FocusProfile.fromMap('me', custom.toMap()), custom);
      final wild = FocusProfile.fromMap('me', {
        'focusMinutes': 500,
        'shortBreakMinutes': 0,
        'longBreakMinutes': 99,
        'dailyGoal': 0,
      });
      expect(wild.focusMinutes, kMaxFocusMinutes);
      expect(wild.shortBreakMinutes, kMinBreakMinutes);
      expect(wild.longBreakMinutes, kMaxBreakMinutes);
      expect(wild.dailyGoal, kMinDailyGoal);
      expect(FocusProfile.fromMap('me', const {}), const FocusProfile());
    });

    test('labels: built-ins and custom ones', () {
      expect(kBuiltInLabels.map((l) => l.id), [
        'work',
        'study',
        'reading',
        'writing',
        'code',
        'creative',
      ]);
      expect(kBuiltInLabels.every((l) => !l.isCustom), isTrue);
      final c = FocusLabel(
        id: '${kCustomLabelPrefix}x',
        emoji: '🎓',
        name: 'Thesis',
        createdAt: DateTime(2026, 11, 1),
      );
      expect(c.isCustom, isTrue);
      expect(FocusLabel.fromMap(c.id, c.toMap()), c);
      final long = FocusLabel.fromMap('c-y', {'name': 'x' * 80});
      expect(long.name!.length, kMaxLabelNameLength);
      expect(long.emoji, '🏷️');
    });
  });
}
