import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';

/// The five-step mood scale. [value] (1–5) is what gets stored.
enum Mood {
  awful(1),
  bad(2),
  okay(3),
  good(4),
  great(5);

  const Mood(this.value);

  final int value;

  static Mood of(int value) => Mood.values[value.clamp(1, 5) - 1];

  /// The level closest to a day's [average] (halves round up).
  static Mood nearest(double average) => of(average.round());
}

/// Longest note an entry keeps.
const kMaxNoteLength = 500;

/// One check-in. A day can have several; the day's mood is their average.
@immutable
class MoodEntry {
  MoodEntry({
    required this.id,
    required this.at,
    required int mood,
    this.tags = const [],
    this.note = '',
  }) : mood = mood.clamp(1, 5);

  final String id;

  /// Local time of the check-in; decides the calendar day it counts for.
  final DateTime at;

  /// 1 (awful) … 5 (great).
  final int mood;

  /// Tag ids (built-in ids or `c-…` custom ids).
  final List<String> tags;
  final String note;

  Mood get level => Mood.of(mood);

  String get dayKey => Dates.dayKey(at);

  bool get hasNote => note.trim().isNotEmpty;

  MoodEntry copyWith({
    DateTime? at,
    int? mood,
    List<String>? tags,
    String? note,
  }) => MoodEntry(
    id: id,
    at: at ?? this.at,
    mood: mood ?? this.mood,
    tags: tags ?? this.tags,
    note: note ?? this.note,
  );

  Map<String, Object?> toMap() => {
    'at': at.millisecondsSinceEpoch,
    'day': dayKey,
    'mood': mood,
    'tags': tags,
    'note': note,
  };

