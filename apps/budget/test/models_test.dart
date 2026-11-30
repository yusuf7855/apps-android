import 'package:budget_app/data/models.dart';
import 'package:budget_app/data/money.dart';
import 'package:budget_app/data/period.dart';
import 'package:flutter_test/flutter_test.dart';

DateTime d(int y, int m, int day) => DateTime(y, m, day);

var _n = 0;

Entry spend(
  DateTime day,
  int amount, {
  String category = 'food',
  String note = '',
}) => Entry(
  id: 'e${_n++}',
  amount: amount,
  day: day,
  createdAt: day.add(Duration(hours: 9, minutes: _n % 60)),
  categoryId: category,
  note: note,
);

Entry earn(DateTime day, int amount) => Entry(
  id: 'i${_n++}',
  amount: amount,
  day: day,
  createdAt: day.add(const Duration(hours: 9)),
  kind: EntryKind.income,
  categoryId: 'food', // ignored for income
);

final known = {for (final c in kBuiltInCategories) c.id};

void main() {
  group('Entry', () {
    test('round-trips through its map', () {
      final e = Entry(
        id: 'x',
        amount: 4550,
        day: DateTime(2026, 11, 30, 18, 5),
        createdAt: DateTime(2026, 11, 30, 18, 5, 7),
        categoryId: 'coffee',
        note: '  Flat white  ',
      );
      expect(e.day, d(2026, 11, 30));
      expect(e.note, 'Flat white');
      final map = e.toMap();
      expect(map['amount'], 4550);
      expect(map['day'], '20261130');
      expect(map['kind'], 'expense');
      expect(Entry.fromMap('x', map), e);
    });

    test('income has no category; amounts are never negative', () {
      final i = earn(d(2026, 11, 15), 500000);
      expect(i.categoryId, isNull);
      expect(i.isIncome, isTrue);
      expect(Entry.fromMap(i.id, i.toMap()), i);
      expect(spend(d(2026, 1, 1), -5).amount, 0);
    });

    test('tolerates old or broken documents', () {
      final e = Entry.fromMap('y', {
        'amount': 12.0,
        'at': DateTime(2026, 5, 2, 10).millisecondsSinceEpoch,
      });
      expect(e.amount, 12);
      expect(e.day, d(2026, 5, 2));
      expect(e.categoryId, kOtherCategoryId);
      expect(e.kind, EntryKind.expense);
      final long = Entry.fromMap('z', {'amount': 1, 'note': 'x' * 500});
      expect(long.note.length, kMaxNoteLength);
    });

    test('sorting: newest day first, latest logged first', () {
      final a = spend(d(2026, 11, 29), 1);
      final b = Entry(
        id: 'b',
        amount: 1,
        day: d(2026, 11, 30),
        createdAt: DateTime(2026, 11, 30, 8),
      );
      final c = Entry(
        id: 'c',
        amount: 1,
        day: d(2026, 11, 30),
        createdAt: DateTime(2026, 11, 30, 20),
      );
      // Logged on the 30th for the 28th: still sorts by its day.
      final late = Entry(
        id: 'late',
        amount: 1,
        day: d(2026, 11, 28),
        createdAt: DateTime(2026, 11, 30, 21),
      );
      expect(([a, b, c, late]..sort(compareEntries)).map((e) => e.id), [
        'c',
        'b',
        a.id,
        'late',
      ]);
    });
  });

  group('categories', () {
    test('built-ins are unique and include Other', () {
      expect(known, hasLength(kBuiltInCategories.length));
      expect(known, contains(kOtherCategoryId));
      expect(kBuiltInCategories.length, 10);
      expect(kBuiltInCategories.any((c) => c.isCustom), isFalse);
    });

    test('deleted categories count as Other', () {
      expect(resolveCategory('coffee', known), 'coffee');
      expect(resolveCategory('c-gone', known), kOtherCategoryId);
      expect(resolveCategory(null, known), kOtherCategoryId);
    });

    test('custom categories round-trip', () {
      final c = Category(
        id: '${kCustomCategoryPrefix}1',
        emoji: '🐶',
        color: 0xFFF59E0B,
        name: 'Pets',
        createdAt: DateTime(2026, 1, 2),
      );
      expect(c.isCustom, isTrue);
      expect(Category.fromMap(c.id, c.toMap()), c);
      expect(
        Category.fromMap('c-2', {'name': 'y' * 99}).name!.length,
        kMaxCategoryNameLength,
      );
    });

    test('three custom categories free, unlimited with premium', () {
      expect(kDefaultFreeCustomCategories, 3);
      for (var count = 0; count < 3; count++) {
        expect(
          canAddCustomCategory(customCount: count, free: 3, premium: false),
          isTrue,
        );
      }
      expect(
        canAddCustomCategory(customCount: 3, free: 3, premium: false),
        isFalse,
      );
      expect(
        canAddCustomCategory(customCount: 3, free: 3, premium: true),
        isTrue,
      );
      expect(
        canAddCustomCategory(customCount: 40, free: 3, premium: true),
        isTrue,
      );
      // Remote config can open or close the free tier.
      expect(
        canAddCustomCategory(customCount: 0, free: 0, premium: false),
        isFalse,
      );
    });
  });

  group('profile', () {
    test('defaults and round trip', () {
      const p = BudgetProfile();
      expect(p.currency, isNull);
      expect(p.hasBudget, isFalse);
      expect(p.startDay, 1);
      expect(p.reminderOn, isFalse);
      expect(p.reminderMinutes, 21 * 60);
      final full = p.copyWith(
        currency: () => 'TRY',
        budget: 7000000,
        startDay: 15,
        incomeBased: true,
        reminderOn: true,
        reminderMinutes: 20 * 60 + 30,
        limits: {'coffee': 300000},
      );
      expect(BudgetProfile.fromMap('me', full.toMap()), full);
      expect(full.copyWith(currency: () => null).currency, isNull);
    });

    test('clamps what it reads', () {
      final p = BudgetProfile.fromMap('me', {
        'startDay': 31,
        'budget': -5,
        'reminderMinutes': 99999,
        'limits': {'coffee': 0, 'fun': 2500, 'bad': 'x'},
      });
      expect(p.startDay, kMaxStartDay);
      expect(p.budget, 0);
      expect(p.reminderMinutes, 24 * 60 - 1);
      expect(p.limits, {'fun': 2500});
    });

    test('limits: set, change, remove', () {
      var p = const BudgetProfile();
      p = p.withLimit('coffee', 9000);
      expect(p.limits, {'coffee': 9000});
      p = p.withLimit('fun', 20000).withLimit('coffee', 8000);
      expect(p.limits, {'coffee': 8000, 'fun': 20000});
      p = p.withLimit('coffee', 0).withLimit('fun', null);
      expect(p.limits, isEmpty);
    });

    test('switching currency relabels the budget and limits', () {
      final p = const BudgetProfile(budget: 300000, limits: {'coffee': 9550});
      final idr = rescaleProfile(p, (a) => rescaleMinor(a, 2, 0));
      expect(idr.budget, 3000);
      expect(idr.limits, {'coffee': 96});
    });
  });

  group('totals', () {
    final period = BudgetPeriod.of(d(2026, 11, 30), 15); // 15 Nov – 14 Dec
    final entries = [
      earn(d(2026, 11, 15), 850000),
      spend(d(2026, 11, 15), 320000, category: 'home'),
      spend(d(2026, 11, 20), 4500, category: 'coffee'),
      spend(d(2026, 11, 30), 5500, category: 'coffee'),
      spend(d(2026, 11, 30), 12000, category: 'c-deleted'),
      // Outside: the day before and the day after the period.
      spend(d(2026, 11, 14), 99999),
      spend(d(2026, 12, 15), 99999),
    ];

    test('sum expenses by category; income apart', () {
      final t = totalsFor(entries, period, known: known);
      expect(t.spent, 320000 + 4500 + 5500 + 12000);
      expect(t.income, 850000);
      expect(t.expenses, 4);
      expect(t.byCategory, {
        'home': 320000,
        'coffee': 10000,
        kOtherCategoryId: 12000,
      });
      expect(t.categories.map((c) => c.categoryId), [
        'home',
        kOtherCategoryId,
        'coffee',
      ]);
      expect(t.biggest, const CategoryTotal('home', 320000));
    });

    test('up to a day', () {
      final t = totalsFor(
        entries,
        period,
        known: known,
        until: d(2026, 11, 20),
      );
      expect(t.spent, 324500);
    });

    test('an empty period', () {
      final t = totalsFor(const [], period, known: known);
      expect(t.spent, 0);
      expect(t.categories, isEmpty);
      expect(t.biggest, isNull);
    });

    test('per period, for the chart', () {
      final periods = period.lastPeriods(3);
      expect(spentPerPeriod(entries, periods), [0, 99999, 342000]);
      expect(spentPerPeriod(entries, const []), isEmpty);
    });

    test('spent on a day and over a few days', () {
      expect(spentOn(entries, d(2026, 11, 30)), 17500);
      expect(spentOn(entries, d(2026, 11, 29)), 0);
      // Both ends included (the home screen's "this week").
      expect(spentBetween(entries, d(2026, 11, 20), d(2026, 11, 30)), 22000);
      expect(spentBetween(entries, d(2026, 11, 21), d(2026, 11, 29)), 0);
    });

    test('average per day so far, all days once over', () {
      expect(averagePerDay(32000, period, d(2026, 11, 30)), 2000); // 16 days
      expect(averagePerDay(30000, period, d(2027, 1, 1)), 1000); // 30 days
      expect(averagePerDay(0, period, d(2026, 11, 30)), 0);
    });

    test('grouped by day, newest first', () {
      final days = groupByDay(entries.where((e) => period.contains(e.day)));
      expect(days.map((x) => x.key), ['20261130', '20261120', '20261115']);
      expect(days.first.spent, 17500);
      expect(days.first.income, 0);
      expect(days.last.income, 850000);
      expect(days.last.spent, 320000);
      expect(groupByDay(const []), isEmpty);
    });
  });

  group('budget status', () {
    test('what is left per day', () {
      final s = budgetStatus(
        base: 300000,
        spent: 120000,
        daysLeft: 15,
        scale: 100,
      );
      expect(s.hasBudget, isTrue);
      expect(s.remaining, 180000);
      expect(s.perDay, 12000);
      expect(s.over, isFalse);
      expect(s.progress, closeTo(0.4, 1e-9));
    });

    test('rounds the allowance down to whole units', () {
      final s = budgetStatus(base: 100000, spent: 0, daysLeft: 3, scale: 100);
      expect(s.perDay, 33300); // 333.33 → 333
      // Less than one unit a day: exact cents, never more than is left.
      final tiny = budgetStatus(base: 200, spent: 0, daysLeft: 3, scale: 100);
      expect(tiny.perDay, 66);
      // Rupiah: whole units already.
      final idr = budgetStatus(base: 1000000, spent: 1, daysLeft: 7, scale: 1);
      expect(idr.perDay, 142857);
    });

    test('over budget', () {
      final s = budgetStatus(base: 1000, spent: 1500, daysLeft: 4, scale: 100);
      expect(s.over, isTrue);
      expect(s.remaining, -500);
      expect(s.perDay, 0);
      expect(s.progress, 1.5);
      // Exactly on budget is not over, but nothing is left.
      final exact = budgetStatus(
        base: 1000,
        spent: 1000,
        daysLeft: 4,
        scale: 100,
      );
      expect(exact.over, isFalse);
      expect(exact.perDay, 0);
    });

    test('without a budget', () {
      final s = budgetStatus(base: 0, spent: 5000, daysLeft: 4, scale: 100);
      expect(s.hasBudget, isFalse);
      expect(s.over, isFalse);
      expect(s.perDay, 0);
      expect(s.progress, 0);
    });

    test('counting down from income', () {
      const p = BudgetProfile(budget: 200000, incomeBased: true);
      expect(budgetBase(p, 350000), 350000);
      // No income logged yet: the budget.
      expect(budgetBase(p, 0), 200000);
      expect(budgetBase(p.copyWith(incomeBased: false), 350000), 200000);
    });
  });

  group('comparison with the previous period', () {
    final today = d(2026, 11, 30); // day 16 of 15 Nov – 14 Dec
    final period = BudgetPeriod.of(today, 15);
    final entries = [
      // Last period: 10 000 in its first 16 days, 50 000 after.
      spend(d(2026, 10, 15), 6000),
      spend(d(2026, 10, 30), 4000),
      spend(d(2026, 10, 31), 50000),
      // This one so far.
      spend(d(2026, 11, 16), 8800),
    ];

    test('the running period: the same days of the last one', () {
      final c = comparePeriods(entries, period, today, known: known);
      expect(c.sameDays, isTrue);
      expect(c.current, 8800);
      expect(c.previous, 10000);
      expect(c.change, closeTo(-0.12, 1e-9));
    });

    test('a past period: whole periods', () {
      final c = comparePeriods(
        [...entries, spend(d(2026, 9, 20), 30000)],
        period.previous,
        today,
        known: known,
      );
      expect(c.sameDays, isFalse);
      expect(c.current, 60000);
      expect(c.previous, 30000);
      expect(c.change, 1.0);
    });

    test('nothing to compare with', () {
      final c = comparePeriods(
        [spend(d(2026, 11, 16), 100)],
        period,
        today,
        known: known,
      );
      expect(c.change, isNull);
    });

    test('a shorter previous period is compared whole', () {
      // Day 31 of 28 Mar – 27 Apr against all of 28 Feb – 27 Mar (28 days).
      final p = BudgetPeriod.of(d(2026, 4, 27), 28);
      expect(p.dayNumber(d(2026, 4, 27)), 31);
      final c = comparePeriods(
        [spend(d(2026, 3, 27), 700), spend(d(2026, 4, 1), 500)],
        p,
        d(2026, 4, 27),
        known: known,
      );
      expect(c.previous, 700);
    });
  });
}
