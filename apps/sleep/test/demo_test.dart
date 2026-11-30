import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_app/data/models.dart';
import 'package:sleep_app/demo.dart';
import 'package:sleep_app/ui/insights_page.dart' show kImpactDays;

/// Tags the demo data treats as making nights worse / better.
const _worse = {'caffeine', 'screen', 'alcohol', 'stress', 'noise'};
const _better = {'exercise'};

double _score(TagImpact i) =>
    (i.qualityDelta ?? 0) + i.durationDelta.inMinutes / 120;

/// Problems the store screenshots would show for demo data generated on
/// [now] with [seed]: a tag on the wrong side of "what affects your sleep",
/// or a week that looks implausible.
List<String> _problems(DateTime now, int seed) {
  final all = buildDemoNights(now: now, lang: 'tr', seed: seed);
  final today = Dates.today(now);
  final problems = <String>[];
  final impacts = {
    for (final i in tagImpacts(
      nightsSince(all, Dates.addDays(today, -(kImpactDays - 1))),
    ))
      i.tagId: i,
  };
  // The headline tags must be there and point the right way.
  for (final tag in ['caffeine', 'screen', 'exercise']) {
    if (!impacts.containsKey(tag)) problems.add('$tag missing');
  }
  for (final tag in _worse) {
    final i = impacts[tag];
    if (i == null) continue;
    if ((i.qualityDelta ?? 0) > -0.3 || _score(i) > -0.3) {
      problems.add('$tag $i');
    }
  }
  for (final tag in ['caffeine', 'screen']) {
    final i = impacts[tag];
    if (i != null && i.durationDelta > const Duration(minutes: -10)) {
      problems.add('$tag duration $i');
    }
  }
  for (final tag in _better) {
    final i = impacts[tag];
    if (i == null) continue;
    if ((i.qualityDelta ?? 0) < 0.3 || i.durationDelta.isNegative) {
      problems.add('$tag $i');
    }
  }

  // This week: believable, some nights on goal, some not.
  final days = groupByDay(all);
  final week = statsFor(
    days,
    from: Dates.addDays(today, -6),
    to: today,
    goalMinutes: kDefaultGoalMinutes,
  );
  final avg = week.average!.inMinutes / 60;
  if (avg < 7.1 || avg > 8.1) problems.add('week average $avg');
  if (week.goalMet < 2 || week.goalMet > 5) {
    problems.add('goal met ${week.goalMet}');
  }
  if ((week.quality ?? 0) < 3.3) problems.add('week quality ${week.quality}');
  if ((week.spread ?? 999) > 50) problems.add('spread ${week.spread}');
  if (loggedStreak(days.keys, today) < 21) problems.add('streak');
  return problems;
}

void main() {
  // A week of days, so every weekday alignment of the demo is covered.
  final days = [for (var d = 0; d < 7; d++) DateTime(2026, 11, 30 + d, 14, 30)];

  test('demo data tells a believable "what affects your sleep" story', () {
    for (final now in days) {
      expect(_problems(now, kDemoSeed), isEmpty, reason: '$now');
    }
  });

  test('ten weeks of nights, last night logged, nothing in the future', () {
    final now = DateTime(2026, 11, 30, 14, 30);
    final nights = buildDemoNights(now: now, lang: 'en');
    expect(nights.length, inInclusiveRange(62, 70));
    expect(nights.every((n) => !n.isOpen && !n.wake!.isAfter(now)), isTrue);
    expect(nights.where((n) => n.dayKey == '20261130'), hasLength(1));
    expect(nights.where((n) => n.hasNote), isNotEmpty);
    // Before the usual wake-up, last night isn't there yet.
    final early = buildDemoNights(now: DateTime(2026, 11, 30, 6), lang: 'en');
    expect(early.where((n) => n.dayKey == '20261130'), isEmpty);
    expect(
      early.every((n) => !n.wake!.isAfter(DateTime(2026, 11, 30, 6))),
      isTrue,
    );
    // Nights never overlap.
    final sorted = [...nights]..sort((a, b) => a.bedtime.compareTo(b.bedtime));
    for (var i = 1; i < sorted.length; i++) {
      expect(sorted[i].bedtime.isBefore(sorted[i - 1].wake!), isFalse);
    }
  });

  // Finds a seed for which the test above passes:
  //   DEMO_SEED_SEARCH=1 flutter test test/demo_test.dart
  test(
    'search demo seeds',
    skip: Platform.environment['DEMO_SEED_SEARCH'] == null
        ? 'set DEMO_SEED_SEARCH=1'
        : null,
    () {
      for (var seed = 1; seed <= 20000; seed++) {
        if (days.every((now) => _problems(now, seed).isEmpty)) {
          // ignore: avoid_print
          print('good seed: $seed');
          return;
        }
      }
      fail('no seed found');
    },
  );
}
