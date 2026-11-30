import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:budget_app/data/models.dart';
import 'package:budget_app/data/money.dart';
import 'package:budget_app/data/period.dart';
import 'package:budget_app/demo.dart';
import 'package:flutter_test/flutter_test.dart';

const _languages = ['en', 'tr', 'de', 'es', 'fr', 'pt', 'id'];

/// Problems the store screenshots would show for demo data generated on
/// [now] in [lang] with [seed]: a current period that is over (or close
/// to) its budget, a thin category mix, more spending than last month,
/// an empty today or chart.
List<String> _problems(DateTime now, String lang, int seed) {
  final demo = buildDemo(now: now, lang: lang, seed: seed);
  final p = demo.profile;
  final known = {
    for (final c in [...kBuiltInCategories, ...demo.categories]) c.id,
  };
  final today = Dates.today(now);
  final period = BudgetPeriod.of(today, p.startDay);
  final totals = totalsFor(demo.entries, period, known: known);
  final status = budgetStatus(
    base: budgetBase(p, totals.income),
    spent: totals.spent,
    daysLeft: period.daysLeft(today),
    scale: unitScale(currencyDigits(p.currency!)),
  );
  final problems = <String>[];

  // Comfortably under budget: the ring well short of full, and the daily
  // allowance well above what everyday spending has cost so far.
  if (status.progress > 0.8 || status.progress < 0.4) {
    problems.add('progress ${status.progress.toStringAsFixed(2)}');
  }
  const fixed = {'home', 'bills', kDemoGymId};
  final everyday = totals.byCategory.entries
      .where((e) => !fixed.contains(e.key))
      .fold(0, (s, e) => s + e.value);
  final perDaySoFar = everyday / period.daysElapsed(today);
  if (status.perDay < perDaySoFar * 1.25) {
    problems.add('allowance ${status.perDay} vs ${perDaySoFar.round()}');
  }
  // A good mix of categories this month.
  if (totals.categories.length < 8) {
    problems.add('${totals.categories.length} categories');
  }
  // Spending less than at this point last month.
  final change = comparePeriods(
    demo.entries,
    period,
    today,
    known: known,
  ).change;
  if (change == null || change > -0.05 || change < -0.3) {
    problems.add('change $change');
  }
  // Something today, and every bar of the chart.
  if (spentOn(demo.entries, today) == 0) problems.add('nothing today');
  final series = spentPerPeriod(demo.entries, period.lastPeriods(6));
  if (series.any((s) => s == 0)) problems.add('empty bar $series');
  // Past months mostly within the budget (one slip is human).
  final over = series.take(5).where((s) => s > p.budget).length;
  if (over > 1) problems.add('$over months over budget');
  return problems;
}

void main() {
  // A week of days, so every weekday alignment of the demo is covered.
  final days = [for (var d = 0; d < 7; d++) DateTime(2026, 11, 30 + d, 14, 30)];

  test('demo data tells a believable "under budget" story', () {
    for (final now in days) {
      for (final lang in _languages) {
        expect(_problems(now, lang, kDemoSeed), isEmpty, reason: '$lang $now');
      }
    }
  });

  test('the demo is shaped like a real month', () {
    final now = DateTime(2026, 11, 30, 14, 30);
    final demo = buildDemo(now: now, lang: 'tr');
    expect(demo.profile.currency, 'TRY');
    expect(demo.profile.startDay, 15);
    expect(demo.profile.hasBudget, isTrue);
    expect(demo.categories, hasLength(2));
    expect(demo.categories.every((c) => c.isCustom), isTrue);
    // Nothing in the future, every entry valid.
    for (final e in demo.entries) {
      expect(e.createdAt.isAfter(now), isFalse, reason: '$e');
      expect(e.amount, greaterThan(0));
    }
    expect(
      demo.entries.map((e) => e.id).toSet(),
      hasLength(demo.entries.length),
    );
    // Six pay periods of salary, rent at the start of each.
    final salaries = demo.entries.where((e) => e.isIncome).toList();
    expect(salaries, hasLength(kDemoPeriods));
    expect(salaries.every((e) => e.day.day == demo.profile.startDay), isTrue);
    // Notes in the language.
    expect(demo.entries.any((e) => e.note == 'Kira'), isTrue);
    // Coffee mostly on weekdays, fun mostly at the weekend.
    int count(String category, bool weekend) => demo.entries
        .where(
          (e) =>
              e.categoryId == category &&
              (e.day.weekday >= DateTime.saturday) == weekend,
        )
        .length;
    expect(count('coffee', false), greaterThan(count('coffee', true)));
    expect(count('fun', true), greaterThan(count('fun', false)));
  });

  test('currencies and price levels per language', () {
    final now = DateTime(2026, 12, 15, 14, 30);
    expect(demoCurrency('tr'), 'TRY');
    expect(demoCurrency('de'), 'EUR');
    expect(demoCurrency('es'), 'EUR');
    expect(demoCurrency('fr'), 'EUR');
    expect(demoCurrency('pt'), 'BRL');
    expect(demoCurrency('id'), 'IDR');
    expect(demoCurrency('en'), 'USD');
    expect(demoCurrency('ja'), 'USD');
    // Mid-month: calendar months.
    expect(buildDemo(now: now, lang: 'en').profile.startDay, 1);
    expect(buildDemo(now: now, lang: 'en').profile.budget, 300000);
    // Rupiah: whole amounts that end like real prices.
    final idr = buildDemo(now: now, lang: 'id');
    expect(idr.profile.budget, 18000000);
    expect(idr.entries.every((e) => e.amount % 500 == 0), isTrue);
  });

  // Finds a seed for which the story test passes:
  //   DEMO_SEED_SEARCH=1 flutter test test/demo_test.dart
  test(
    'search demo seeds',
    skip: Platform.environment['DEMO_SEED_SEARCH'] == null
        ? 'set DEMO_SEED_SEARCH=1'
        : null,
    () {
      for (var seed = 1; seed <= 20000; seed++) {
        if (days.every(
          (now) => _languages.every((l) => _problems(now, l, seed).isEmpty),
        )) {
          // ignore: avoid_print
          print('good seed: $seed');
          return;
        }
      }
      fail('no seed found');
    },
  );
}
