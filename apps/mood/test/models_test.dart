import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mood_app/data/models.dart';
import 'package:mood_app/state/providers.dart';
import 'package:sembast/sembast_memory.dart' as sb;

var _n = 0;

MoodEntry _entry(
  DateTime at,
  int mood, {
  List<String> tags = const [],
  String note = '',
}) => MoodEntry(id: 'e${_n++}', at: at, mood: mood, tags: tags, note: note);

/// One check-in at noon on [day].
MoodEntry _on(DateTime day, [int mood = 3, List<String> tags = const []]) =>
    _entry(DateTime(day.year, day.month, day.day, 12), mood, tags: tags);

void main() {
  group('mood scale and entries', () {
    test('levels, clamping and rounding of day averages', () {
      expect(Mood.values.map((m) => m.value), [1, 2, 3, 4, 5]);
      expect(Mood.of(0), Mood.awful);
      expect(Mood.of(9), Mood.great);
      expect(Mood.nearest(3.5), Mood.good); // halves round up
      expect(Mood.nearest(3.49), Mood.okay);
      expect(Mood.nearest(1.2), Mood.awful);
      expect(_entry(DateTime(2026, 11, 30), 7).mood, 5);
      expect(_entry(DateTime(2026, 11, 30), -1).mood, 1);
    });

    test('documents survive a JSON round trip (backups)', () {
      final e = _entry(
        DateTime(2026, 11, 30, 21, 15),
        4,
        tags: ['sleep', 'c-yoga'],
        note: 'Long walk 🌿',
      );
      final json = jsonDecode(jsonEncode(e.toMap())) as Map<String, Object?>;
      expect(json['day'], '20261130');
      final back = MoodEntry.fromMap(e.id, json);
      expect(back, e);
      expect(back.hasNote, isTrue);

      // Corrupt or foreign data never crashes the journal.
      final odd = MoodEntry.fromMap('x', {
        'at': 0,
        'mood': 42,
        'tags': ['ok', 3, null],
        'note': 'a' * (kMaxNoteLength + 50),
      });
      expect(odd.mood, 5);
      expect(odd.tags, ['ok']);
      expect(odd.note.length, kMaxNoteLength);
      expect(MoodEntry.fromMap('y', const {}).mood, 3);
    });

    test('tags and profile round trip; defaults', () {
      final tag = MoodTag(
        id: '${kCustomTagPrefix}1',
        emoji: '🧘',
        name: 'Yoga',
        createdAt: DateTime(2026, 11, 1),
      );
      expect(tag.isCustom, isTrue);
      expect(kBuiltInTags.every((t) => !t.isCustom), isTrue);
      expect(kBuiltInTags.map((t) => t.id).toSet().length, kBuiltInTags.length);
      final back = MoodTag.fromMap(
        tag.id,
        jsonDecode(jsonEncode(tag.toMap())) as Map<String, Object?>,
      );
      expect(back, tag);
      expect(back.createdAt, tag.createdAt);

      const p = MoodProfile();
      expect(p.reminderOn, isTrue);
      expect(p.reminderMinutes, 20 * 60);
      final custom = p.copyWith(
        reminderOn: false,
        reminderMinutes: 7 * 60 + 30,
        hiddenTags: ['work'],
      );
      final restored = MoodProfile.fromMap(
        'me',
        jsonDecode(jsonEncode(custom.toMap())) as Map<String, Object?>,
      );
      expect(restored.reminderOn, isFalse);
      expect(restored.reminderMinutes, 450);
      expect(restored.hiddenTags, ['work']);
      expect(
        MoodProfile.fromMap('me', {'reminderMinutes': 99999}).reminderMinutes,
        24 * 60 - 1,
      );
    });
  });

  group('days and averages', () {
    test('the day average is the mean of its check-ins', () {
      final day = DateTime(2026, 11, 30);
      final days = groupByDay([
        _entry(DateTime(2026, 11, 30, 8), 5),
        _entry(DateTime(2026, 11, 30, 13), 2),
        _entry(DateTime(2026, 11, 30, 22), 4),
        _on(DateTime(2026, 11, 29), 1),
      ]);
      final d = days[Dates.dayKey(day)]!;
      expect(d.entries.length, 3);
      expect(d.average, closeTo(11 / 3, 1e-9));
      expect(d.mood, Mood.good);
      // Oldest first within the day.
      expect(d.entries.first.at.hour, 8);
      expect(days['20261129']!.mood, Mood.awful);
    });

    test('check-ins on both sides of midnight are different days', () {
      final late = _entry(DateTime(2026, 12, 31, 23, 59), 5);
      final early = _entry(DateTime(2027, 1, 1, 0, 1), 1);
      final days = groupByDay([late, early]);
      expect(days.keys.toSet(), {'20261231', '20270101'});
      expect(days['20261231']!.average, 5);
      expect(days['20270101']!.average, 1);
      expect(
        entriesSince([late, early], DateTime(2027, 1, 1)).single.id,
        early.id,
      );
      expect(entriesSince([late, early], null).length, 2);
    });
  });

  group('streaks', () {
    final today = DateTime(2026, 11, 30);

    test('counts back from today, or from yesterday until today', () {
      final entries = [
        for (var back = 1; back <= 4; back++) _on(Dates.addDays(today, -back)),
      ];
      expect(checkInStreak(entries, today), 4);
      entries.add(_on(today));
      expect(checkInStreak(entries, today), 5);
      // Several check-ins on one day still count once.
      entries.add(_entry(DateTime(2026, 11, 30, 21), 4));
      expect(checkInStreak(entries, today), 5);
      expect(checkInStreak(entries, Dates.addDays(today, 2)), 0);
    });

    test('a missed day breaks it; the longest run is remembered', () {
      final entries = [
        _on(today),
        _on(Dates.addDays(today, -1)),
        // gap on the 28th
        for (var back = 3; back <= 9; back++) _on(Dates.addDays(today, -back)),
      ];
      expect(checkInStreak(entries, today), 2);
      expect(longestStreak(entries), 7);
      expect(longestStreak(const []), 0);
      expect(longestStreak([_on(today)]), 1);
    });

    test('late-night and early-morning check-ins keep the chain', () {
      final entries = [
        _entry(DateTime(2026, 11, 28, 23, 55), 3),
        _entry(DateTime(2026, 11, 29, 0, 5), 3), // 10 minutes later, new day
        _entry(DateTime(2026, 11, 30, 23, 59), 3),
      ];
      expect(checkInStreak(entries, today), 3);
      expect(longestStreak(entries), 3);
    });

    test('streaks walk calendar days across DST and year boundaries', () {
      // EU (Mar 29) and US (Mar 8, Nov 1) clock changes of 2026, New Year.
      for (final end in [
        DateTime(2026, 4, 2),
        DateTime(2026, 3, 12),
        DateTime(2026, 11, 4),
        DateTime(2027, 1, 3),
      ]) {
        final entries = [
          for (var back = 0; back < 10; back++)
            // 00:30 is the hour most likely to slip a day with Duration math.
            _entry(Dates.addDays(end, -back).copyWith(minute: 30), 4),
        ];
        expect(checkInStreak(entries, end), 10, reason: '$end');
        expect(longestStreak(entries), 10, reason: '$end');
      }
    });

    test('milestones only on the first check-in of the day', () {
      expect(milestoneReached(firstToday: true, streak: 7), 7);
      expect(milestoneReached(firstToday: false, streak: 7), isNull);
      expect(milestoneReached(firstToday: true, streak: 8), isNull);
      expect(kStreakMilestones.first, 3);
    });

    test('review prompts only at happy moments, never after a low mood', () {
      expect(isHappyMoment(mood: 5), isTrue);
      expect(isHappyMoment(mood: 4), isFalse);
      expect(isHappyMoment(mood: 4, milestone: 7), isTrue);
      for (final low in [1, 2, 3]) {
        expect(isHappyMoment(mood: low, milestone: 30), isFalse);
      }
    });
  });

  group('insights', () {
    test('tag impact: average with vs without each tag', () {
      final day = DateTime(2026, 11, 1);
      final entries = [
        // With "exercise": 5, 4, 5.
        _on(day, 5, ['exercise', 'work']),
        _on(Dates.addDays(day, 1), 4, ['exercise', 'exercise']), // once
        _on(Dates.addDays(day, 2), 5, ['exercise', 'friends']),
        // Without: 2, 3, 3, 2.
        _on(Dates.addDays(day, 3), 2, ['work']),
        _on(Dates.addDays(day, 4), 3, ['work']),
        _on(Dates.addDays(day, 5), 3, ['friends']),
        _on(Dates.addDays(day, 6), 2, ['work', 'gone']),
      ];
      final impacts = tagImpacts(entries);
      final exercise = impacts.firstWhere((i) => i.tagId == 'exercise');
      expect(exercise.count, 3);
      expect(exercise.withAverage, closeTo(14 / 3, 1e-9));
      expect(exercise.withoutAverage, closeTo(2.5, 1e-9));
      expect(exercise.delta, closeTo(14 / 3 - 2.5, 1e-9));
      final work = impacts.firstWhere((i) => i.tagId == 'work');
      expect(work.withAverage, closeTo(3, 1e-9)); // 5, 2, 3, 2
      expect(work.withoutAverage, closeTo(4, 1e-9)); // 4, 5, 3
      expect(work.delta, closeTo(-1, 1e-9));
      // Highest lift first; too few samples ("friends" 2, "gone" 1) skipped.
      expect(impacts.map((i) => i.tagId), ['exercise', 'work']);
      // Deleted tags can be left out.
      expect(tagImpacts(entries, knownTags: {'work'}).map((i) => i.tagId), [
        'work',
      ]);
      expect(tagImpacts(entries, minSamples: 2).length, 3);
      expect(tagImpacts(const []), isEmpty);
    });

    test('a tag on every entry has nothing to compare with', () {
      final entries = [
        for (var i = 0; i < 6; i++)
          _on(DateTime(2026, 11, 1 + i), 3 + i % 2, ['sleep']),
      ];
      expect(tagImpacts(entries), isEmpty);
    });

    test('weekday averages, distribution and overall average', () {
      // Mon Nov 23 and Mon Nov 30; Sat Nov 28.
      final entries = [
        _entry(DateTime(2026, 11, 23, 9), 2),
        _entry(DateTime(2026, 11, 23, 20), 4), // Monday: day average 3
        _on(DateTime(2026, 11, 30), 5), // Monday: 5
        _on(DateTime(2026, 11, 28), 4), // Saturday
      ];
      final weekdays = weekdayAverages(groupByDay(entries).values);
      expect(weekdays[DateTime.monday], 4); // (3 + 5) / 2, per day
      expect(weekdays[DateTime.saturday], 4);
      expect(weekdays.containsKey(DateTime.sunday), isFalse);
      expect(moodDistribution(entries), [0, 1, 0, 2, 1]);
      expect(averageMood(entries), 3.75);
      expect(averageMood(const []), isNull);
    });

    test('trend buckets average the days with check-ins', () {
      final from = DateTime(2026, 11, 1);
      final days = groupByDay([
        _on(DateTime(2026, 11, 1), 2),
        _on(DateTime(2026, 11, 3), 4),
        _on(DateTime(2026, 11, 9), 5),
      ]);
      final daily = moodTrend(days, from: from, to: DateTime(2026, 11, 3));
      expect(daily.map((p) => p.average), [2, null, 4]);
      final weekly = moodTrend(
        days,
        from: from,
        to: DateTime(2026, 11, 10),
        bucketDays: 7,
      );
      expect(weekly.length, 2);
      expect(weekly[0].average, 3);
      expect(weekly[1].start, DateTime(2026, 11, 8));
      expect(weekly[1].average, 5);
    });

    test('ranges count calendar days, also across DST', () {
      final today = DateTime(2026, 11, 30);
      expect(InsightRange.month.since(today), DateTime(2026, 11, 1));
      // 90 days back crosses the US/EU autumn clock change.
      expect(InsightRange.quarter.since(today), DateTime(2026, 9, 2));
      final year = moodTrend(
        const {},
        from: InsightRange.year.since(today),
        to: today,
        bucketDays: InsightRange.year.bucketDays,
      );
      expect(year.length, 53); // 365 days in weeks
      for (final p in year) {
        expect(p.start.hour, 0, reason: '${p.start}');
      }
    });
  });

  group('calendar months', () {
    test('a month grid is 6 full weeks from the locale week start', () {
      final nov = DateTime(2026, 11); // Nov 1, 2026 is a Sunday
      final monday = monthGrid(nov);
      expect(monday.length, 42);
      expect(monday.first, DateTime(2026, 10, 26));
      expect(monday.first.weekday, DateTime.monday);
      final sunday = monthGrid(nov, firstWeekday: DateTime.sunday);
      expect(sunday.first, DateTime(2026, 11, 1));
      expect(sunday.last, DateTime(2026, 12, 12));
      for (final grid in [monday, sunday]) {
        final inMonth = [
          for (final d in grid)
            if (d.month == 11) d.day,
        ];
        expect(inMonth, [for (var i = 1; i <= 30; i++) i]);
      }
    });

    test('grids stay on midnights and never repeat a day around DST', () {
      for (final month in [
        DateTime(2026, 3),
        DateTime(2026, 10),
        DateTime(2026, 11),
      ]) {
        for (final start in [DateTime.monday, DateTime.sunday]) {
          final grid = monthGrid(month, firstWeekday: start);
          expect(grid.first.weekday, start);
          for (var i = 1; i < grid.length; i++) {
            expect(Dates.daysBetween(grid[i - 1], grid[i]), 1);
            expect(grid[i].hour, 0);
          }
        }
      }
    });

    test('month arithmetic', () {
      expect(addMonths(DateTime(2026, 11), 2), DateTime(2027, 1));
      expect(addMonths(DateTime(2026, 1), -1), DateTime(2025, 12));
      expect(monthsBetween(DateTime(2025, 12, 31), DateTime(2026, 2, 1)), 2);
      expect(daysInMonth(DateTime(2028, 2)), 29);
      expect(daysInMonth(DateTime(2026, 2)), 28);
      expect(monthOf(DateTime(2026, 11, 30, 23)), DateTime(2026, 11));
    });

    test('free users see this and last month; premium sees all', () {
      final today = DateTime(2026, 11, 30);
      bool open(DateTime m, {bool premium = false}) =>
          isMonthUnlocked(m, today, freeMonths: 2, premium: premium);
      expect(open(DateTime(2026, 11)), isTrue);
      expect(open(DateTime(2026, 10)), isTrue);
      expect(open(DateTime(2026, 9)), isFalse);
      expect(open(DateTime(2020, 1), premium: true), isTrue);
      // Across the new year.
      final jan = DateTime(2027, 1, 2);
      expect(
        isMonthUnlocked(DateTime(2026, 12), jan, freeMonths: 2, premium: false),
        isTrue,
      );
      expect(
        isMonthUnlocked(DateTime(2026, 11), jan, freeMonths: 2, premium: false),
        isFalse,
      );
    });

    test('free limits are remote-config knobs with sane defaults', () {
      final defaults = deepMerge(kCoreRemoteDefaults, const {
        'mood': {
          'freeTags': kDefaultFreeTags,
          'freeHistoryMonths': kDefaultFreeHistoryMonths,
        },
      });
      final config = RemoteConfig(defaults);
      expect(config.value<num>('mood.freeTags', 0), 3);
      expect(config.value<num>('mood.freeHistoryMonths', 0), 2);
      final remote = RemoteConfig(
        deepMerge(defaults, {
          'mood': {'freeHistoryMonths': 3},
        }),
      );
      expect(remote.value<num>('mood.freeHistoryMonths', 0), 3);
      expect(remote.value<num>('mood.freeTags', 0), 3);
    });
  });

  test('repository: entries, custom tags and profile', () async {
    final db = await sb.newDatabaseFactoryMemory().openDatabase('m.db');
    final repo = MoodRepository(LocalDb(db));
    final a = await repo.add(4, at: DateTime(2026, 11, 29, 20));
    final b = await repo.add(2, at: DateTime(2026, 11, 30, 9), tags: ['work']);
    expect((await repo.watchEntries().first).map((e) => e.id), [b.id, a.id]);
    final raw = await repo.entries.store.record(b.id).get(db);
    expect(raw!['day'], '20261130');

    await repo.save(b.copyWith(mood: 3, note: 'Better after lunch'));
    expect((await repo.entries.get(b.id))!.note, 'Better after lunch');
    await repo.remove(a.id);
    expect((await repo.entries.getAll()).single.id, b.id);

    final yoga = await repo.addTag('🧘', '  Yoga ');
    expect(yoga.id, startsWith(kCustomTagPrefix));
    expect(yoga.name, 'Yoga');
    expect((await repo.watchCustomTags().first).single.id, yoga.id);
    await repo.removeTag(yoga.id);
    expect(await repo.tags.getAll(), isEmpty);

    expect((await repo.watchProfile().first).reminderOn, isTrue);
    await repo.saveProfile(const MoodProfile(reminderOn: false));
    expect((await repo.watchProfile().first).reminderOn, isFalse);
    await db.close();
  });
}
