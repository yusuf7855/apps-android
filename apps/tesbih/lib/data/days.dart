import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';

/// Every dhikr counted on one calendar day (dhikr id → count). A tap
/// counts for the day it happened on, so a round that runs past midnight
/// is split between the two days.
@immutable
class DayTotal {
  DayTotal(DateTime day, Map<String, int> counts)
    : day = Dates.dateOnly(day),
      counts = Map.unmodifiable({
        for (final e in counts.entries)
          if (e.value > 0) e.key: e.value,
      });

  final DateTime day;
  final Map<String, int> counts;

  String get key => Dates.dayKey(day);

  int get total => counts.values.fold(0, (a, b) => a + b);

  bool get isEmpty => total == 0;

  /// This day with [delta] added (undos subtract; no count goes below 0).
  DayTotal plus(Map<String, int> delta) => DayTotal(day, {
    ...counts,
    for (final e in delta.entries)
      e.key: math.max(0, (counts[e.key] ?? 0) + e.value),
  });

  Map<String, Object?> toMap() => {
    'day': key,
    'counts': counts,
    'total': total,
  };

  static DayTotal fromMap(String id, Map<String, Object?> m) {
    final key = m['day'] as String? ?? id;
    final raw = m['counts'];
    return DayTotal(
      RegExp(r'^\d{8}$').hasMatch(key) ? Dates.parseDayKey(key) : DateTime(0),
      {
        if (raw is Map)
          for (final e in raw.entries)
            if (e.value is num) '${e.key}': (e.value as num).toInt(),
      },
    );
  }

  @override
  bool operator ==(Object other) =>
      other is DayTotal && other.day == day && mapEquals(other.counts, counts);

  @override
  int get hashCode => Object.hash(
    day,
    Object.hashAllUnordered([
      for (final e in counts.entries) Object.hash(e.key, e.value),
    ]),
  );

  @override
  String toString() => 'DayTotal($key, $counts)';
}

/// Taps not yet written, per day key and dhikr (undos are negative).
typedef DayDeltas = Map<String, Map<String, int>>;

/// Adds [deltas] to [days] (day key → total), creating days as needed.
Map<String, DayTotal> applyDeltas(
  Map<String, DayTotal> days,
  DayDeltas deltas,
) {
  final out = {...days};
  for (final MapEntry(key: key, value: delta) in deltas.entries) {
    out[key] = (out[key] ?? DayTotal(Dates.parseDayKey(key), const {})).plus(
      delta,
    );
  }
  return out;
}

// ---------------------------------------------------------------------------
// Streaks

bool _active(Map<String, DayTotal> days, DateTime d) =>
    (days[Dates.dayKey(d)]?.total ?? 0) > 0;

/// Days in a row with any dhikr, ending today — or yesterday while today
/// is still empty. Walks calendar days, so DST weekends are fine.
int dayStreak(Map<String, DayTotal> days, DateTime today) {
  var day = Dates.dateOnly(today);
  if (!_active(days, day)) day = Dates.addDays(day, -1);
  var streak = 0;
  while (_active(days, day)) {
    streak++;
    day = Dates.addDays(day, -1);
  }
  return streak;
}

/// The longest run of days with any dhikr.
int longestStreak(Map<String, DayTotal> days) {
  final keys = [
    for (final d in days.values)
      if (d.total > 0) d.key,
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

int lifetimeTotal(Map<String, DayTotal> days) =>
    days.values.fold(0, (sum, d) => sum + d.total);

// ---------------------------------------------------------------------------
// Stats

/// Stats ranges; free users see the ones within `tesbih.freeHistoryDays`.
enum StatsRange {
  week(7),
  month(30);

  const StatsRange(this.days);

  /// Calendar days including today.
  final int days;

  DateTime since(DateTime today) =>
      Dates.addDays(Dates.dateOnly(today), -(days - 1));
}

/// Days of history (charts, lists) free users see (remote config
/// `tesbih.freeHistoryDays`).
const kDefaultFreeHistoryDays = 7;

bool isRangeUnlocked(
  StatsRange range, {
  required int freeDays,
  required bool premium,
}) => premium || range.days <= freeDays;

/// A day can be looked at in the history when it is within [freeDays]
/// (today counted) or with premium.
bool isDayUnlocked(
  DateTime day,
  DateTime today, {
  required int freeDays,
  required bool premium,
}) => premium || Dates.daysBetween(day, today) < freeDays;

@immutable
class RangeStats {
  const RangeStats({
    required this.days,
    required this.total,
    required this.activeDays,
    required this.best,
    required this.goalDays,
  });

  /// Calendar days in the range.
  final int days;
  final int total;

  /// Days with any dhikr.
  final int activeDays;

  /// The busiest day (null when the range is empty).
  final DayTotal? best;

  /// Days that reached the daily goal.
  final int goalDays;

  /// Per calendar day of the range.
  int get dailyAverage => days == 0 ? 0 : (total / days).round();
}

RangeStats statsFor(
  Map<String, DayTotal> days, {
  required DateTime from,
  required DateTime to,
  required int goal,
}) {
  var span = 0;
  var total = 0;
  var active = 0;
  var met = 0;
  DayTotal? best;
  for (
    var d = Dates.dateOnly(from);
    !d.isAfter(Dates.dateOnly(to));
    d = Dates.addDays(d, 1)
  ) {
    span++;
    final day = days[Dates.dayKey(d)];
    if (day == null || day.isEmpty) continue;
    total += day.total;
    active++;
    if (day.total >= goal) met++;
    if (best == null || day.total > best.total) best = day;
  }
  return RangeStats(
    days: span,
    total: total,
    activeDays: active,
    best: best,
    goalDays: met,
  );
}

/// One total per calendar day from [from] through [to] (oldest first).
List<({DateTime day, int total})> dailySeries(
  Map<String, DayTotal> days, {
  required DateTime from,
  required DateTime to,
}) => [
  for (
    var d = Dates.dateOnly(from);
    !d.isAfter(Dates.dateOnly(to));
    d = Dates.addDays(d, 1)
  )
    (day: d, total: days[Dates.dayKey(d)]?.total ?? 0),
];

/// Counts per dhikr from [from] through [to], most first (ties by id).
/// Ids not in [known] (deleted custom dhikr) are added up as [otherId].
List<({String id, int count})> dhikrTotals(
  Map<String, DayTotal> days, {
  required DateTime from,
  required DateTime to,
  Set<String>? known,
}) {
  final fromKey = Dates.dayKey(from);
  final toKey = Dates.dayKey(to);
  final sums = <String, int>{};
  for (final d in days.values) {
    if (d.key.compareTo(fromKey) < 0 || d.key.compareTo(toKey) > 0) continue;
    for (final e in d.counts.entries) {
      final id = known == null || known.contains(e.key) ? e.key : otherId;
      sums[id] = (sums[id] ?? 0) + e.value;
    }
  }
  return [
    for (final e in sums.entries)
      if (e.value > 0) (id: e.key, count: e.value),
  ]..sort((a, b) {
    final byCount = b.count.compareTo(a.count);
    if (byCount != 0) return byCount;
    if (a.id == otherId) return 1;
    if (b.id == otherId) return -1;
    return a.id.compareTo(b.id);
  });
}

/// Counts of deleted custom dhikr in [dhikrTotals].
const otherId = '_other';

/// Days with any dhikr, newest first (for the history list).
List<DayTotal> historyDays(Map<String, DayTotal> days) => [
  for (final d in days.values)
    if (d.total > 0) d,
]..sort((a, b) => b.key.compareTo(a.key));