  static MoodEntry fromMap(String id, Map<String, Object?> m) {
    final note = m['note'] as String? ?? '';
    return MoodEntry(
      id: id,
      at: DateTime.fromMillisecondsSinceEpoch((m['at'] as num?)?.toInt() ?? 0),
      mood: (m['mood'] as num?)?.toInt() ?? 3,
      tags: [
        for (final t in (m['tags'] as List?) ?? const [])
          if (t is String) t,
      ],
      note: note.length > kMaxNoteLength
          ? note.substring(0, kMaxNoteLength)
          : note,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is MoodEntry &&
      other.id == id &&
      other.at == at &&
      other.mood == mood &&
      listEquals(other.tags, tags) &&
      other.note == note;

  @override
  int get hashCode => Object.hash(id, at, mood, Object.hashAll(tags), note);
}

/// An activity tag. Built-in tags are localized by [id]; custom tags carry
/// their own [name].
@immutable
class MoodTag {
  const MoodTag({
    required this.id,
    required this.emoji,
    this.name,
    this.createdAt,
  });

  const MoodTag.builtIn(this.id, this.emoji) : name = null, createdAt = null;

  final String id;
  final String emoji;

  /// Only for custom tags.
  final String? name;
  final DateTime? createdAt;

  bool get isCustom => id.startsWith(kCustomTagPrefix);

  Map<String, Object?> toMap() => {
    'emoji': emoji,
    'name': name,
    'createdAt': createdAt?.millisecondsSinceEpoch,
  };

  static MoodTag fromMap(String id, Map<String, Object?> m) {
    final created = (m['createdAt'] as num?)?.toInt();
    return MoodTag(
      id: id,
      emoji: m['emoji'] as String? ?? '🏷️',
      name: m['name'] as String? ?? '',
      createdAt: created == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(created),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is MoodTag &&
      other.id == id &&
      other.emoji == emoji &&
      other.name == name;

  @override
  int get hashCode => Object.hash(id, emoji, name);
}

const kCustomTagPrefix = 'c-';
const kMaxTagNameLength = 24;

/// Activities offered out of the box (labels in the ARB files).
const kBuiltInTags = <MoodTag>[
  MoodTag.builtIn('sleep', '😴'),
  MoodTag.builtIn('exercise', '🏃'),
  MoodTag.builtIn('nature', '🌿'),
  MoodTag.builtIn('friends', '👫'),
  MoodTag.builtIn('family', '🏡'),
  MoodTag.builtIn('love', '💞'),
  MoodTag.builtIn('work', '💼'),
  MoodTag.builtIn('reading', '📚'),
  MoodTag.builtIn('rest', '🛋️'),
  MoodTag.builtIn('food', '🍲'),
  MoodTag.builtIn('music', '🎧'),
  MoodTag.builtIn('creative', '🎨'),
  MoodTag.builtIn('selfcare', '🛁'),
  MoodTag.builtIn('unwell', '🤒'),
];

/// Emoji offered when creating a custom tag.
const kTagEmojis = <String>[
  '☕',
  '🍵',
  '🧘',
  '🚶',
  '🚴',
  '🏊',
  '⚽',
  '🎮',
  '🎬',
  '📺',
  '🎤',
  '🎹',
  '✍️',
  '🧠',
  '💻',
  '📱',
  '🛒',
  '🧹',
  '🍳',
  '🌞',
  '🌧️',
  '❄️',
  '✈️',
  '🚗',
  '🐶',
  '🐱',
  '👶',
  '🎁',
  '🍷',
  '💊',
  '🙏',
  '🌙',
  '🏖️',
  '⛰️',
  '💪',
  '🏷️',
];

/// Reminder and tag preferences. A document (not KvStore) so they are part
/// of backups.
@immutable
class MoodProfile {
  const MoodProfile({
    this.reminderOn = true,
    this.reminderMinutes = kDefaultReminderMinutes,
    this.hiddenTags = const [],
  });

  final bool reminderOn;

  /// Minutes after midnight, local time.
  final int reminderMinutes;

  /// Built-in tags the user turned off.
  final List<String> hiddenTags;

  MoodProfile copyWith({
    bool? reminderOn,
    int? reminderMinutes,
    List<String>? hiddenTags,
  }) => MoodProfile(
    reminderOn: reminderOn ?? this.reminderOn,
    reminderMinutes: reminderMinutes ?? this.reminderMinutes,
    hiddenTags: hiddenTags ?? this.hiddenTags,
  );

  Map<String, Object?> toMap() => {
    'reminderOn': reminderOn,
    'reminderMinutes': reminderMinutes,
    'hiddenTags': hiddenTags,
  };

  static MoodProfile fromMap(String _, Map<String, Object?> m) => MoodProfile(
    reminderOn: m['reminderOn'] != false,
    reminderMinutes:
        ((m['reminderMinutes'] as num?)?.toInt() ?? kDefaultReminderMinutes)
            .clamp(0, 24 * 60 - 1),
    hiddenTags: [
      for (final t in (m['hiddenTags'] as List?) ?? const [])
        if (t is String) t,
    ],
  );
}

const kDefaultReminderMinutes = 20 * 60;

/// Remote config defaults (`mood.*`): custom tags without premium, and how
/// many calendar months (this one included) free users see in color.
const kDefaultFreeTags = 3;
const kDefaultFreeHistoryMonths = 2;

// ---------------------------------------------------------------------------
// Days and averages

/// All check-ins of one calendar day, oldest first.
@immutable
class DayMood {
  DayMood(this.day, Iterable<MoodEntry> entries)
    : entries = List.unmodifiable(
        [...entries]..sort((a, b) => a.at.compareTo(b.at)),
      );

  final DateTime day;
  final List<MoodEntry> entries;

  String get key => Dates.dayKey(day);

  /// Mean of the day's moods (1–5).
  double get average =>
      entries.fold<int>(0, (sum, e) => sum + e.mood) / entries.length;

  Mood get mood => Mood.nearest(average);
}

/// Groups entries by the calendar day they were made on.
Map<String, DayMood> groupByDay(Iterable<MoodEntry> entries) {
  final byKey = <String, List<MoodEntry>>{};
  for (final e in entries) {
    (byKey[e.dayKey] ??= []).add(e);
  }
  return {
    for (final MapEntry(:key, :value) in byKey.entries)
      key: DayMood(Dates.parseDayKey(key), value),
  };
}

/// Entries from [since] (a calendar day, inclusive) on; all when null.
List<MoodEntry> entriesSince(Iterable<MoodEntry> entries, DateTime? since) {
  if (since == null) return [...entries];
  final from = Dates.dayKey(since);
  return [
    for (final e in entries)
      if (e.dayKey.compareTo(from) >= 0) e,
  ];
}

// ---------------------------------------------------------------------------
// Streaks

/// Days in a row with at least one check-in, ending today — or yesterday
/// while today's check-in is still to come.
int checkInStreak(Iterable<MoodEntry> entries, DateTime today) {
  final days = {for (final e in entries) e.dayKey};
  var day = Dates.dateOnly(today);
  if (!days.contains(Dates.dayKey(day))) day = Dates.addDays(day, -1);
  var streak = 0;
  while (days.contains(Dates.dayKey(day))) {
    streak++;
    day = Dates.addDays(day, -1);
  }
  return streak;
}

/// The longest run of consecutive check-in days ever.
int longestStreak(Iterable<MoodEntry> entries) {
  final keys = {for (final e in entries) e.dayKey}.toList()..sort();
  var best = 0;
  var run = 0;
  DateTime? previous;
  for (final key in keys) {
    final day = Dates.parseDayKey(key);
    run = previous != null && Dates.isSameDay(Dates.addDays(previous, 1), day)
        ? run + 1
        : 1;
    if (run > best) best = run;
    previous = day;
  }
  return best;
}

/// Streak lengths that get a celebration.
const kStreakMilestones = <int>[3, 7, 14, 30, 60, 100, 180, 365];

/// The milestone a check-in reaches: only the first check-in of a day can
/// extend the streak.
int? milestoneReached({required bool firstToday, required int streak}) =>
    firstToday && kStreakMilestones.contains(streak) ? streak : null;

/// Whether a check-in is a good moment to ask for a store rating: never
/// after a low mood, only on great days or when a good day hits a streak
/// milestone. (The review service still rate-limits.)
bool isHappyMoment({required int mood, int? milestone}) =>
    mood >= Mood.good.value && (milestone != null || mood == Mood.great.value);

// ---------------------------------------------------------------------------
// Insights

/// How the average mood differs with and without a tag.
@immutable
class TagImpact {
  const TagImpact({
    required this.tagId,
    required this.withAverage,
    required this.withoutAverage,
    required this.count,
  });

  final String tagId;
  final double withAverage;
  final double withoutAverage;

  /// Entries with the tag.
  final int count;

  double get delta => withAverage - withoutAverage;

  @override
  String toString() =>
      'TagImpact($tagId, $withAverage vs $withoutAverage, n=$count)';
}

/// Average mood of entries with each tag vs. entries without it, highest
/// lift first. A tag needs [minSamples] entries on both sides, so one odd
/// day does not make a pattern.
List<TagImpact> tagImpacts(
  Iterable<MoodEntry> entries, {
  int minSamples = 3,
  Set<String>? knownTags,
}) {
  final list = entries.toList();
  if (list.isEmpty) return const [];
  final total = list.fold<int>(0, (sum, e) => sum + e.mood);
  final sums = <String, int>{};
  final counts = <String, int>{};
  for (final e in list) {
    for (final tag in e.tags.toSet()) {
      if (knownTags != null && !knownTags.contains(tag)) continue;
      sums[tag] = (sums[tag] ?? 0) + e.mood;
      counts[tag] = (counts[tag] ?? 0) + 1;
    }
  }
  final out = <TagImpact>[];
  for (final tag in counts.keys) {
    final n = counts[tag]!;
    final rest = list.length - n;
    if (n < minSamples || rest < minSamples) continue;
    out.add(
      TagImpact(
        tagId: tag,
        withAverage: sums[tag]! / n,
        withoutAverage: (total - sums[tag]!) / rest,
        count: n,
      ),
    );
  }
  out.sort((a, b) {
    final byDelta = b.delta.compareTo(a.delta);
    return byDelta != 0 ? byDelta : b.count.compareTo(a.count);
  });
  return out;
}

/// Average of the day averages per weekday (1 = Monday … 7 = Sunday);
/// weekdays without check-ins are missing.
Map<int, double> weekdayAverages(Iterable<DayMood> days) {
  final sums = <int, double>{};
  final counts = <int, int>{};
  for (final d in days) {
    final w = d.day.weekday;
    sums[w] = (sums[w] ?? 0) + d.average;
    counts[w] = (counts[w] ?? 0) + 1;
  }
  return {for (final w in sums.keys) w: sums[w]! / counts[w]!};
}

/// Number of entries per mood, index 0 = awful … 4 = great.
List<int> moodDistribution(Iterable<MoodEntry> entries) {
  final out = List<int>.filled(5, 0);
  for (final e in entries) {
    out[e.mood - 1]++;
  }
  return out;
}

double? averageMood(Iterable<MoodEntry> entries) {
  var n = 0;
  var sum = 0;
  for (final e in entries) {
    n++;
    sum += e.mood;
  }
  return n == 0 ? null : sum / n;
}

/// Insights ranges; free users see [month].
enum InsightRange {
  month(30, 1),
  quarter(90, 3),
  year(365, 7);

  const InsightRange(this.days, this.bucketDays);

  /// Calendar days including today.
  final int days;

  /// Days per point on the trend line.
  final int bucketDays;

  DateTime since(DateTime today) =>
      Dates.addDays(Dates.dateOnly(today), -(days - 1));
}

@immutable
class TrendPoint {
  const TrendPoint(this.start, this.average);

  final DateTime start;

  /// Mean of the day averages in the bucket; null without check-ins.
  final double? average;

  @override
  String toString() => 'TrendPoint(${Dates.dayKey(start)}, $average)';
}

/// Buckets of [bucketDays] calendar days from [from] through [to]; each
/// point averages the days that have check-ins.
List<TrendPoint> moodTrend(
  Map<String, DayMood> days, {
  required DateTime from,
  required DateTime to,
  int bucketDays = 1,
}) {
  final out = <TrendPoint>[];
  final last = Dates.dateOnly(to);
  var start = Dates.dateOnly(from);
  while (!start.isAfter(last)) {
    var sum = 0.0;
    var n = 0;
    var day = start;
    for (var i = 0; i < bucketDays && !day.isAfter(last); i++) {
      final d = days[Dates.dayKey(day)];
      if (d != null) {
        sum += d.average;
        n++;
      }
      day = Dates.addDays(day, 1);
    }
    out.add(TrendPoint(start, n == 0 ? null : sum / n));
    start = day;
  }
  return out;
}

// ---------------------------------------------------------------------------
// Months

/// First day of [d]'s month.
DateTime monthOf(DateTime d) => DateTime(d.year, d.month);

DateTime addMonths(DateTime month, int months) =>
    DateTime(month.year, month.month + months);

/// Whole months from [from]'s month to [to]'s month.
int monthsBetween(DateTime from, DateTime to) =>
    (to.year - from.year) * 12 + to.month - from.month;

int daysInMonth(DateTime month) => DateTime(month.year, month.month + 1, 0).day;

/// The 42 days (6 weeks) shown for [month], starting on the week's
/// [firstWeekday] (1 = Monday … 7 = Sunday) on or before the 1st.
List<DateTime> monthGrid(DateTime month, {int firstWeekday = DateTime.monday}) {
  final first = monthOf(month);
  final lead = (first.weekday - firstWeekday) % 7;
  final start = Dates.addDays(first, -lead);
  return [for (var i = 0; i < 42; i++) Dates.addDays(start, i)];
}

/// Free users see the [freeMonths] most recent months (this one included)
/// in the calendar and year views; entries are never hidden from lists.
bool isMonthUnlocked(
  DateTime month,
  DateTime today, {
  required int freeMonths,
  required bool premium,
}) {
  if (premium) return true;
  return monthsBetween(monthOf(month), monthOf(today)) < freeMonths;
}
