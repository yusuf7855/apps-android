import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/habit.dart';
import '../data/habit_repository.dart';

final habitRepositoryProvider = Provider<HabitRepository>(
  (ref) => HabitRepository(ref.watch(localDbProvider)),
);

/// All habits (including archived), ordered.
final allHabitsProvider = StreamProvider<List<Habit>>(
  (ref) => ref.watch(habitRepositoryProvider).watchHabits(),
);

final activeHabitsProvider = Provider<List<Habit>>(
  (ref) => [
    for (final h in ref.watch(allHabitsProvider).value ?? const <Habit>[])
      if (!h.archived) h,
  ],
);

final archivedHabitsProvider = Provider<List<Habit>>(
  (ref) => [
    for (final h in ref.watch(allHabitsProvider).value ?? const <Habit>[])
      if (h.archived) h,
  ],
);

final habitLogsProvider = StreamProvider<HabitLogs>(
  (ref) => ref.watch(habitRepositoryProvider).watchLogs(),
);

/// Day selected in the Today screen's week strip (today by default).
final selectedDayProvider = NotifierProvider<SelectedDayNotifier, DateTime>(
  SelectedDayNotifier.new,
);

class SelectedDayNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => ref.watch(todayProvider);

  void select(DateTime day) => state = Dates.dateOnly(day);
}

final habitStatsProvider = Provider.family<HabitStats, String>((ref, id) {
  final habits = ref.watch(allHabitsProvider).value ?? const <Habit>[];
  final habit = habits.where((h) => h.id == id).firstOrNull;
  if (habit == null) return HabitStats.empty;
  final logs = ref.watch(habitLogsProvider).value ?? const {};
  ref.watch(todayProvider);
  return computeStats(habit, logs[id] ?? const {}, DateTime.now());
});

typedef DayProgress = ({int done, int total});

/// Completion of scheduled habits on [day].
final dayProgressProvider = Provider.family<DayProgress, DateTime>((ref, day) {
  final habits = ref.watch(activeHabitsProvider);
  final logs = ref.watch(habitLogsProvider).value ?? const {};
  final key = Dates.dayKey(day);
  var done = 0;
  var total = 0;
  for (final h in habits) {
    if (Dates.dateOnly(h.createdAt).isAfter(day)) continue;
    final count = logs[h.id]?[key] ?? 0;
    final isDone = count >= h.goal;
    if (h.isScheduledOn(day) || isDone) {
      total++;
      if (isDone) done++;
    }
  }
  return (done: done, total: total);
});

/// Free plan habit limit (remote-configurable) + slots earned via
/// rewarded ads. Premium is unlimited.
final habitLimitProvider = Provider<int?>((ref) {
  if (ref.watch(premiumUnlockedProvider)) return null;
  final base = ref.watch(remoteConfigProvider).value('habit.freeLimit', 4);
  final bonus = ref.watch(bonusSlotsProvider);
  return base + bonus;
});

final bonusSlotsProvider = NotifierProvider<BonusSlotsNotifier, int>(
  BonusSlotsNotifier.new,
);

class BonusSlotsNotifier extends Notifier<int> {
  static const _key = 'habit_bonus_slots';
  static const max = 3;

  @override
  int build() => ref.watch(kvStoreProvider).getInt(_key) ?? 0;

  bool get canEarnMore => state < max;

  Future<void> add() async {
    if (!canEarnMore) return;
    state = state + 1;
    await ref.read(kvStoreProvider).set(_key, state);
  }
}

/// Free palette (first 6) + premium colors.
const kHabitColors = <int>[
  0xFF7C5CFF,
  0xFFFF6B6B,
  0xFF22C55E,
  0xFF0EA5E9,
  0xFFF59E0B,
  0xFFEC4899,
  0xFF14B8A6,
  0xFFA855F7,
  0xFFEF4444,
  0xFF6366F1,
  0xFF84CC16,
  0xFFF97316,
];
const kFreeColorCount = 6;

const kHabitEmojis = <String>[
  '💧',
  '📚',
  '🏃',
  '🧘',
  '🌅',
  '🤸',
  '✍️',
  '📵',
  '💊',
  '🗣️',
  '🥗',
  '🍎',
  '😴',
  '🦷',
  '🚶',
  '🚴',
  '🏋️',
  '🧠',
  '🎸',
  '🎨',
  '💰',
  '🧹',
  '🌱',
  '☀️',
  '🙏',
  '❤️',
  '🧴',
  '☕',
  '🚭',
  '🍷',
  '💻',
  '📖',
  '🎯',
  '⏰',
  '🧊',
  '🐶',
  '👨‍👩‍👧',
  '📞',
  '🛏️',
  '✅',
];
