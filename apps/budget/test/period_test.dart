import 'package:app_core/app_core.dart';
import 'package:budget_app/data/period.dart';
import 'package:flutter_test/flutter_test.dart';

DateTime d(int y, int m, int day) => DateTime(y, m, day);

void main() {
  group('BudgetPeriod.of', () {
    test('start day 1 is the calendar month', () {
      final p = BudgetPeriod.of(d(2026, 11, 30), 1);
      expect(p.start, d(2026, 11, 1));
      expect(p.end, d(2026, 11, 30));
      expect(p.nextStart, d(2026, 12, 1));
      expect(p.days, 30);
      expect(p.key, '20261101');
    });

    test('payday on the 15th: 15 Nov – 14 Dec', () {
      for (final day in [d(2026, 11, 15), d(2026, 11, 30), d(2026, 12, 14)]) {
        final p = BudgetPeriod.of(day, 15);
        expect(p.start, d(2026, 11, 15), reason: '$day');
        expect(p.end, d(2026, 12, 14), reason: '$day');
        expect(p.days, 30);
      }
      // The day before payday still belongs to the previous period.
      expect(BudgetPeriod.of(d(2026, 11, 14), 15).start, d(2026, 10, 15));
      expect(BudgetPeriod.of(d(2026, 12, 15), 15).start, d(2026, 12, 15));
    });

    test('periods cross the new year', () {
      final p = BudgetPeriod.of(d(2027, 1, 3), 20);
      expect(p.start, d(2026, 12, 20));
      expect(p.end, d(2027, 1, 19));
      expect(p.days, 31);
      final jan = BudgetPeriod.of(d(2026, 1, 10), 25);
      expect(jan.start, d(2025, 12, 25));
      expect(jan.end, d(2026, 1, 24));
    });

    test('month lengths: February, leap years and 31-day months', () {
      expect(BudgetPeriod.of(d(2026, 2, 10), 1).days, 28);
      expect(BudgetPeriod.of(d(2028, 2, 10), 1).days, 29);
      expect(BudgetPeriod.of(d(2028, 2, 29), 1).end, d(2028, 2, 29));
      expect(BudgetPeriod.of(d(2026, 1, 31), 1).days, 31);
      // A payday on the 28th: 28 Jan – 27 Feb is 31 days, 28 Feb – 27 Mar
      // 28 days (2026 is not a leap year).
      expect(BudgetPeriod.of(d(2026, 2, 1), 28).days, 31);
      final feb = BudgetPeriod.of(d(2026, 3, 1), 28);
      expect(feb.start, d(2026, 2, 28));
      expect(feb.end, d(2026, 3, 27));
      expect(feb.days, 28);
      // ...and in a leap year 28 Feb – 27 Mar is 29 days.
      expect(BudgetPeriod.of(d(2028, 3, 1), 28).days, 29);
      // The 29th–31st of a month all fall into the period that started
      // on the 28th.
      for (final day in [29, 30, 31]) {
        expect(BudgetPeriod.of(d(2026, 1, day), 28).start, d(2026, 1, 28));
      }
    });

    test('the start day is clamped to 1–28', () {
      expect(BudgetPeriod.of(d(2026, 5, 31), 31).startDay, 28);
      expect(BudgetPeriod.of(d(2026, 5, 31), 0).startDay, 1);
    });

    test('periods tile the calendar: no gaps, no overlaps', () {
      for (final startDay in [1, 2, 10, 15, 27, 28]) {
        var p = BudgetPeriod.of(d(2025, 12, 1), startDay);
        for (var i = 0; i < 30; i++) {
          final next = p.next;
          expect(Dates.daysBetween(p.end, next.start), 1, reason: '$p');
          expect(next.previous, p);
          expect(p.contains(p.start) && p.contains(p.end), isTrue);
          expect(p.contains(next.start), isFalse);
          expect(p.contains(Dates.addDays(p.start, -1)), isFalse);
          expect(p.days, inInclusiveRange(28, 31));
          p = next;
        }
      }
    });

    test('every day maps into the period that contains it', () {
      for (final startDay in [1, 15, 28]) {
        var day = d(2026, 1, 1);
        for (var i = 0; i < 800; i++) {
          final p = BudgetPeriod.of(day, startDay);
          expect(p.contains(day), isTrue, reason: '$day $startDay');
          expect(p.dayNumber(day), inInclusiveRange(1, p.days));
          day = Dates.addDays(day, 1);
        }
      }
    });

    test('times of day and DST days do not matter', () {
      // Europe and the US change clocks on these dates.
      for (final day in [
        DateTime(2026, 3, 29, 23, 59),
        DateTime(2026, 10, 25, 0, 30),
        DateTime(2026, 3, 8, 12),
        DateTime(2026, 11, 1, 1, 30),
      ]) {
        final p = BudgetPeriod.of(day, 1);
        expect(p.start, d(day.year, day.month, 1));
        expect(p.start.hour, 0);
        expect(p.end.hour, 0);
      }
    });

    test('shift moves whole periods', () {
      final p = BudgetPeriod.of(d(2026, 11, 30), 15);
      expect(p.shift(-1).start, d(2026, 10, 15));
      expect(p.shift(-11).start, d(2025, 12, 15));
      expect(p.shift(2).start, d(2027, 1, 15));
      expect(p.shift(0), same(p));
      expect(p.lastPeriods(3).map((x) => x.start), [
        d(2026, 9, 15),
        d(2026, 10, 15),
        d(2026, 11, 15),
      ]);
    });

    test('periods between two periods, across years', () {
      final p = BudgetPeriod.of(d(2026, 11, 30), 15);
      for (final n in [-13, -1, 0, 1, 11, 12, 25]) {
        expect(p.periodsSince(p.shift(-n)), n, reason: '$n');
        expect(p.shift(-p.periodsSince(p.shift(-n))), p.shift(-n));
      }
    });
  });

  group('days in a period', () {
    final p = BudgetPeriod.of(d(2026, 11, 30), 15); // 15 Nov – 14 Dec

    test('day number, days left and days elapsed count today', () {
      expect(p.dayNumber(d(2026, 11, 15)), 1);
      expect(p.dayNumber(d(2026, 11, 30)), 16);
      expect(p.daysElapsed(d(2026, 11, 30)), 16);
      expect(p.daysLeft(d(2026, 11, 30)), 15);
      expect(p.daysLeft(d(2026, 12, 14)), 1);
      expect(p.daysLeft(d(2026, 11, 15)), 30);
      expect(p.daysElapsed(d(2026, 11, 15)), 1);
    });

    test('past and future periods', () {
      expect(p.daysLeft(d(2027, 1, 1)), 0);
      expect(p.daysElapsed(d(2027, 1, 1)), 30);
      expect(p.daysLeft(d(2026, 10, 1)), 30);
      expect(p.daysElapsed(d(2026, 10, 1)), 0);
    });

    test('a DST change inside the period keeps whole days', () {
      final march = BudgetPeriod.of(d(2026, 3, 20), 15); // 15 Mar – 14 Apr
      expect(march.days, 31);
      expect(march.daysLeft(DateTime(2026, 3, 29, 23)), 17);
      expect(march.dayNumber(DateTime(2026, 3, 30, 0, 30)), 16);
    });
  });

  test('the month a period is named after', () {
    expect(BudgetPeriod.of(d(2026, 11, 20), 1).month, d(2026, 11, 1));
    expect(BudgetPeriod.of(d(2026, 11, 20), 15).month, d(2026, 11, 1));
    // 25 Nov – 24 Dec is December's budget.
    expect(BudgetPeriod.of(d(2026, 11, 30), 25).month, d(2026, 12, 1));
    expect(BudgetPeriod.of(d(2026, 12, 30), 25).month, d(2027, 1, 1));
  });
}
