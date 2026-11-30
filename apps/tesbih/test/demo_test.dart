import 'dart:io';
import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tesbih_app/data/counter.dart';
import 'package:tesbih_app/data/days.dart';
import 'package:tesbih_app/data/dhikr.dart';
import 'package:tesbih_app/demo.dart';

const _languages = ['en', 'tr', 'de', 'es', 'fr', 'pt', 'id'];

/// Problems the store screenshots would show for demo data generated on
/// [now] with [seed]: a short streak, a flat or patchy chart, a today ring
/// that is empty or already full, a dull dhikr mix.
List<String> _problems(DateTime now, String lang, int seed) {
  final demo = buildDemo(now: now, lang: lang, seed: seed);
  final days = {for (final d in demo.days) d.key: d};
  final today = Dates.today(now);
  final goal = demo.profile.dailyGoal;
  final problems = <String>[];

  final streak = dayStreak(days, today);
  if (streak != kDemoStreakDays + 1) problems.add('streak $streak');
  if (longestStreak(days) < streak) problems.add('longest');

  // The week: every day with dhikr, most of them on goal, not flat.
  final week = dailySeries(days, from: StatsRange.week.since(today), to: today);
  final past = [for (final d in week.take(6)) d.total];
  if (past.any((t) => t == 0)) problems.add('empty day $past');
  if (past.where((t) => t >= goal).length < 5) problems.add('goal $past');
  if (past.reduce(math.max) < past.reduce(math.min) * 1.4) {
    problems.add('flat week $past');
  }
  // The month: a few days off at most.
  final month = dailySeries(
    days,
    from: StatsRange.month.since(today),
    to: today,
  );
  final empty = month.where((d) => d.total == 0).length;
  if (empty > 4) problems.add('$empty empty days');

  // Today's ring is well on its way, not full.
  final now_ = days[Dates.dayKey(today)]!.total;
  if (now_ < goal * 0.6 || now_ >= goal) problems.add('today $now_');

  // The tesbihat lead the week; a good mix over the month, own dhikr too.
  final top = dhikrTotals(
    days,
    from: StatsRange.week.since(today),
    to: today,
  ).take(3).map((t) => t.id).toSet();
  if (!top.containsAll(kGuidedSteps)) problems.add('top $top');
  final mix = dhikrTotals(
    days,
    from: StatsRange.month.since(today),
    to: today,
  ).map((t) => t.id).toSet();
  if (mix.length < 8) problems.add('mix ${mix.length}');
  if (!mix.contains(kDemoLatifId) || !mix.contains(kDemoHayyId)) {
    problems.add('no custom dhikr');
  }
  return problems;
}

void main() {
  // A week of days, so every weekday alignment of the demo is covered.
  final days = [for (var d = 0; d < 7; d++) DateTime(2026, 11, 30 + d, 14, 30)];

  test('demo data tells a believable "every day" story', () {
    for (final now in days) {
      for (final lang in _languages) {
        expect(_problems(now, lang, kDemoSeed), isEmpty, reason: '$lang $now');
      }
    }
  });

  test('the demo is shaped like real use', () {
    final now = DateTime(2026, 11, 30, 14, 30);
    final demo = buildDemo(now: now, lang: 'tr');
    expect(demo.profile.dailyGoal, kDemoGoal);
    expect(demo.profile.reminderOn, isTrue);
    // Mid-round: 21 of 33 Subhanallah; the guided tesbihat in step 2.
    expect(demo.counter, const CounterState(counts: {kSubhanallah: 21}));
    expect(const Progress(21, 33).position, 21);
    expect(demo.guided, const GuidedState(step: 1, count: 12));
    // Two custom dhikr with Arabic, named in the language.
    expect(demo.custom.map((d) => d.name), ['Yâ Latîf', 'Yâ Hayy, yâ Kayyûm']);
    expect(demo.custom.every((d) => d.isCustom && d.hasArabic), isTrue);
    expect(buildDemo(now: now, lang: 'id').custom.first.name, 'Ya Lathif');
    expect(buildDemo(now: now, lang: 'ja').custom.first.name, 'Ya Latif');
    // Nothing in the future, one document per day, counts in whole
    // tesbihat (99) plus the extras.
    final keys = demo.days.map((d) => d.key).toList();
    expect(keys.toSet(), hasLength(keys.length));
    for (final d in demo.days) {
      expect(d.day.isAfter(Dates.today(now)), isFalse);
      expect(d.total, greaterThan(0));
      expect(d.counts.keys.every(_known(demo.custom).contains), isTrue);
    }
    // Today holds what the counter and the guided tesbihat show.
    final today = demo.days.last;
    expect(today.key, Dates.dayKey(now));
    expect(today.counts[kSubhanallah], greaterThanOrEqualTo(21 + 33));
    expect(today.counts[kAlhamdulillah], greaterThanOrEqualTo(12));
    // Fridays bring salawat.
    for (final d in demo.days) {
      if (d.day.weekday == DateTime.friday && d.key != today.key) {
        expect(d.counts['salawat'], greaterThanOrEqualTo(100), reason: d.key);
      }
    }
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

Set<String> _known(List<Dhikr> custom) => {
  for (final d in kPresets) d.id,
  for (final d in custom) d.id,
};
