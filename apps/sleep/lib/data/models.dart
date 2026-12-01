import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';

/// How a night felt, 1 (terrible) … 5 (great). [value] is what is stored.
enum SleepQuality {
  terrible(1),
  poor(2),
  okay(3),
  good(4),
  great(5);

  const SleepQuality(this.value);

  final int value;

  static SleepQuality of(int value) => values[value.clamp(1, 5) - 1];

  /// The level closest to an [average] (halves round up).
  static SleepQuality nearest(double average) => of(average.round());
}

/// Longest note a night keeps.
const kMaxNoteLength = 500;

/// A night shorter than this is an accidental tap, not sleep.
const kMinNightMinutes = 10;

/// Longest night the editor accepts.
const kMaxNightHours = 20;

/// An open night older than this was forgotten: "Woke up" asks for the
/// time instead of using now.
const kStaleNightHours = 16;

/// One night of sleep (or any sleep period). An open night — "Going to
/// bed" tapped, "Woke up" not yet — has no [wake].
///
/// Durations are real elapsed time (`DateTime.difference` works on
/// instants), so a night is 7 hours long on the night the clocks spring
/// forward even though the wall clock says 23:00 → 07:00. Calendar
/// attribution goes through [Dates]: a night belongs to the day you woke
/// up.
@immutable
class Night {
  Night({
    required this.id,
    required this.bedtime,
    this.wake,
    int? quality,
    this.tags = const [],
    this.note = '',
  }) : quality = quality?.clamp(1, 5);

  final String id;
  final DateTime bedtime;
  final DateTime? wake;

  /// 1 (terrible) … 5 (great); null until rated.
  final int? quality;

  /// Tag ids from [kSleepTags].
  final List<String> tags;
  final String note;

  bool get isOpen => wake == null;

  bool get hasNote => note.trim().isNotEmpty;

  SleepQuality? get level => quality == null ? null : SleepQuality.of(quality!);

  /// Time asleep: until [wake], or until [now] while the night is open.
  /// Never negative.
  Duration duration([DateTime? now]) {
    final d = (wake ?? now ?? DateTime.now()).difference(bedtime);
    return d.isNegative ? Duration.zero : d;
  }

  /// The calendar day the night counts for: the day you woke up. Null
  /// while the night is open.
  String? get dayKey => wake == null ? null : Dates.dayKey(wake!);

  /// A finished night at least [goalMinutes] long.
  bool metGoal(int goalMinutes) =>
      wake != null && duration().inMinutes >= goalMinutes;

  Night copyWith({
    DateTime? bedtime,
    DateTime? wake,
    int? quality,
    List<String>? tags,
    String? note,
  }) => Night(
    id: id,
    bedtime: bedtime ?? this.bedtime,
    wake: wake ?? this.wake,
    quality: quality ?? this.quality,
    tags: tags ?? this.tags,
    note: note ?? this.note,
  );

  Map<String, Object?> toMap() => {
    'bed': bedtime.millisecondsSinceEpoch,
    'wake': wake?.millisecondsSinceEpoch,
    'day': dayKey,
    'quality': quality,
    'tags': tags,
    'note': note,
  };

