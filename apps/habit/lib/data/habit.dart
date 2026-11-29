import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    required this.createdAt,
    this.weekdays = const [],
    this.goal = 1,
    this.reminderMinutes,
    this.archived = false,
    this.order = 0,
  });

  final String id;
  final String name;
  final String emoji;

  /// ARGB color value.
  final int color;

  /// ISO weekdays (1 = Monday … 7 = Sunday). Empty means every day.
  final List<int> weekdays;

  /// Check-ins needed per day (1 = simple yes/no habit).
  final int goal;

  /// Reminder time as minutes after midnight, or null for no reminder.
  final int? reminderMinutes;
  final DateTime createdAt;
  final bool archived;
  final int order;

  bool get everyDay => weekdays.isEmpty || weekdays.length == 7;

  bool isScheduledOn(DateTime day) =>
      everyDay || weekdays.contains(day.weekday);

  Habit copyWith({
    String? name,
    String? emoji,
    int? color,
    List<int>? weekdays,
    int? goal,
    int? Function()? reminderMinutes,
    bool? archived,
    int? order,
  }) => Habit(
    id: id,
    name: name ?? this.name,
    emoji: emoji ?? this.emoji,
    color: color ?? this.color,
    weekdays: weekdays ?? this.weekdays,
    goal: goal ?? this.goal,
    reminderMinutes: reminderMinutes != null
        ? reminderMinutes()
        : this.reminderMinutes,
    createdAt: createdAt,
    archived: archived ?? this.archived,
    order: order ?? this.order,
  );

  Map<String, Object?> toMap() => {
    'name': name,
    'emoji': emoji,
    'color': color,
    'weekdays': weekdays,
    'goal': goal,
    'reminder': reminderMinutes,
    'createdAt': createdAt.millisecondsSinceEpoch,
    'archived': archived,
    'order': order,
  };

  static Habit fromMap(String id, Map<String, Object?> m) => Habit(
    id: id,
    name: m['name'] as String? ?? '',
    emoji: m['emoji'] as String? ?? '✅',
    color: (m['color'] as num?)?.toInt() ?? 0xFF7C5CFF,
    weekdays: [
      for (final d in (m['weekdays'] as List? ?? const []))
        if (d is num && d >= 1 && d <= 7) d.toInt(),
    ],
    goal: ((m['goal'] as num?)?.toInt() ?? 1).clamp(1, 99),
    reminderMinutes: (m['reminder'] as num?)?.toInt(),
    createdAt: DateTime.fromMillisecondsSinceEpoch(
      (m['createdAt'] as num?)?.toInt() ?? 0,
    ),
    archived: m['archived'] == true,
    order: (m['order'] as num?)?.toInt() ?? 0,
  );
}

/// Check-in counts: habitId → dayKey (yyyyMMdd) → count.
typedef HabitLogs = Map<String, Map<String, int>>;

@immutable
class HabitStats {
  const HabitStats({
    required this.currentStreak,
    required this.bestStreak,
    required this.totalCompletions,
    required this.rate30,
    required this.todayCount,
  });

  final int currentStreak;
  final int bestStreak;
  final int totalCompletions;

  /// 0..1 share of scheduled days completed in the last 30 days.
  final double rate30;
  final int todayCount;

  static const empty = HabitStats(
    currentStreak: 0,
    bestStreak: 0,
    totalCompletions: 0,
    rate30: 0,
    todayCount: 0,
  );
}

/// Pure streak math (fully unit tested).
///
/// Rules:
/// * a day counts as done when its count reaches the habit's goal,
/// * days the habit is not scheduled on never break a streak,
/// * today not being done yet does not break the streak (the day is not
///   over), it just does not add to it.
HabitStats computeStats(Habit habit, Map<String, int> counts, DateTime now) {
  final today = Dates.today(now);
  bool done(DateTime d) => (counts[Dates.dayKey(d)] ?? 0) >= habit.goal;

  var start = Dates.dateOnly(habit.createdAt);
  for (final key in counts.keys) {
    final d = Dates.parseDayKey(key);
    if (d.isBefore(start)) start = d;
  }
  if (start.isAfter(today)) start = today;

  var current = 0;
  for (var d = today; !d.isBefore(start); d = Dates.addDays(d, -1)) {
    if (!habit.isScheduledOn(d) && !done(d)) continue;
    if (done(d)) {
      current++;
    } else if (!Dates.isSameDay(d, today)) {
      break;
    }
  }

  var best = 0;
  var run = 0;
  var total = 0;
  for (var d = start; !d.isAfter(today); d = Dates.addDays(d, 1)) {
    if (done(d)) {
      run++;
      total++;
      if (run > best) best = run;
    } else if (habit.isScheduledOn(d) && !Dates.isSameDay(d, today)) {
      run = 0;
    }
  }

  var scheduled = 0;
  var completed = 0;
  final windowStart = Dates.addDays(today, -29);
  final from = start.isAfter(windowStart) ? start : windowStart;
  for (var d = from; !d.isAfter(today); d = Dates.addDays(d, 1)) {
    final isToday = Dates.isSameDay(d, today);
    if (done(d)) {
      scheduled++;
      completed++;
    } else if (habit.isScheduledOn(d) && !isToday) {
      scheduled++;
    }
  }

  return HabitStats(
    currentStreak: current,
    bestStreak: best,
    totalCompletions: total,
    rate30: scheduled == 0 ? 0 : completed / scheduled,
    todayCount: counts[Dates.dayKey(today)] ?? 0,
  );
}

/// Streak lengths that trigger a celebration.
const kMilestones = [3, 7, 14, 21, 30, 50, 75, 100, 150, 200, 365];
