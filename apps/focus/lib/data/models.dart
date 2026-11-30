import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';

// ---------------------------------------------------------------------------
// Sessions

/// A focus session shorter than this (stopped or skipped right away) is not
/// kept.
const kMinLoggedSeconds = 60;

/// Bounds for a session added or edited by hand.
const kMinSessionMinutes = 1;
const kMaxSessionMinutes = 240;

/// One logged block of focus.
///
/// [start] and [end] are wall-clock instants (pauses included); [seconds] is
/// the time actually focused. Durations are real elapsed time, so a session
/// is 25 minutes long even on the night the clocks change. A session counts
/// for the calendar day it started on ([dayKey]), also when it runs past
/// midnight.
@immutable
class FocusSession {
  FocusSession({
    required this.id,
    required this.start,
    required this.end,
    required int seconds,
    this.labelId,
    this.completed = true,
    this.manual = false,
  }) : seconds = math.max(0, seconds);

  /// A session added by hand: [minutes] from [start], no pauses.
  factory FocusSession.manual({
    required String id,
    required DateTime start,
    required int minutes,
    String? labelId,
  }) => FocusSession(
    id: id,
    start: start,
    end: start.add(Duration(minutes: minutes)),
    seconds: minutes * 60,
    labelId: labelId,
    manual: true,
  );

  final String id;
  final DateTime start;
  final DateTime end;

  /// Time focused, pauses excluded.
  final int seconds;

  /// A built-in or custom label id; null for no label.
  final String? labelId;

  /// Ran its full planned length (or was added by hand). Only completed
  /// sessions count toward the daily goal and the long-break rhythm;
  /// sessions stopped early still count their minutes.
  final bool completed;

  /// Added or re-timed by hand.
  final bool manual;

  Duration get duration => Duration(seconds: seconds);

  /// The day the session counts for: the day it started.
  String get dayKey => Dates.dayKey(start);

  bool get hasLabel => labelId != null;

  FocusSession copyWith({
    DateTime? start,
    DateTime? end,
    int? seconds,
    String? Function()? labelId,
    bool? completed,
    bool? manual,
  }) => FocusSession(
    id: id,
    start: start ?? this.start,
    end: end ?? this.end,
    seconds: seconds ?? this.seconds,
    labelId: labelId == null ? this.labelId : labelId(),
    completed: completed ?? this.completed,
    manual: manual ?? this.manual,
  );

  /// The same session moved to [start] and [minutes] long (no pauses).
  FocusSession retimed({required DateTime start, required int minutes}) =>
      copyWith(
        start: start,
        end: start.add(Duration(minutes: minutes)),
        seconds: minutes * 60,
        manual: true,
      );

  Map<String, Object?> toMap() => {
    'start': start.millisecondsSinceEpoch,
    'end': end.millisecondsSinceEpoch,
    'day': dayKey,
    'seconds': seconds,
    'label': labelId,
    'completed': completed,
    'manual': manual,
  };