  static Night fromMap(String id, Map<String, Object?> m) {
    final wake = (m['wake'] as num?)?.toInt();
    final note = m['note'] as String? ?? '';
    return Night(
      id: id,
      bedtime: DateTime.fromMillisecondsSinceEpoch(
        (m['bed'] as num?)?.toInt() ?? 0,
      ),
      wake: wake == null ? null : DateTime.fromMillisecondsSinceEpoch(wake),
      quality: (m['quality'] as num?)?.toInt(),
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
      other is Night &&
      other.id == id &&
      other.bedtime == bedtime &&
      other.wake == wake &&
      other.quality == quality &&
      listEquals(other.tags, tags) &&
      other.note == note;

  @override
  int get hashCode =>
      Object.hash(id, bedtime, wake, quality, Object.hashAll(tags), note);

  @override
  String toString() => 'Night($id, $bedtime → $wake, q=$quality, $tags)';
}

/// Something that may have affected a night (labels in the ARB files).
@immutable
class SleepTag {
  const SleepTag(this.id, this.emoji);

  final String id;
  final String emoji;
}

const kSleepTags = <SleepTag>[
  SleepTag('caffeine', '☕'),
  SleepTag('screen', '📱'),
  SleepTag('exercise', '🏃'),
  SleepTag('alcohol', '🍷'),
  SleepTag('stress', '😣'),
  SleepTag('nap', '💤'),
  SleepTag('noise', '🔊'),
];

final kSleepTagsById = {for (final t in kSleepTags) t.id: t};

// ---------------------------------------------------------------------------
// Clock times (minutes after midnight)

const kMinutesPerDay = 24 * 60;

int minutesOfDay(DateTime t) => t.hour * 60 + t.minute;

/// The bedtime and wake-up instants of a night that ended on [wakeDay] at
/// [wakeMinutes], having gone to bed at [bedMinutes]: the latest bedtime
/// before waking — the evening before for 23:00 → 07:00, the same day for
/// 01:30 → 09:00. Wall-clock times are rebuilt from date components, so
/// they stay right across daylight-saving changes.
({DateTime bedtime, DateTime wake}) nightTimes({
  required DateTime wakeDay,
  required int bedMinutes,
  required int wakeMinutes,
}) {
  final wake = DateTime(
    wakeDay.year,
    wakeDay.month,
    wakeDay.day,
    wakeMinutes ~/ 60,
    wakeMinutes % 60,
  );
  final bedDay = bedMinutes < wakeMinutes
      ? Dates.dateOnly(wakeDay)
      : Dates.addDays(wakeDay, -1);
  final bedtime = DateTime(
    bedDay.year,
    bedDay.month,
    bedDay.day,
    bedMinutes ~/ 60,
    bedMinutes % 60,
  );
  return (bedtime: bedtime, wake: wake);
}

/// Signed shortest way from clock time [a] to [b], in minutes
/// (−720 … 720]: 23:30 → 00:15 is +45.
int clockDelta(int a, int b) {
  final d = ((b - a) % kMinutesPerDay + kMinutesPerDay) % kMinutesPerDay;
  return d > kMinutesPerDay ~/ 2 ? d - kMinutesPerDay : d;
}

/// Mean clock time on the 24-hour circle: 23:30 and 00:30 average to
/// 00:00, not 12:00. Null for no times.
int? meanClock(Iterable<int> minutes) {
  final list = minutes.toList();
  if (list.isEmpty) return null;
  var x = 0.0;
  var y = 0.0;
  for (final m in list) {
    final a = 2 * math.pi * m / kMinutesPerDay;
    x += math.cos(a);
    y += math.sin(a);
  }
  if (x.abs() < 1e-9 && y.abs() < 1e-9) return list.first;
  final angle = math.atan2(y, x);
  final m = (angle / (2 * math.pi) * kMinutesPerDay).round();
  return (m % kMinutesPerDay + kMinutesPerDay) % kMinutesPerDay;
}

/// How much clock times vary: the standard deviation, in minutes, of their
/// distances from the circular mean. Null with fewer than two times.
int? clockSpread(Iterable<int> minutes) {
  final list = minutes.toList();
  if (list.length < 2) return null;
  final mean = meanClock(list)!;
  final squares = list.fold<double>(0, (sum, m) {
    final d = clockDelta(mean, m);
    return sum + d * d;
  });
  return math.sqrt(squares / list.length).round();
}

/// The target bedtime of the night ahead — or, in the small hours (before
/// 05:00), of the night you are in: with a 23:00 target it is "in 2 h" at
/// 21:00 and "an hour ago" at midnight. A target after midnight (00:30)
/// falls on the next calendar date.
DateTime upcomingBedtime(DateTime now, int bedMinutes) {
  final today = Dates.today(now);
  final base = now.hour < 5 ? Dates.addDays(today, -1) : today;
  final date = bedMinutes < 12 * 60 ? Dates.addDays(base, 1) : base;
  return DateTime(
    date.year,
    date.month,
    date.day,
    bedMinutes ~/ 60,
    bedMinutes % 60,
  );
}

/// The wake-up day offered when logging a missed night: last night (today)
/// unless it is logged already or still going on (before 05:00), then the
/// night before — and further back past nights already in [loggedDays]
/// (day keys), so the sheet doesn't open on a night that is there already
/// ("overlaps another night" before anything was touched). Looks back a
/// week ([kMissedNightSearchDays]): a daily logger is offered last night
/// again (a nap, a second sleep) rather than one from a month ago.
DateTime missedNightDay(
  DateTime now, {
  required bool loggedToday,
  Set<String> loggedDays = const {},
}) {
  final today = Dates.today(now);
  final first = loggedToday || now.hour < 5 ? Dates.addDays(today, -1) : today;
  for (var back = 0; back < kMissedNightSearchDays; back++) {
    final day = Dates.addDays(first, -back);
    if (!loggedDays.contains(Dates.dayKey(day))) return day;
  }
  return first;
}

/// How far back [missedNightDay] looks for a night not logged yet.
const kMissedNightSearchDays = 7;

/// When a forgotten night probably ended: the first usual wake-up after
/// [bedtime] when that makes a plausible night (3–14 hours), else bedtime
/// plus the goal (odd hours, e.g. after a night shift).
DateTime suggestedWake(
  DateTime bedtime, {
  required int usualWakeMinutes,
  required int goalMinutes,
}) {
  DateTime on(DateTime day) => DateTime(
    day.year,
    day.month,
    day.day,
    usualWakeMinutes ~/ 60,
    usualWakeMinutes % 60,
  );
  var wake = on(bedtime);
  if (!wake.isAfter(bedtime)) wake = on(Dates.addDays(bedtime, 1));
  final length = wake.difference(bedtime);
  if (length >= const Duration(hours: 3) &&
      length <= const Duration(hours: 14)) {
    return wake;
  }
  return bedtime.add(Duration(minutes: goalMinutes));
}

/// Rounds a clock time to [step] minutes (wheel defaults).
int roundClock(int minutes, [int step = 5]) =>
    ((minutes / step).round() * step) % kMinutesPerDay;

// ---------------------------------------------------------------------------
// Profile

const kDefaultGoalMinutes = 8 * 60;
const kMinGoalMinutes = 5 * 60;
const kMaxGoalMinutes = 11 * 60;
const kGoalStepMinutes = 15;
const kDefaultBedtimeMinutes = 23 * 60;
const kDefaultWakeMinutes = 7 * 60;
const kDefaultReminderLead = 30;

/// Lead times offered for the bedtime reminder (minutes before bedtime).
const kReminderLeads = <int>[0, 15, 30, 45, 60, 90];

/// The morning nudge comes this long after the target wake-up time.
const kMorningNudgeDelay = 30;

/// Goal, schedule and reminders. A document (not KvStore) so it is part of
/// backups.
@immutable
class SleepProfile {
  const SleepProfile({
    this.goalMinutes = kDefaultGoalMinutes,
    this.bedtimeMinutes = kDefaultBedtimeMinutes,
    this.wakeMinutes = kDefaultWakeMinutes,
    this.bedtimeReminder = true,
    this.reminderLead = kDefaultReminderLead,
    this.morningNudge = true,
  });

  /// Sleep goal per night.
  final int goalMinutes;

  /// Target bedtime / wake-up, minutes after midnight.
  final int bedtimeMinutes;
  final int wakeMinutes;

  final bool bedtimeReminder;

  /// Minutes before the target bedtime the reminder fires.
  final int reminderLead;

  /// A nudge after the target wake-up time when last night isn't logged.
  final bool morningNudge;

  Duration get goal => Duration(minutes: goalMinutes);

  int get morningNudgeMinutes =>
      (wakeMinutes + kMorningNudgeDelay) % kMinutesPerDay;

  SleepProfile copyWith({
    int? goalMinutes,
    int? bedtimeMinutes,
    int? wakeMinutes,
    bool? bedtimeReminder,
    int? reminderLead,
    bool? morningNudge,
  }) => SleepProfile(
    goalMinutes: goalMinutes ?? this.goalMinutes,
    bedtimeMinutes: bedtimeMinutes ?? this.bedtimeMinutes,
    wakeMinutes: wakeMinutes ?? this.wakeMinutes,
    bedtimeReminder: bedtimeReminder ?? this.bedtimeReminder,
    reminderLead: reminderLead ?? this.reminderLead,
    morningNudge: morningNudge ?? this.morningNudge,
  );

  Map<String, Object?> toMap() => {
    'goalMinutes': goalMinutes,
    'bedtimeMinutes': bedtimeMinutes,
    'wakeMinutes': wakeMinutes,
    'bedtimeReminder': bedtimeReminder,
    'reminderLead': reminderLead,
    'morningNudge': morningNudge,
  };

  static SleepProfile fromMap(String _, Map<String, Object?> m) {
    int clock(Object? v, int fallback) =>
        ((v as num?)?.toInt() ?? fallback).clamp(0, kMinutesPerDay - 1);
    final lead = (m['reminderLead'] as num?)?.toInt();
    return SleepProfile(
      goalMinutes: ((m['goalMinutes'] as num?)?.toInt() ?? kDefaultGoalMinutes)
          .clamp(kMinGoalMinutes, kMaxGoalMinutes),
      bedtimeMinutes: clock(m['bedtimeMinutes'], kDefaultBedtimeMinutes),
      wakeMinutes: clock(m['wakeMinutes'], kDefaultWakeMinutes),
      bedtimeReminder: m['bedtimeReminder'] != false,
      reminderLead: kReminderLeads.contains(lead)
          ? lead!
          : kDefaultReminderLead,
      morningNudge: m['morningNudge'] != false,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SleepProfile &&
      other.goalMinutes == goalMinutes &&
      other.bedtimeMinutes == bedtimeMinutes &&
      other.wakeMinutes == wakeMinutes &&
      other.bedtimeReminder == bedtimeReminder &&
      other.reminderLead == reminderLead &&
      other.morningNudge == morningNudge;

  @override
  int get hashCode => Object.hash(
    goalMinutes,
    bedtimeMinutes,
    wakeMinutes,
    bedtimeReminder,
    reminderLead,
    morningNudge,
  );
}

/// Remote config defaults (`sleep.*`): how many days of insights free
/// users get (7 = the week view), and whether "what affects your sleep" is
/// free.
const kDefaultFreeHistoryDays = 7;
const kDefaultFreeImpacts = false;

// ---------------------------------------------------------------------------
// Days

/// The finished nights that count for one calendar day (usually one).
@immutable
class SleepDay {
  SleepDay(this.day, Iterable<Night> nights)
    : nights = List.unmodifiable(
        [...nights]..sort((a, b) => a.bedtime.compareTo(b.bedtime)),
      );

  final DateTime day;
  final List<Night> nights;

  String get key => Dates.dayKey(day);

  /// All sleep that ended on this day.
  Duration get total =>
      nights.fold(Duration.zero, (sum, n) => sum + n.duration());

  /// The longest night: its bedtime is the day's bedtime.
  Night get main =>
      nights.reduce((a, b) => b.duration() > a.duration() ? b : a);

  /// Average quality of the rated nights; null when none is rated.
  double? get quality => averageQuality(nights);

  bool metGoal(int goalMinutes) => total.inMinutes >= goalMinutes;
}

/// Finished nights grouped by the day they ended (day key → day).
Map<String, SleepDay> groupByDay(Iterable<Night> nights) {
  final byKey = <String, List<Night>>{};
  for (final n in nights) {
    final key = n.dayKey;
    if (key != null) (byKey[key] ??= []).add(n);
  }
  return {
    for (final MapEntry(:key, :value) in byKey.entries)
      key: SleepDay(Dates.parseDayKey(key), value),
  };
}

/// Days from [from] through [to] (calendar days, inclusive) that have a
/// logged night, oldest first.
List<SleepDay> daysBetween(
  Map<String, SleepDay> days,
  DateTime from,
  DateTime to,
) {
  final a = Dates.dayKey(from);
  final b = Dates.dayKey(to);
  return [
    for (final key in days.keys.toList()..sort())
      if (key.compareTo(a) >= 0 && key.compareTo(b) <= 0) days[key]!,
  ];
}

double? averageQuality(Iterable<Night> nights) {
  var n = 0;
  var sum = 0;
  for (final night in nights) {
    final q = night.quality;
    if (q == null) continue;
    n++;
    sum += q;
  }
  return n == 0 ? null : sum / n;
}

/// The usual bedtime and wake-up (minutes after midnight, rounded to five
/// minutes): circular means over the [count] most recent nights, or the
/// fallbacks (the targets) before anything is logged.
({int bed, int wake}) usualTimes(
  Iterable<Night> nights, {
  required int fallbackBed,
  required int fallbackWake,
  int count = 14,
}) {
  final recent = [
    for (final n in nights)
      if (!n.isOpen) n,
  ]..sort((a, b) => b.wake!.compareTo(a.wake!));
  final take = recent.take(count).toList();
  final bed = meanClock([for (final n in take) minutesOfDay(n.bedtime)]);
  final wake = meanClock([for (final n in take) minutesOfDay(n.wake!)]);
  return (
    bed: bed == null ? fallbackBed : roundClock(bed),
    wake: wake == null ? fallbackWake : roundClock(wake),
  );
}

// ---------------------------------------------------------------------------
// Streaks

/// Nights logged in a row: consecutive wake-up days ending today — or
/// yesterday while today's night is still to be logged.
int loggedStreak(Iterable<String> dayKeys, DateTime today) {
  final keys = dayKeys.toSet();
  var day = Dates.dateOnly(today);
  if (!keys.contains(Dates.dayKey(day))) day = Dates.addDays(day, -1);
  var streak = 0;
  while (keys.contains(Dates.dayKey(day))) {
    streak++;
    day = Dates.addDays(day, -1);
  }
  return streak;
}

/// Days in a row that met the goal, ending today — or yesterday while
/// today's night is still to be logged.
int goalStreak(Map<String, SleepDay> days, DateTime today, int goalMinutes) =>
    loggedStreak([
      for (final d in days.values)
        if (d.metGoal(goalMinutes)) d.key,
    ], today);

/// Goal-streak lengths that get a celebration.
const kGoalStreakMilestones = <int>[3, 5, 7, 10, 14, 21, 30, 50, 75, 100];

/// The milestone a newly logged night reaches: the goal streak grew from
/// [before] to [after] and landed on a milestone.
int? goalMilestone({required int before, required int after}) =>
    after > before && kGoalStreakMilestones.contains(after) ? after : null;

// ---------------------------------------------------------------------------
// Insights

/// Insights ranges; free users see the ones up to `sleep.freeHistoryDays`.
enum InsightRange {
  week(7),
  month(30),
  quarter(90);

  const InsightRange(this.days);

  /// Calendar days including today.
  final int days;

  /// Days per bar in the duration chart.
  int get bucketDays => this == quarter ? 7 : 1;

  DateTime since(DateTime today) =>
      Dates.addDays(Dates.dateOnly(today), -(days - 1));
}

bool isRangeUnlocked(
  InsightRange range, {
  required int freeDays,
  required bool premium,
}) => premium || range.days <= freeDays;

@immutable
class SleepStats {
  const SleepStats({
    required this.days,
    required this.average,
    required this.quality,
    required this.spread,
    required this.debt,
    required this.goalMet,
    required this.bedtime,
    required this.wake,
  });

  /// Days with a logged night.
  final int days;

  /// Average sleep per logged day; null without nights.
  final Duration? average;

  /// Average quality of rated nights.
  final double? quality;

  /// Consistency: spread of the bedtimes (standard deviation, minutes);
  /// null with fewer than two nights.
  final int? spread;

  /// Time below the goal, added up over the logged days (nights over the
  /// goal don't pay it back).
  final Duration debt;

  /// Logged days that met the goal.
  final int goalMet;

  /// Average bedtime / wake-up (minutes after midnight).
  final int? bedtime;
  final int? wake;
}

/// Stats over the logged days from [from] through [to].
SleepStats statsFor(
  Map<String, SleepDay> days, {
  required DateTime from,
  required DateTime to,
  required int goalMinutes,
}) {
  final list = daysBetween(days, from, to);
  if (list.isEmpty) {
    return const SleepStats(
      days: 0,
      average: null,
      quality: null,
      spread: null,
      debt: Duration.zero,
      goalMet: 0,
      bedtime: null,
      wake: null,
    );
  }
  final goal = Duration(minutes: goalMinutes);
  var total = Duration.zero;
  var debt = Duration.zero;
  var met = 0;
  for (final d in list) {
    total += d.total;
    if (d.total < goal) debt += goal - d.total;
    if (d.metGoal(goalMinutes)) met++;
  }
  final bedtimes = [for (final d in list) minutesOfDay(d.main.bedtime)];
  return SleepStats(
    days: list.length,
    average: Duration(seconds: total.inSeconds ~/ list.length),
    quality: averageQuality([for (final d in list) ...d.nights]),
    spread: clockSpread(bedtimes),
    debt: debt,
    goalMet: met,
    bedtime: meanClock(bedtimes),
    wake: meanClock([for (final d in list) minutesOfDay(d.main.wake!)]),
  );
}

/// Average hours slept per bucket of [bucketDays] calendar days from
/// [from] through [to] (logged days only); null for buckets without a log.
List<({DateTime start, double? hours})> durationBuckets(
  Map<String, SleepDay> days, {
  required DateTime from,
  required DateTime to,
  int bucketDays = 1,
}) {
  final out = <({DateTime start, double? hours})>[];
  final last = Dates.dateOnly(to);
  var start = Dates.dateOnly(from);
  while (!start.isAfter(last)) {
    var minutes = 0;
    var n = 0;
    var day = start;
    for (var i = 0; i < bucketDays && !day.isAfter(last); i++) {
      final d = days[Dates.dayKey(day)];
      if (d != null) {
        minutes += d.total.inMinutes;
        n++;
      }
      day = Dates.addDays(day, 1);
    }
    out.add((start: start, hours: n == 0 ? null : minutes / n / 60));
    start = day;
  }
  return out;
}

/// How nights with a tag differ from nights without it.
@immutable
class TagImpact {
  const TagImpact({
    required this.tagId,
    required this.count,
    required this.qualityWith,
    required this.qualityWithout,
    required this.durationWith,
    required this.durationWithout,
  });

  final String tagId;

  /// Nights with the tag.
  final int count;

  /// Average quality with / without the tag (rated nights only); null
  /// without enough ratings on a side.
  final double? qualityWith;
  final double? qualityWithout;

  /// Average duration with / without the tag.
  final Duration durationWith;
  final Duration durationWithout;

  double? get qualityDelta => qualityWith == null || qualityWithout == null
      ? null
      : qualityWith! - qualityWithout!;

  Duration get durationDelta => durationWith - durationWithout;

  @override
  String toString() =>
      'TagImpact($tagId, n=$count, q ${qualityDelta?.toStringAsFixed(2)}, '
      '${durationDelta.inMinutes} min)';
}

/// Average quality and duration of finished nights with each tag vs.
/// nights without it. A tag needs [minSamples] nights on both sides, so one
/// odd night does not make a pattern. Sorted from most helpful (quality,
/// then duration) to most harmful.
List<TagImpact> tagImpacts(Iterable<Night> nights, {int minSamples = 3}) {
  final done = [
    for (final n in nights)
      if (!n.isOpen) n,
  ];
  final out = <TagImpact>[];
  for (final tag in kSleepTags) {
    final withTag = [
      for (final n in done)
        if (n.tags.contains(tag.id)) n,
    ];
    final without = [
      for (final n in done)
        if (!n.tags.contains(tag.id)) n,
    ];
    if (withTag.length < minSamples || without.length < minSamples) continue;
    double? quality(List<Night> list) {
      final rated = [
        for (final n in list)
          if (n.quality != null) n,
      ];
      return rated.length < minSamples ? null : averageQuality(rated);
    }

    Duration average(List<Night> list) => Duration(
      seconds:
          list.fold<int>(0, (s, n) => s + n.duration().inSeconds) ~/
          list.length,
    );
    out.add(
      TagImpact(
        tagId: tag.id,
        count: withTag.length,
        qualityWith: quality(withTag),
        qualityWithout: quality(without),
        durationWith: average(withTag),
        durationWithout: average(without),
      ),
    );
  }
  double score(TagImpact i) =>
      (i.qualityDelta ?? 0) + i.durationDelta.inMinutes / 120;
  out.sort((a, b) => score(b).compareTo(score(a)));
  return out;
}

/// Finished nights that ended on or after [since] (a calendar day).
List<Night> nightsSince(Iterable<Night> nights, DateTime since) {
  final from = Dates.dayKey(since);
  return [
    for (final n in nights)
      if (n.dayKey != null && n.dayKey!.compareTo(from) >= 0) n,
  ];
}

/// Whether [candidate] overlaps another night (an open night lasts until
/// [now]). Nights that only touch end-to-start do not overlap.
bool overlapsOther(Night candidate, Iterable<Night> nights, DateTime now) {
  final start = candidate.bedtime;
  final end = candidate.wake ?? now;
  for (final n in nights) {
    if (n.id == candidate.id) continue;
    if (start.isBefore(n.wake ?? now) && n.bedtime.isBefore(end)) return true;
  }
  return false;
}

/// Why a night can't be saved (null when it can).
enum NightProblem { future, tooShort, tooLong, overlap }

NightProblem? validateNight(Night night, Iterable<Night> others, DateTime now) {
  final wake = night.wake;
  if (night.bedtime.isAfter(now) || (wake != null && wake.isAfter(now))) {
    return NightProblem.future;
  }
  if (wake != null) {
    final d = night.duration();
    if (d.inMinutes < kMinNightMinutes) return NightProblem.tooShort;
    if (d > const Duration(hours: kMaxNightHours)) return NightProblem.tooLong;
  }
  if (overlapsOther(night, others, now)) return NightProblem.overlap;
  return null;
}
