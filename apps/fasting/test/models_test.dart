import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:fasting_app/data/models.dart';
import 'package:fasting_app/state/providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sembast/sembast_memory.dart' as sb;

Fast _fast(
  String id,
  DateTime start,
  Duration length, {
  int targetHours = 16,
  String plan = '16:8',
}) => Fast(
  id: id,
  start: start,
  end: start.add(length),
  targetMinutes: targetHours * 60,
  plan: plan,
);

/// A fast of [hours] that ends on [day] at noon.
Fast _endingOn(String id, DateTime day, {int hours = 16, int target = 16}) {
  final end = DateTime(day.year, day.month, day.day, 12);
  return Fast(
    id: id,
    start: end.subtract(Duration(hours: hours)),
    end: end,
    targetMinutes: target * 60,
    plan: '16:8',
  );
}

void main() {
  group('plans', () {
    test('presets, eating windows and custom hours', () {
      expect(kPresetPlans.map((p) => p.id), [
        '13:11',
        '14:10',
        '16:8',
        '18:6',
        '20:4',
        '23:1',
      ]);
      expect(planFor('18:6').eatingWindow, const Duration(hours: 6));
      expect(planFor('23:1').eatingWindow, const Duration(hours: 1));
      expect(planFor('nope').id, kDefaultPlanId);

      final custom = planFor(kCustomPlanId, customHours: 36);
      expect(custom.isCustom, isTrue);
      expect(custom.label, '36h');
      expect(custom.target, const Duration(hours: 36));
      expect(custom.eatingWindow, isNull); // no daily rhythm past 24 h
      expect(planFor(kCustomPlanId, customHours: 2).fastHours, kMinCustomHours);
      expect(
        planFor(kCustomPlanId, customHours: 99).fastHours,
        kMaxCustomHours,
      );
    });

    test('free plans are a remote-config knob with sane defaults', () {
      final defaults = deepMerge(kCoreRemoteDefaults, const {
        'fasting': {'freePlans': kDefaultFreePlans},
      });
      final config = RemoteConfig(defaults);
      expect(config.value<List<Object?>>('fasting.freePlans', const []), [
        '13:11',
        '14:10',
        '16:8',
      ]);
      // The backend can open more plans without an app update.
      final remote = RemoteConfig(
        deepMerge(defaults, {
          'fasting': {
            'freePlans': ['16:8', '18:6'],
          },
        }),
      );
      expect(remote.value<List<Object?>>('fasting.freePlans', const []), [
        '16:8',
        '18:6',
      ]);
    });
  });

  group('fast durations', () {
    test('elapsed, progress, goal and completion', () {
      final start = DateTime(2026, 11, 10, 20);
      final running = Fast(
        id: 'r',
        start: start,
        targetMinutes: 16 * 60,
        plan: '16:8',
      );
      final at = DateTime(2026, 11, 11, 8);
      expect(running.isRunning, isTrue);
      expect(running.elapsed(at), const Duration(hours: 12));
      expect(running.progress(at), 0.75);
      expect(running.reachedGoal(at), isFalse);
      expect(running.completed, isFalse);
      expect(running.targetEnd, DateTime(2026, 11, 11, 12));
      expect(running.halfway, DateTime(2026, 11, 11, 4));
      expect(running.dayKey, isNull);
      // Never negative (e.g. clock moved back).
      expect(
        running.elapsed(start.subtract(const Duration(hours: 1))),
        Duration.zero,
      );

      final done = running.withEnd(DateTime(2026, 11, 11, 12, 30));
      expect(done.completed, isTrue);
      expect(done.elapsed(), const Duration(hours: 16, minutes: 30));
      final short = running.withEnd(DateTime(2026, 11, 11, 11, 59));
      expect(short.completed, isFalse);
    });

    test('a fast crossing midnight counts for the day it ends', () {
      final fast = _fast(
        'a',
        DateTime(2026, 12, 31, 20),
        const Duration(hours: 16),
      );
      expect(fast.end, DateTime(2027, 1, 1, 12));
      expect(fast.dayKey, '20270101');
      expect(fast.toMap()['day'], '20270101');
    });

    test('goals are real hours on the night the clocks change', () {
      // EU spring forward: 2026-03-29 02:00 → 03:00 (US: 2026-03-08).
      for (final day in [DateTime(2026, 3, 29), DateTime(2026, 3, 8)]) {
        final eve = Dates.addDays(day, -1);
        final start = DateTime(eve.year, eve.month, eve.day, 20);
        final fast = Fast(
          id: 'dst',
          start: start,
          targetMinutes: 16 * 60,
          plan: '16:8',
        );
        // Exactly 16 hours of real time, whatever the wall clock says.
        expect(fast.targetEnd.difference(start), const Duration(hours: 16));
        final wallNoon = DateTime(day.year, day.month, day.day, 12);
        final springsForward =
            DateTime(day.year, day.month, day.day, 12).timeZoneOffset !=
            DateTime(eve.year, eve.month, eve.day, 12).timeZoneOffset;
        final ended = fast.withEnd(wallNoon);
        // 20:00 → 12:00 is only 15 real hours when an hour is skipped.
        expect(ended.elapsed(), Duration(hours: springsForward ? 15 : 16));
        expect(ended.completed, !springsForward);
        expect(ended.dayKey, Dates.dayKey(day));
      }
    });

    test('documents survive a JSON round trip (backups)', () {
      final fast = _fast(
        'x',
        DateTime(2026, 5, 1, 19, 45),
        const Duration(hours: 18, minutes: 5),
        targetHours: 18,
        plan: '18:6',
      );
      final json = jsonDecode(jsonEncode(fast.toMap())) as Map<String, Object?>;
      final back = Fast.fromMap('x', json);
      expect(back.start, fast.start);
      expect(back.end, fast.end);
      expect(back.target, const Duration(hours: 18));
      expect(back.plan, '18:6');
      expect(back.completed, isTrue);

      final running = Fast.fromMap('r', {
        'start': fast.start.millisecondsSinceEpoch,
        'targetMinutes': 960,
      });
      expect(running.isRunning, isTrue);
      expect(running.plan, kDefaultPlanId);
    });

    test('profile defaults, round trip and bad values', () {
      const p = FastingProfile();
      expect(p.plan.id, '16:8');
      expect(p.notifyComplete, isTrue);
      expect(p.notifyHalfway, isFalse);
      expect(p.notifyStart, isTrue);
      final custom = p.copyWith(planId: kCustomPlanId, customHours: 30);
      final back = FastingProfile.fromMap(
        'me',
        jsonDecode(jsonEncode(custom.toMap())) as Map<String, Object?>,
      );
      expect(back.plan, planFor(kCustomPlanId, customHours: 30));
      expect(FastingProfile.fromMap('me', {'planId': '99:1'}).planId, '16:8');
      expect(
        FastingProfile.fromMap('me', {'customHours': 500}).customHours,
        48,
      );
    });
  });

  group('streaks and stats', () {
    final today = DateTime(2026, 11, 30);

    test('streak counts back from today or yesterday', () {
      final fasts = [
        for (var back = 1; back <= 4; back++)
          _endingOn('d$back', Dates.addDays(today, -back)),
      ];
      expect(fastingStreak(fasts, today), 4); // today's fast is still to come
      fasts.add(_endingOn('today', today));
      expect(fastingStreak(fasts, today), 5);
      expect(fastingStreak(fasts, Dates.addDays(today, 2)), 0);
    });

    test('incomplete fasts and gaps break the streak; extras do not count', () {
      final fasts = [
        _endingOn('a', Dates.addDays(today, -1)),
        _endingOn('b', Dates.addDays(today, -2), hours: 12), // stopped early
        _endingOn('c', Dates.addDays(today, -3)),
        _endingOn('c2', Dates.addDays(today, -3), hours: 17),
      ];
      expect(fastingStreak(fasts, today), 1);
      // A running fast never counts.
      fasts.add(
        Fast(
          id: 'run',
          start: DateTime(2026, 11, 29, 20),
          targetMinutes: 960,
          plan: '16:8',
        ),
      );
      expect(fastingStreak(fasts, today), 1);
    });

    test('streak walks calendar days across DST weekends', () {
      // Through the EU (Mar 29) and US (Nov 1) clock changes of 2026.
      for (final end in [DateTime(2026, 4, 2), DateTime(2026, 11, 4)]) {
        final fasts = [
          for (var back = 0; back < 10; back++)
            _endingOn('d$back', Dates.addDays(end, -back)),
        ];
        expect(fastingStreak(fasts, end), 10);
      }
    });

    test('stats per range: longest, average, success rate', () {
      final fasts = [
        _endingOn('a', today, hours: 18),
        _endingOn('b', Dates.addDays(today, -1), hours: 12),
        _endingOn('c', Dates.addDays(today, -6), hours: 16),
        _endingOn('old', Dates.addDays(today, -7), hours: 23),
        Fast(
          id: 'run',
          start: DateTime(2026, 11, 30, 20),
          targetMinutes: 960,
          plan: '16:8',
        ),
      ];
      final week = statsFor(fasts, since: StatsRange.week.since(today));
      expect(StatsRange.week.since(today), DateTime(2026, 11, 24));
      expect(week.count, 3);
      expect(week.completed, 2);
      expect(week.longest, const Duration(hours: 18));
      expect(week.average, const Duration(hours: 15, minutes: 20));
      expect(week.successRate, closeTo(2 / 3, 1e-9));

      final all = statsFor(fasts);
      expect(all.count, 4);
      expect(all.longest, const Duration(hours: 23));
      expect(statsFor(const []), FastStats.empty);
      expect(FastStats.empty.successRate, 0);
      expect(StatsRange.all.since(today), isNull);
    });

    test('chart uses the longest fast per day', () {
      final day = DateTime(2026, 11, 20);
      final perDay = longestPerDay([
        _endingOn('a', day, hours: 14),
        _fast('b', DateTime(2026, 11, 20, 13), const Duration(hours: 6)),
        _endingOn('c', Dates.addDays(day, 1), hours: 17),
      ]);
      expect(perDay[Dates.dayKey(day)], const Duration(hours: 14));
      expect(perDay['20261121'], const Duration(hours: 17));
    });
  });

  group('editing rules', () {
    final now = DateTime(2026, 11, 30, 18);

    test('overlap detection (running fasts last until now)', () {
      final a = _fast(
        'a',
        DateTime(2026, 11, 28, 20),
        const Duration(hours: 16),
      );
      final running = Fast(
        id: 'run',
        start: DateTime(2026, 11, 30, 10),
        targetMinutes: 960,
        plan: '16:8',
      );
      final all = [a, running];
      // Back to back is fine.
      expect(
        overlapsOther(_fast('b', a.end!, const Duration(hours: 4)), all, now),
        isFalse,
      );
      expect(
        overlapsOther(
          _fast('c', DateTime(2026, 11, 29, 11), const Duration(hours: 4)),
          all,
          now,
        ),
        isTrue,
      );
      // Moving the running fast's start into the previous fast.
      expect(
        overlapsOther(
          running.copyWith(start: DateTime(2026, 11, 29, 9)),
          all,
          now,
        ),
        isTrue,
      );
      // A fast never overlaps itself.
      expect(overlapsOther(a, all, now), isFalse);
    });

    test('next fast starts when the eating window closes', () {
      final last = _fast(
        'a',
        DateTime(2026, 11, 29, 20),
        const Duration(hours: 16),
      );
      expect(nextFastStart(last, planFor('16:8')), DateTime(2026, 11, 30, 20));
      expect(nextFastStart(last, planFor('20:4')), DateTime(2026, 11, 30, 16));
      expect(nextFastStart(null, planFor('16:8')), isNull);
      expect(
        nextFastStart(last, planFor(kCustomPlanId, customHours: 36)),
        isNull,
      );
    });

    test('stages and clock formatting', () {
      expect(FastingStage.at(Duration.zero), FastingStage.digesting);
      expect(
        FastingStage.at(const Duration(hours: 3, minutes: 59)),
        FastingStage.digesting,
      );
      expect(FastingStage.at(const Duration(hours: 4)), FastingStage.settling);
      expect(FastingStage.at(const Duration(hours: 13)), FastingStage.fasting);
      expect(FastingStage.at(const Duration(hours: 16)), FastingStage.deep);
      expect(FastingStage.at(const Duration(hours: 30)), FastingStage.extended);
      expect(
        formatClock(const Duration(hours: 13, minutes: 5, seconds: 9)),
        '13:05:09',
      );
      expect(formatClock(const Duration(hours: 37)), '37:00:00');
      expect(formatClock(const Duration(seconds: -5)), '00:00:00');
    });
  });

  test('repository: start, end, edit and delete', () async {
    final db = await sb.newDatabaseFactoryMemory().openDatabase('f.db');
    final repo = FastingRepository(LocalDb(db));
    final fast = await repo.start(
      planFor('18:6'),
      at: DateTime(2026, 11, 29, 19),
    );
    expect(fast.target, const Duration(hours: 18));
    expect(fast.plan, '18:6');
    var all = await repo.fasts.getAll();
    expect(all.single.isRunning, isTrue);

    final ended = await repo.end(fast, at: DateTime(2026, 11, 30, 13, 30));
    expect(ended.completed, isTrue);
    final raw = await repo.fasts.store.record(fast.id).get(db);
    expect(raw!['day'], '20261130');

    await repo.save(ended.copyWith(start: DateTime(2026, 11, 29, 21)));
    all = await repo.fasts.getAll();
    expect(all.single.elapsed(), const Duration(hours: 16, minutes: 30));
    expect(all.single.completed, isFalse);

    await repo.remove(fast.id);
    expect(await repo.fasts.getAll(), isEmpty);
    await db.close();
  });
}
