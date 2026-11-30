import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mood_app/data/models.dart';
import 'package:mood_app/demo.dart';

/// Activities the demo data treats as lifting / lowering the mood.
const _lifting = {
  'sleep',
  'exercise',
  'nature',
  'friends',
  'family',
  'love',
  'reading',
  'rest',
  'food',
  'music',
  'creative',
  'yoga',
};
const _lowering = {'work', 'unwell'};

/// Problems the store screenshots would show for demo data generated on
/// [now] with [seed]: an activity in the wrong list, or a dull month.
List<String> _problems(DateTime now, int seed) {
  final all = buildDemoEntries(
    now: now,
    lang: 'tr',
    yogaId: 'yoga',
    seed: seed,
  );
  final today = Dates.today(now);
  final month = entriesSince(all, InsightRange.month.since(today));
  final impacts = {for (final i in tagImpacts(month)) i.tagId: i};
  final problems = <String>[];
  for (final tag in _lifting) {
    final i = impacts[tag];
    if (i != null && i.delta < 0.05) problems.add('$tag ${i.delta}');
  }
  for (final tag in _lowering) {
    final i = impacts[tag];
    if (i != null && i.delta > -0.15) problems.add('$tag ${i.delta}');
  }
  final avg = month.fold<int>(0, (s, e) => s + e.mood) / month.length;
  if (avg < 3.5) problems.add('average $avg');
  return problems;
}

void main() {
  // A week of days, so every weekday alignment of the demo is covered.
  final days = [for (var d = 0; d < 7; d++) DateTime(2026, 11, 30 + d, 14, 30)];

  test('demo data tells a believable "what lifts your mood" story', () {
    for (final now in days) {
      expect(_problems(now, kDemoSeed), isEmpty, reason: '$now');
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
