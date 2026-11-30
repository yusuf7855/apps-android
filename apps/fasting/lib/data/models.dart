import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';

/// A fasting schedule: [fastHours] of fasting per cycle, the rest of the
/// day is the eating window.
@immutable
class FastingPlan {
  const FastingPlan(this.id, this.fastHours);

  /// Stable id stored in documents and analytics, e.g. `16:8` or `custom`.
  final String id;
  final int fastHours;

  bool get isCustom => id == kCustomPlanId;

  Duration get target => Duration(hours: fastHours);

  /// Eating window between two fasts; `null` for fasts of a day or longer
  /// (there is no daily rhythm to suggest then).
  Duration? get eatingWindow =>
      fastHours >= 24 ? null : Duration(hours: 24 - fastHours);

  /// `16:8` for presets, `36h` for custom plans.
  String get label => isCustom ? '${fastHours}h' : id;

  @override
  bool operator ==(Object other) =>
      other is FastingPlan && other.id == id && other.fastHours == fastHours;

  @override
  int get hashCode => Object.hash(id, fastHours);
}

const kCustomPlanId = 'custom';
const kDefaultPlanId = '16:8';
const kMinCustomHours = 12;
const kMaxCustomHours = 48;

const kPresetPlans = <FastingPlan>[
  FastingPlan('13:11', 13),
  FastingPlan('14:10', 14),
  FastingPlan('16:8', 16),
  FastingPlan('18:6', 18),
  FastingPlan('20:4', 20),
  FastingPlan('23:1', 23),
];

/// Plans free users can pick (remote config `fasting.freePlans`).
const kDefaultFreePlans = <String>['13:11', '14:10', '16:8'];

FastingPlan planFor(String id, {int customHours = 16}) {
  if (id == kCustomPlanId) {
    return FastingPlan(
      kCustomPlanId,
      customHours.clamp(kMinCustomHours, kMaxCustomHours),
    );
  }
  return kPresetPlans.where((p) => p.id == id).firstOrNull ??
      kPresetPlans.firstWhere((p) => p.id == kDefaultPlanId);
}

/// One fast. A running fast has no [end].
///
/// Durations are real elapsed time (`DateTime.difference` works on
/// instants), so a 16-hour goal means 16 hours even on the night the clocks
/// change. Calendar attribution (streaks, charts) goes through [Dates].
@immutable
class Fast {
  const Fast({
    required this.id,
    required this.start,
    required this.targetMinutes,
    required this.plan,
    this.end,
  });

  final String id;
  final DateTime start;
  final DateTime? end;
  final int targetMinutes;

  /// Plan id at the time of the fast (analytics / history label).
  final String plan;

  bool get isRunning => end == null;

  Duration get target => Duration(minutes: targetMinutes);

  /// When the goal is reached (absolute time).
  DateTime get targetEnd => start.add(target);

  DateTime get halfway => start.add(target ~/ 2);

  /// Time fasted so far (running) or in total (ended). Never negative.
  Duration elapsed([DateTime? now]) {
    final e = (end ?? now ?? DateTime.now()).difference(start);
    return e.isNegative ? Duration.zero : e;
  }

  double progress([DateTime? now]) =>
      target.inSeconds <= 0 ? 1 : elapsed(now).inSeconds / target.inSeconds;

  bool reachedGoal([DateTime? now]) => elapsed(now) >= target;

  /// Ended and lasted at least [target].
  bool get completed => end != null && reachedGoal();

  /// The calendar day a fast counts for: the day it ended.
  String? get dayKey => end == null ? null : Dates.dayKey(end!);

  Fast copyWith({
    DateTime? start,
    DateTime? end,
    int? targetMinutes,
    String? plan,
  }) => Fast(
    id: id,
    start: start ?? this.start,
    end: end ?? this.end,
    targetMinutes: targetMinutes ?? this.targetMinutes,
    plan: plan ?? this.plan,
  );

  Fast withEnd(DateTime? value) => Fast(
    id: id,
    start: start,
    end: value,
    targetMinutes: targetMinutes,
    plan: plan,
  );

  Map<String, Object?> toMap() => {
    'start': start.millisecondsSinceEpoch,
    'end': end?.millisecondsSinceEpoch,
    'targetMinutes': targetMinutes,
    'plan': plan,
    'day': dayKey,
  };

  static Fast fromMap(String id, Map<String, Object?> m) {
    final end = (m['end'] as num?)?.toInt();
    return Fast(
      id: id,
      start: DateTime.fromMillisecondsSinceEpoch(
        (m['start'] as num?)?.toInt() ?? 0,
      ),
      end: end == null ? null : DateTime.fromMillisecondsSinceEpoch(end),
      targetMinutes: ((m['targetMinutes'] as num?)?.toInt() ?? 16 * 60).clamp(
        60,
        kMaxCustomHours * 60,
      ),
      plan: m['plan'] as String? ?? kDefaultPlanId,
    );
  }
}

/// Plan and notification preferences. A document (not KvStore) so it is
/// part of backups.
@immutable
class FastingProfile {
  const FastingProfile({
    this.planId = kDefaultPlanId,
    this.customHours = 16,
    this.notifyComplete = true,
    this.notifyHalfway = false,
    this.notifyStart = true,
  });

  final String planId;
  final int customHours;
  final bool notifyComplete;
  final bool notifyHalfway;

  /// Reminder when the eating window after the last fast closes.
  final bool notifyStart;

  FastingPlan get plan => planFor(planId, customHours: customHours);

