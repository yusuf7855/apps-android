import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focus_app/data/models.dart';
import 'package:focus_app/demo.dart';
import 'package:focus_app/ui/stats_page.dart' show kBestHoursDays;

/// Problems the store screenshots would show for demo data generated on
/// [now] with [seed]: a goal that is rarely met, no clear favourite label,
/// best hours that aren't the morning, an implausible week.
List<String> _problems(DateTime now, int seed) {
  final demo = buildDemo(now: now, lang: 'en', seed: seed);
  final today = Dates.today(now);
  final days = groupByDay(demo.sessions);
  final problems = <String>[];

  // Goal reached most days, and an unbroken streak running into today.
  var met = 0;
  for (var back = 1; back <= 28; back++) {
    if (days[Dates.dayKey(Dates.addDays(today, -back))]?.metGoal(4) ?? false) {
      met++;
    }
  }
  if (met < 22) problems.add('goal met on $met of 28 days');
  final streak = goalStreak(days, today, kDefaultDailyGoal);
  if (streak < 14 || streak > 24) problems.add('streak $streak');

  // A clear favourite label, this week and this month.
  final known = {
    for (final l in kBuiltInLabels) l.id,
    kDemoThesisId,
    kDemoSideId,
  };
  for (final span in [7, 30]) {
    final totals = labelTotals(
      sessionsSince(demo.sessions, Dates.addDays(today, -(span - 1))),
      known: known,
    );
    if (totals.length < 4) problems.add('$span days: ${totals.length} labels');
    if (totals.first.labelId != 'code') {
      problems.add('$span days: top ${totals.first}');
    } else if (totals.first.focused.inMinutes <
        totals[1].focused.inMinutes * 1.3) {
      problems.add('$span days: ${totals.first} vs ${totals[1]}');
    }
  }

  // Mornings are the best hours.
  final best = bestHours(
    hourTotals(
      sessionsSince(
        demo.sessions,
        Dates.addDays(today, -(kBestHoursDays - 1)),
      ),
    ),
  );
  if (best == null || best < 8 || best > 9) problems.add('best hours $best');

  // A believable week.
  final week = statsFor(
    days,
    from: Dates.addDays(today, -6),
    to: today,
    goal: kDefaultDailyGoal,
  );
  final hours = week.dailyAverage.inMinutes / 60;
  if (hours < 1.6 || hours > 2.8) problems.add('week average $hours h');
  if (week.goalMet < 6) problems.add('week goal ${week.goalMet}');
  return problems;
}

void main() {
  // A week of days, so every weekday alignment of the demo is covered.
  final days = [for (var d = 0; d < 7; d++) DateTime(2026, 11, 30 + d, 14, 30)];

  test('demo data tells a believable story on any weekday', () {
    for (final now in days) {
      expect(_problems(now, kDemoSeed), isEmpty, reason: '$now');
    }
  });

  test('eight weeks, today in progress, a session running now', () {
    final now = DateTime(2026, 11, 30, 14, 30);
    final demo = buildDemo(now: now, lang: 'en');
    final days = groupByDay(demo.sessions);
    expect(days.length, inInclusiveRange(48, kDemoDays + 1));
    // Nothing in the future and nothing overlapping.
    expect(demo.sessions.every((s) => !s.end.isAfter(now)), isTrue);
    final sorted = [...demo.sessions]
      ..sort((a, b) => a.start.compareTo(b.start));
    for (var i = 1; i < sorted.length; i++) {
      expect(
        sorted[i].start.isBefore(sorted[i - 1].end),
        isFalse,
        reason: '${sorted[i - 1]} / ${sorted[i]}',
      );
    }
    // Two done today, the third running with 14:42 to go.
    expect(days['20261130']!.completed, 2);
    final timer = demo.timer;
    expect(timer.isRunning, isTrue);
    expect(timer.remaining(now), kDemoRemaining);
    expect(timer.cycleOn(now), 2);
    expect(timer.labelId, kDemoThesisId);
    expect(timer.startedAt!.isAfter(sorted.last.end), isTrue);
    // Some variety: custom labels, sessions stopped early, added by hand.
    expect(demo.sessions.any((s) => s.labelId == kDemoSideId), isTrue);
    expect(demo.sessions.any((s) => !s.completed), isTrue);
    expect(demo.sessions.any((s) => s.manual), isTrue);
    expect(demo.sessions.any((s) => s.labelId == null), isTrue);
    expect(demo.labels.map((l) => l.id), [kDemoThesisId, kDemoSideId]);
  });

  test('custom label names in every app language', () {
    final now = DateTime(2026, 11, 30, 14, 30);
    final names = {
      for (final lang in ['en', 'tr', 'de', 'es', 'fr', 'pt', 'id'])
        lang: buildDemo(now: now, lang: lang).labels.map((l) => l.name),
    };
    expect(names['en'], ['Thesis', 'Side project']);
    expect(names['tr'], ['Tez', 'Yan proje']);
    expect(names.values.map((n) => n.first).toSet(), hasLength(7));
    expect(buildDemo(now: now, lang: 'ja').labels.first.name, 'Thesis');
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
