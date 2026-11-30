import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tesbih_app/data/days.dart';
import 'package:tesbih_app/data/ramadan.dart';

DayTotal _day(int y, int m, int d, [Map<String, int>? counts]) =>
    DayTotal(DateTime(y, m, d), counts ?? {'subhanallah': 33});

Map<String, DayTotal> _byKey(Iterable<DayTotal> days) => {
  for (final d in days) d.key: d,
};

void main() {
  group('DayTotal', () {
    test('adds and takes back, never below zero', () {
      final d = _day(2026, 11, 30, {'subhanallah': 33, 'azim': 2});
      expect(d.total, 35);
      expect(d.plus({'azim': -1, 'tahlil': 4}).counts, {
        'subhanallah': 33,
        'azim': 1,
        'tahlil': 4,
      });
      // An undo past zero (the tap was counted yesterday) stays at zero,
      // and empty dhikr disappear.
      expect(d.plus({'azim': -5}).counts, {'subhanallah': 33});
      expect(d.plus({'subhanallah': -33, 'azim': -2}).isEmpty, isTrue);
    });

    test('round trip through its map; the day key is the id', () {
      final d = _day(2026, 3, 29, {'c-1': 7, 'salawat': 100});
      expect(DayTotal.fromMap(d.key, d.toMap()), d);
      expect(d.toMap()['total'], 107);
      expect(
        DayTotal.fromMap('20261130', {
          'counts': {'azim': 3, 'junk': 'x'},
        }),
        _day(2026, 11, 30, {'azim': 3}),
      );
    });

    test('applying deltas creates the days it needs', () {
      final days = applyDeltas(_byKey([_day(2026, 11, 29)]), {
        '20261129': {'subhanallah': 1},
        '20261130': {'azim': 5, 'tahlil': 0},
      });
      expect(days['20261129']!.total, 34);
      expect(days['20261130']!.counts, {'azim': 5});
    });
  });

  group('streaks', () {
    test('ends today, or yesterday while today is still empty', () {
      final days = _byKey([
        _day(2026, 11, 26),
        _day(2026, 11, 27),
        _day(2026, 11, 28),
        _day(2026, 11, 29),
      ]);
      expect(dayStreak(days, DateTime(2026, 11, 29, 20)), 4);
      expect(dayStreak(days, DateTime(2026, 11, 30, 9)), 4);
      // A missed day breaks it.
      expect(dayStreak(days, DateTime(2026, 12, 1)), 0);
      expect(dayStreak({}, DateTime(2026, 12, 1)), 0);
    });

    test('an emptied day does not count', () {
      final days = _byKey([
        _day(2026, 11, 28),
        DayTotal(DateTime(2026, 11, 29), const {}),
        _day(2026, 11, 30),
      ]);
      expect(dayStreak(days, DateTime(2026, 11, 30)), 1);
    });

    test('runs straight through both daylight-saving changes', () {
      // Europe: clocks back on 25 Oct 2026, forward on 28 Mar 2027.
      final autumn = _byKey([
        for (var d = 20; d <= 31; d++) _day(2026, 10, d),
        for (var d = 1; d <= 3; d++) _day(2026, 11, d),
      ]);
      expect(dayStreak(autumn, DateTime(2026, 11, 3, 23, 30)), 15);
      final spring = _byKey([for (var d = 25; d <= 31; d++) _day(2027, 3, d)]);
      expect(dayStreak(spring, DateTime(2027, 3, 31, 0, 5)), 7);
      expect(longestStreak({...autumn, ...spring}), 15);
    });

    test('the longest run', () {
      final days = _byKey([
        _day(2026, 10, 1),
        _day(2026, 10, 2),
        _day(2026, 10, 3),
        _day(2026, 10, 5),
        _day(2026, 11, 29),
        _day(2026, 11, 30),
      ]);
      expect(longestStreak(days), 3);
      expect(longestStreak({}), 0);
    });

    test('lifetime adds every day', () {
      expect(
        lifetimeTotal(
          _byKey([
            _day(2026, 1, 1, {'a': 10}),
            _day(2026, 11, 30, {'a': 5, 'b': 1}),
          ]),
        ),
        16,
      );
    });
  });

  group('stats', () {
    final days = _byKey([
      _day(2026, 11, 24, {'subhanallah': 33, 'alhamdulillah': 33}),
      _day(2026, 11, 25, {'salawat': 150}),
      _day(2026, 11, 28, {'subhanallah': 99, 'c-gone': 10}),
      _day(2026, 11, 30, {'subhanallah': 21}),
      _day(2026, 10, 1, {'tahlil': 500}),
    ]);
    final today = DateTime(2026, 11, 30, 18);

    test('a week: total, active days, best day, goal days, average', () {
      final s = statsFor(
        days,
        from: StatsRange.week.since(today),
        to: today,
        goal: 100,
      );
      expect(s.days, 7);
      expect(s.total, 66 + 150 + 109 + 21);
      expect(s.activeDays, 4);
      expect(s.best!.key, '20261125');
      expect(s.goalDays, 2);
      expect(s.dailyAverage, (346 / 7).round());
    });

    test('ranges and what free users see', () {
      expect(StatsRange.week.since(today), DateTime(2026, 11, 24));
      expect(StatsRange.month.since(today), DateTime(2026, 11, 1));
      expect(
        isRangeUnlocked(StatsRange.week, freeDays: 7, premium: false),
        true,
      );
      expect(
        isRangeUnlocked(StatsRange.month, freeDays: 7, premium: false),
        false,
      );
      expect(
        isRangeUnlocked(StatsRange.month, freeDays: 7, premium: true),
        true,
      );
      expect(
        isRangeUnlocked(StatsRange.month, freeDays: 30, premium: false),
        true,
      );
      bool open(DateTime d) =>
          isDayUnlocked(d, today, freeDays: 7, premium: false);
      expect(open(DateTime(2026, 11, 30)), isTrue);
      expect(open(DateTime(2026, 11, 24)), isTrue);
      expect(open(DateTime(2026, 11, 23)), isFalse);
      expect(
        isDayUnlocked(DateTime(2020), today, freeDays: 7, premium: true),
        isTrue,
      );
    });

    test('a daily series with the empty days filled in', () {
      final series = dailySeries(
        days,
        from: StatsRange.week.since(today),
        to: today,
      );
      expect(series, hasLength(7));
      expect(series.map((d) => d.total), [66, 150, 0, 0, 109, 0, 21]);
      expect(series.first.day, DateTime(2026, 11, 24));
      expect(
        dailySeries(days, from: StatsRange.month.since(today), to: today),
        hasLength(30),
      );
    });

    test('totals per dhikr, deleted ones together at the end', () {
      final totals = dhikrTotals(
        days,
        from: StatsRange.week.since(today),
        to: today,
        known: {'subhanallah', 'alhamdulillah', 'salawat'},
      );
      expect(totals.map((t) => (t.id, t.count)), [
        ('subhanallah', 153),
        ('salawat', 150),
        ('alhamdulillah', 33),
        (otherId, 10),
      ]);
      // October is out of range.
      expect(totals.any((t) => t.id == 'tahlil'), isFalse);
    });

    test('history is newest first, without empty days', () {
      final list = historyDays({
        ...days,
        '20261129': DayTotal(DateTime(2026, 11, 29), const {}),
      });
      expect(list.map((d) => d.key), [
        '20261130',
        '20261128',
        '20261125',
        '20261124',
        '20261001',
      ]);
    });
  });

  group('Ramadan', () {
    test('1448: 8 February – 8 March 2027, 29 days', () {
      expect(DateTime(2027, 2, 8).weekday, DateTime.monday);
      expect(ramadanDay(DateTime(2027, 2, 7, 23, 59)), isNull);
      expect(ramadanDay(DateTime(2027, 2, 8)), 1);
      expect(ramadanDay(DateTime(2027, 2, 8, 23, 59)), 1);
      expect(ramadanDay(DateTime(2027, 2, 9, 0, 1)), 2);
      expect(ramadanDay(DateTime(2027, 2, 28)), 21);
      expect(ramadanDay(DateTime(2027, 3, 1)), 22);
      expect(ramadanDay(DateTime(2027, 3, 8, 22)), 29);
      expect(ramadanDay(DateTime(2027, 3, 9)), isNull);
    });

    test('nothing outside Ramadan', () {
      expect(ramadanDay(DateTime(2026, 11, 30)), isNull);
      expect(ramadanDay(DateTime(2028, 2, 8)), isNull);
    });

    test('the table is sane', () {
      final starts = [
        for (final r in kRamadans) DateTime(r.year, r.month, r.day),
      ];
      expect(starts, orderedEquals([...starts]..sort()));
      for (final r in kRamadans) {
        expect(r.days, inInclusiveRange(29, 30));
        expect(r.hijriYear, greaterThanOrEqualTo(1448));
      }
      // Every day of every Ramadan is numbered once, in order.
      for (final r in kRamadans) {
        final first = DateTime(r.year, r.month, r.day);
        for (var i = 0; i < r.days; i++) {
          expect(ramadanDay(Dates.addDays(first, i)), i + 1);
        }
      }
    });
  });
}