  FastingProfile copyWith({
    String? planId,
    int? customHours,
    bool? notifyComplete,
    bool? notifyHalfway,
    bool? notifyStart,
  }) => FastingProfile(
    planId: planId ?? this.planId,
    customHours: customHours ?? this.customHours,
    notifyComplete: notifyComplete ?? this.notifyComplete,
    notifyHalfway: notifyHalfway ?? this.notifyHalfway,
    notifyStart: notifyStart ?? this.notifyStart,
  );

  Map<String, Object?> toMap() => {
    'planId': planId,
    'customHours': customHours,
    'notifyComplete': notifyComplete,
    'notifyHalfway': notifyHalfway,
    'notifyStart': notifyStart,
  };

  static FastingProfile fromMap(String _, Map<String, Object?> m) {
    final id = m['planId'];
    return FastingProfile(
      planId: id is String && (id == kCustomPlanId || _isPreset(id))
          ? id
          : kDefaultPlanId,
      customHours: ((m['customHours'] as num?)?.toInt() ?? 16).clamp(
        kMinCustomHours,
        kMaxCustomHours,
      ),
      notifyComplete: m['notifyComplete'] != false,
      notifyHalfway: m['notifyHalfway'] == true,
      notifyStart: m['notifyStart'] != false,
    );
  }

  static bool _isPreset(String id) => kPresetPlans.any((p) => p.id == id);
}

/// When the next fast should start after [last] ended, following [plan];
/// `null` without a finished fast or for plans without an eating window.
DateTime? nextFastStart(Fast? last, FastingPlan plan) {
  final end = last?.end;
  final window = plan.eatingWindow;
  if (end == null || window == null) return null;
  return end.add(window);
}

/// Consecutive calendar days with a completed fast, ending today — or
/// yesterday while today's fast is still to come.
int fastingStreak(Iterable<Fast> fasts, DateTime today) {
  final days = {
    for (final f in fasts)
      if (f.completed) f.dayKey!,
  };
  var day = Dates.dateOnly(today);
  if (!days.contains(Dates.dayKey(day))) day = Dates.addDays(day, -1);
  var streak = 0;
  while (days.contains(Dates.dayKey(day))) {
    streak++;
    day = Dates.addDays(day, -1);
  }
  return streak;
}

/// Stats screen ranges; free users see [week].
enum StatsRange {
  week(7),
  month(30),
  quarter(90),
  all(null);

  const StatsRange(this.days);

  /// Number of calendar days including today; `null` = everything.
  final int? days;

  /// First day of the range (inclusive), `null` for [all].
  DateTime? since(DateTime today) =>
      days == null ? null : Dates.addDays(Dates.dateOnly(today), -(days! - 1));
}

@immutable
class FastStats {
  const FastStats({
    required this.count,
    required this.completed,
    required this.longest,
    required this.average,
  });

  static const empty = FastStats(
    count: 0,
    completed: 0,
    longest: Duration.zero,
    average: Duration.zero,
  );

  final int count;
  final int completed;
  final Duration longest;
  final Duration average;

  /// Share of fasts that reached their goal (0–1).
  double get successRate => count == 0 ? 0 : completed / count;
}

/// Stats over finished fasts that ended on or after [since] (all when null).
FastStats statsFor(Iterable<Fast> fasts, {DateTime? since}) {
  final from = since == null ? null : Dates.dayKey(since);
  final ended = [
    for (final f in fasts)
      if (!f.isRunning && (from == null || f.dayKey!.compareTo(from) >= 0)) f,
  ];
  if (ended.isEmpty) return FastStats.empty;
  var total = Duration.zero;
  var longest = Duration.zero;
  for (final f in ended) {
    final d = f.elapsed();
    total += d;
    if (d > longest) longest = d;
  }
  return FastStats(
    count: ended.length,
    completed: ended.where((f) => f.completed).length,
    longest: longest,
    average: Duration(seconds: total.inSeconds ~/ ended.length),
  );
}

/// Longest finished fast per day key (the chart shows one bar per day).
Map<String, Duration> longestPerDay(Iterable<Fast> fasts) {
  final out = <String, Duration>{};
  for (final f in fasts) {
    final key = f.dayKey;
    if (key == null) continue;
    final d = f.elapsed();
    if (d > (out[key] ?? Duration.zero)) out[key] = d;
  }
  return out;
}

/// Whether [candidate] overlaps another fast (a running fast lasts until
/// [now]). Fasts that only touch end-to-start do not overlap.
bool overlapsOther(Fast candidate, Iterable<Fast> fasts, DateTime now) {
  final start = candidate.start;
  final end = candidate.end ?? now;
  for (final f in fasts) {
    if (f.id == candidate.id) continue;
    if (start.isBefore(f.end ?? now) && f.start.isBefore(end)) return true;
  }
  return false;
}

/// Gentle, descriptive stages shown while fasting. Informational only —
/// no health claims (store policy).
enum FastingStage {
  digesting(0, 4, '🍽️'),
  settling(4, 12, '🌙'),
  fasting(12, 16, '✨'),
  deep(16, 24, '🔥'),
  extended(24, null, '🌄');

  const FastingStage(this.fromHours, this.toHours, this.emoji);

  final int fromHours;
  final int? toHours;
  final String emoji;

  static FastingStage at(Duration elapsed) {
    final hours = elapsed.inMinutes / 60;
    return FastingStage.values.lastWhere((s) => hours >= s.fromHours);
  }
}

/// `13:05:09`; hours keep counting past 24.
String formatClock(Duration d) {
  final s = d.isNegative ? 0 : d.inSeconds;
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(s ~/ 3600)}:${two(s % 3600 ~/ 60)}:${two(s % 60)}';
}