  static FocusSession fromMap(String id, Map<String, Object?> m) {
    final start = DateTime.fromMillisecondsSinceEpoch(
      (m['start'] as num?)?.toInt() ?? 0,
    );
    final end = (m['end'] as num?)?.toInt();
    final seconds = (m['seconds'] as num?)?.toInt() ?? 0;
    return FocusSession(
      id: id,
      start: start,
      end: end == null
          ? start.add(Duration(seconds: seconds))
          : DateTime.fromMillisecondsSinceEpoch(end),
      seconds: seconds,
      labelId: m['label'] as String?,
      completed: m['completed'] != false,
      manual: m['manual'] == true,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is FocusSession &&
      other.id == id &&
      other.start == start &&
      other.end == end &&
      other.seconds == seconds &&
      other.labelId == labelId &&
      other.completed == completed &&
      other.manual == manual;

  @override
  int get hashCode =>
      Object.hash(id, start, end, seconds, labelId, completed, manual);

  @override
  String toString() =>
      'FocusSession($id, $start → $end, ${seconds}s, $labelId'
      '${completed ? '' : ', partial'}${manual ? ', manual' : ''})';
}

/// Why a session can't be saved (null when it can).
enum SessionProblem { future, tooShort, tooLong, overlap }

/// Checks a session added or edited by hand against the others (and the
/// focus session running right now, from [runningSince] until [now]).
/// Sessions that only touch end-to-start do not overlap.
SessionProblem? validateSession(
  FocusSession session,
  Iterable<FocusSession> others,
  DateTime now, {
  DateTime? runningSince,
}) {
  if (session.end.isAfter(now)) return SessionProblem.future;
  final minutes = session.duration.inMinutes;
  if (minutes < kMinSessionMinutes) return SessionProblem.tooShort;
  if (minutes > kMaxSessionMinutes) return SessionProblem.tooLong;
  bool overlaps(DateTime start, DateTime end) =>
      session.start.isBefore(end) && start.isBefore(session.end);
  for (final s in others) {
    if (s.id != session.id && overlaps(s.start, s.end)) {
      return SessionProblem.overlap;
    }
  }
  if (runningSince != null && overlaps(runningSince, now)) {
    return SessionProblem.overlap;
  }
  return null;
}

// ---------------------------------------------------------------------------
// Labels

/// What a focus session was about. Built-in labels have their name in the
/// ARB files; custom ones carry [name].
@immutable
class FocusLabel {
  const FocusLabel({
    required this.id,
    required this.emoji,
    this.name,
    this.createdAt,
  });

  final String id;
  final String emoji;

  /// Custom labels only.
  final String? name;
  final DateTime? createdAt;

  bool get isCustom => id.startsWith(kCustomLabelPrefix);

  Map<String, Object?> toMap() => {
    'emoji': emoji,
    'name': name,
    'createdAt': createdAt?.millisecondsSinceEpoch,
  };

  static FocusLabel fromMap(String id, Map<String, Object?> m) {
    final created = (m['createdAt'] as num?)?.toInt();
    final name = (m['name'] as String? ?? '').trim();
    return FocusLabel(
      id: id,
      emoji: m['emoji'] as String? ?? '🏷️',
      name: name.length > kMaxLabelNameLength
          ? name.substring(0, kMaxLabelNameLength)
          : name,
      createdAt: created == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(created),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is FocusLabel &&
      other.id == id &&
      other.emoji == emoji &&
      other.name == name &&
      other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(id, emoji, name, createdAt);

  @override
  String toString() => 'FocusLabel($id, $emoji, $name)';
}

const kCustomLabelPrefix = 'c-';
const kMaxLabelNameLength = 24;

const kBuiltInLabels = <FocusLabel>[
  FocusLabel(id: 'work', emoji: '💼'),
  FocusLabel(id: 'study', emoji: '📚'),
  FocusLabel(id: 'reading', emoji: '📖'),
  FocusLabel(id: 'writing', emoji: '✍️'),
  FocusLabel(id: 'code', emoji: '💻'),
  FocusLabel(id: 'creative', emoji: '🎨'),
];

/// Emoji offered for a new label.
const kLabelEmojis = <String>[
  '🎯', '🎓', '🚀', '🧠', '📝', '📊', '🗣️', '🎸', '🧘', '🏋️', //
  '🌍', '🔬', '🧮', '📐', '🎬', '📷', '🧵', '🍳', '🏠', '💡',
];

// ---------------------------------------------------------------------------
// Profile

const kDefaultFocusMinutes = 25;
const kDefaultShortBreakMinutes = 5;
const kDefaultLongBreakMinutes = 15;
const kMinFocusMinutes = 5;
const kMaxFocusMinutes = 90;
const kMinBreakMinutes = 1;
const kMaxBreakMinutes = 30;

/// A long break comes after this many completed focus sessions.
const kLongBreakEvery = 4;

const kDefaultDailyGoal = 4;
const kMinDailyGoal = 1;
const kMaxDailyGoal = 16;

/// Durations, daily goal, auto-start and alerts. A document (not KvStore)
/// so it is part of backups.
@immutable
class FocusProfile {
  const FocusProfile({
    this.focusMinutes = kDefaultFocusMinutes,
    this.shortBreakMinutes = kDefaultShortBreakMinutes,
    this.longBreakMinutes = kDefaultLongBreakMinutes,
    this.dailyGoal = kDefaultDailyGoal,
    this.autoStartBreaks = true,
    this.autoStartFocus = false,
    this.alerts = true,
  });

  /// Custom lengths (premium; the defaults apply without it).
  final int focusMinutes;
  final int shortBreakMinutes;
  final int longBreakMinutes;

  /// Completed focus sessions a day.
  final int dailyGoal;

  /// A break starts by itself when a focus session ends.
  final bool autoStartBreaks;

  /// The next focus session starts by itself when a break ends (only while
  /// the app is open: focus time never piles up unattended).
  final bool autoStartFocus;

  /// A notification when a session or break ends.
  final bool alerts;

  bool get hasCustomDurations =>
      focusMinutes != kDefaultFocusMinutes ||
      shortBreakMinutes != kDefaultShortBreakMinutes ||
      longBreakMinutes != kDefaultLongBreakMinutes;

  FocusProfile copyWith({
    int? focusMinutes,
    int? shortBreakMinutes,
    int? longBreakMinutes,
    int? dailyGoal,
    bool? autoStartBreaks,
    bool? autoStartFocus,
    bool? alerts,
  }) => FocusProfile(
    focusMinutes: focusMinutes ?? this.focusMinutes,
    shortBreakMinutes: shortBreakMinutes ?? this.shortBreakMinutes,
    longBreakMinutes: longBreakMinutes ?? this.longBreakMinutes,
    dailyGoal: dailyGoal ?? this.dailyGoal,
    autoStartBreaks: autoStartBreaks ?? this.autoStartBreaks,
    autoStartFocus: autoStartFocus ?? this.autoStartFocus,
    alerts: alerts ?? this.alerts,
  );

  Map<String, Object?> toMap() => {
    'focusMinutes': focusMinutes,
    'shortBreakMinutes': shortBreakMinutes,
    'longBreakMinutes': longBreakMinutes,
    'dailyGoal': dailyGoal,
    'autoStartBreaks': autoStartBreaks,
    'autoStartFocus': autoStartFocus,
    'alerts': alerts,
  };

  static FocusProfile fromMap(String _, Map<String, Object?> m) {
    int read(String key, int fallback, int min, int max) =>
        ((m[key] as num?)?.toInt() ?? fallback).clamp(min, max);
    return FocusProfile(
      focusMinutes: read(
        'focusMinutes',
        kDefaultFocusMinutes,
        kMinFocusMinutes,
        kMaxFocusMinutes,
      ),
      shortBreakMinutes: read(
        'shortBreakMinutes',
        kDefaultShortBreakMinutes,
        kMinBreakMinutes,
        kMaxBreakMinutes,
      ),
      longBreakMinutes: read(
        'longBreakMinutes',
        kDefaultLongBreakMinutes,
        kMinBreakMinutes,
        kMaxBreakMinutes,
      ),
      dailyGoal: read(
        'dailyGoal',
        kDefaultDailyGoal,
        kMinDailyGoal,
        kMaxDailyGoal,
      ),
      autoStartBreaks: m['autoStartBreaks'] != false,
      autoStartFocus: m['autoStartFocus'] == true,
      alerts: m['alerts'] != false,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is FocusProfile &&
      other.focusMinutes == focusMinutes &&
      other.shortBreakMinutes == shortBreakMinutes &&
      other.longBreakMinutes == longBreakMinutes &&
      other.dailyGoal == dailyGoal &&
      other.autoStartBreaks == autoStartBreaks &&
      other.autoStartFocus == autoStartFocus &&
      other.alerts == alerts;

  @override
  int get hashCode => Object.hash(
    focusMinutes,
    shortBreakMinutes,
    longBreakMinutes,
    dailyGoal,
    autoStartBreaks,
    autoStartFocus,
    alerts,
  );
}

/// Remote config defaults (`focus.*`): free custom labels, free stats days
/// (7 = the week) and whether "best hours" is free.
const kDefaultFreeCustomLabels = 2;
const kDefaultFreeHistoryDays = 7;
const kDefaultFreeBestHours = false;

// ---------------------------------------------------------------------------
// Days and streaks

/// The sessions that count for one calendar day.
@immutable
class FocusDay {
  FocusDay(this.day, Iterable<FocusSession> sessions)
    : sessions = List.unmodifiable(
        [...sessions]..sort((a, b) => a.start.compareTo(b.start)),
      );

  final DateTime day;
  final List<FocusSession> sessions;

  String get key => Dates.dayKey(day);

  /// Completed sessions (the daily goal counts these).
  int get completed => sessions.where((s) => s.completed).length;

  /// All focused time, sessions stopped early included.
  Duration get focused =>
      sessions.fold(Duration.zero, (sum, s) => sum + s.duration);

  bool metGoal(int goal) => completed >= goal;
}

/// Sessions grouped by the day they started (day key → day).
Map<String, FocusDay> groupByDay(Iterable<FocusSession> sessions) {
  final byKey = <String, List<FocusSession>>{};
  for (final s in sessions) {
    (byKey[s.dayKey] ??= []).add(s);
  }
  return {
    for (final MapEntry(:key, :value) in byKey.entries)
      key: FocusDay(Dates.parseDayKey(key), value),
  };
}

/// Days in a row that met the goal, ending today — or yesterday while today
/// is still in progress. Walks calendar days, so DST weekends are fine.
int goalStreak(Map<String, FocusDay> days, DateTime today, int goal) {
  bool met(DateTime d) => days[Dates.dayKey(d)]?.metGoal(goal) ?? false;
  var day = Dates.dateOnly(today);
  if (!met(day)) day = Dates.addDays(day, -1);
  var streak = 0;
  while (met(day)) {
    streak++;
    day = Dates.addDays(day, -1);
  }
  return streak;
}

/// The longest run of days that met the goal.
int longestGoalStreak(Map<String, FocusDay> days, int goal) {
  final keys = [
    for (final d in days.values)
      if (d.metGoal(goal)) d.key,
  ]..sort();
  var best = 0;
  var run = 0;
  DateTime? previous;
  for (final key in keys) {
    final day = Dates.parseDayKey(key);
    run = previous != null && Dates.daysBetween(previous, day) == 1
        ? run + 1
        : 1;
    best = math.max(best, run);
    previous = day;
  }
  return best;
}

// ---------------------------------------------------------------------------
// Stats

/// Stats ranges; free users see the ones up to `focus.freeHistoryDays`.
enum StatsRange {
  week(7),
  month(30),
  quarter(90);

  const StatsRange(this.days);

  /// Calendar days including today.
  final int days;

  /// Days per bar in the sessions chart.
  int get bucketDays => this == quarter ? 7 : 1;

  DateTime since(DateTime today) =>
      Dates.addDays(Dates.dateOnly(today), -(days - 1));
}

bool isRangeUnlocked(
  StatsRange range, {
  required int freeDays,
  required bool premium,
}) => premium || range.days <= freeDays;

@immutable
class FocusStats {
  const FocusStats({
    required this.days,
    required this.activeDays,
    required this.focused,
    required this.sessions,
    required this.goalMet,
  });

  /// Calendar days the range covers (not before the first session).
  final int days;

  /// Days with any focus.
  final int activeDays;

  /// All focused time.
  final Duration focused;

  /// Completed sessions.
  final int sessions;

  /// Days that met the goal.
  final int goalMet;

  /// Focus per calendar day of the range.
  Duration get dailyAverage =>
      days == 0 ? Duration.zero : Duration(seconds: focused.inSeconds ~/ days);
}

/// Stats from [from] through [to] (calendar days, inclusive). Days before
/// [firstDay] (the first session ever) don't drag the average down.
FocusStats statsFor(
  Map<String, FocusDay> days, {
  required DateTime from,
  required DateTime to,
  required int goal,
  DateTime? firstDay,
}) {
  var start = Dates.dateOnly(from);
  final end = Dates.dateOnly(to);
  if (firstDay != null && Dates.dateOnly(firstDay).isAfter(start)) {
    start = Dates.dateOnly(firstDay);
  }
  var span = 0;
  var active = 0;
  var focused = Duration.zero;
  var sessions = 0;
  var met = 0;
  for (var d = start; !d.isAfter(end); d = Dates.addDays(d, 1)) {
    span++;
    final day = days[Dates.dayKey(d)];
    if (day == null) continue;
    if (day.focused > Duration.zero) active++;
    focused += day.focused;
    sessions += day.completed;
    if (day.metGoal(goal)) met++;
  }
  return FocusStats(
    days: span,
    activeDays: active,
    focused: focused,
    sessions: sessions,
    goalMet: met,
  );
}

/// Completed sessions per day, averaged over buckets of [bucketDays]
/// calendar days from [from] through [to] (a partial last bucket averages
/// over its own days).
List<({DateTime start, double sessions, Duration focused})> dayBuckets(
  Map<String, FocusDay> days, {
  required DateTime from,
  required DateTime to,
  int bucketDays = 1,
}) {
  final out = <({DateTime start, double sessions, Duration focused})>[];
  final last = Dates.dateOnly(to);
  var start = Dates.dateOnly(from);
  while (!start.isAfter(last)) {
    var n = 0;
    var count = 0;
    var focused = Duration.zero;
    var day = start;
    for (var i = 0; i < bucketDays && !day.isAfter(last); i++) {
      final d = days[Dates.dayKey(day)];
      count += d?.completed ?? 0;
      focused += d?.focused ?? Duration.zero;
      n++;
      day = Dates.addDays(day, 1);
    }
    out.add((
      start: start,
      sessions: count / n,
      focused: Duration(seconds: focused.inSeconds ~/ n),
    ));
    start = day;
  }
  return out;
}

/// Focus time and session count for one label.
@immutable
class LabelTotal {
  const LabelTotal(this.labelId, this.focused, this.count);

  /// Null: no label.
  final String? labelId;
  final Duration focused;
  final int count;

  @override
  bool operator ==(Object other) =>
      other is LabelTotal &&
      other.labelId == labelId &&
      other.focused == focused &&
      other.count == count;

  @override
  int get hashCode => Object.hash(labelId, focused, count);

  @override
  String toString() => 'LabelTotal($labelId, ${focused.inMinutes} min, $count)';
}

/// Focus time per label, most first. Labels not in [known] (deleted custom
/// labels) count as no label.
List<LabelTotal> labelTotals(
  Iterable<FocusSession> sessions, {
  Set<String>? known,
}) {
  final time = <String?, Duration>{};
  final count = <String?, int>{};
  for (final s in sessions) {
    final id = known == null || known.contains(s.labelId) ? s.labelId : null;
    time[id] = (time[id] ?? Duration.zero) + s.duration;
    count[id] = (count[id] ?? 0) + 1;
  }
  return [
    for (final MapEntry(:key, :value) in time.entries)
      LabelTotal(key, value, count[key]!),
  ]..sort((a, b) {
    final byTime = b.focused.compareTo(a.focused);
    if (byTime != 0) return byTime;
    // Ties: labels before "no label", then by id (stable).
    if (a.labelId == null) return 1;
    if (b.labelId == null) return -1;
    return a.labelId!.compareTo(b.labelId!);
  });
}

/// Sessions that started on or after [since] (a calendar day).
List<FocusSession> sessionsSince(
  Iterable<FocusSession> sessions,
  DateTime since,
) {
  final from = Dates.dayKey(since);
  return [
    for (final s in sessions)
      if (s.dayKey.compareTo(from) >= 0) s,
  ];
}

/// Focus time per hour of the day (index 0 = 00:00–01:00, local time). A
/// session's focus is spread evenly over its wall-clock span, so a session
/// from 23:50 to 00:15 puts 10 minutes into hour 23 and 15 into hour 0.
/// Hour boundaries are rebuilt from date components (daylight saving).
List<Duration> hourTotals(Iterable<FocusSession> sessions) {
  final seconds = List<double>.filled(24, 0);
  for (final s in sessions) {
    final span = s.end.difference(s.start).inMilliseconds;
    if (span <= 0) {
      seconds[s.start.hour] += s.seconds;
      continue;
    }
    var at = s.start;
    while (at.isBefore(s.end)) {
      var next = DateTime(at.year, at.month, at.day, at.hour + 1);
      if (!next.isAfter(at)) next = at.add(const Duration(hours: 1));
      if (next.isAfter(s.end)) next = s.end;
      final part = next.difference(at).inMilliseconds / span;
      seconds[at.hour] += s.seconds * part;
      at = next;
    }
  }
  return [for (final v in seconds) Duration(seconds: v.round())];
}

/// The start hour of the [width]-hour window (wrapping past midnight) with
/// the most focus; on a tie, the window whose first hour has more (so it
/// starts where the focus does). Null without any focus.
int? bestHours(List<Duration> hours, {int width = 2}) {
  int? best;
  var bestSeconds = 0;
  var bestFirst = 0;
  for (var h = 0; h < 24; h++) {
    var sum = 0;
    for (var i = 0; i < width; i++) {
      sum += hours[(h + i) % 24].inSeconds;
    }
    final first = hours[h].inSeconds;
    if (sum > bestSeconds || (sum == bestSeconds && first > bestFirst)) {
      bestSeconds = sum;
      bestFirst = first;
      best = sum == 0 ? null : h;
    }
  }
  return best;
}
