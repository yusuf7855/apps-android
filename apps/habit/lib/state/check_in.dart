import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/habit.dart';
import '../l10n/gen/app_localizations.dart';
import 'providers.dart';

/// Handles a tap on a habit's check button: increments towards the daily
/// goal, resets (with undo) when already complete, and celebrates streak
/// milestones and fully completed days.
Future<void> handleCheckIn(
  BuildContext context,
  WidgetRef ref, {
  required Habit habit,
  required DateTime day,
  required ConfettiController confetti,
}) async {
  final repo = ref.read(habitRepositoryProvider);
  final logs = ref.read(habitLogsProvider).value ?? const {};
  final l10n = AppLocalizations.of(context);
  final key = Dates.dayKey(day);
  final count = logs[habit.id]?[key] ?? 0;
  final isToday = Dates.isSameDay(day, ref.read(todayProvider));

  if (count >= habit.goal) {
    await repo.setCount(habit.id, day, 0);
    Haptics.light();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.progressReset),
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () => repo.setCount(habit.id, day, count),
          ),
        ),
      );
    return;
  }

  final next = count + 1;
  await repo.setCount(habit.id, day, next);
  if (next < habit.goal) {
    Haptics.light();
    return;
  }
  Haptics.medium();

  final newCounts = {...?logs[habit.id], key: next};
  final stats = computeStats(habit, newCounts, DateTime.now());
  ref.track('checkin', {
    'goal': habit.goal,
    'streak': stats.currentStreak,
    'past_day': !isToday,
  });
  if (!isToday || !context.mounted) return;

  final dayHabits = [
    for (final h in ref.read(activeHabitsProvider))
      if (h.isScheduledOn(day) && !Dates.dateOnly(h.createdAt).isAfter(day)) h,
  ];
  final allDone = dayHabits.every(
    (h) => h.id == habit.id || (logs[h.id]?[key] ?? 0) >= h.goal,
  );
  final milestone = kMilestones.contains(stats.currentStreak)
      ? stats.currentStreak
      : null;

  String? message;
  if (milestone != null) {
    message = l10n.milestone(milestone);
    ref.track('streak_milestone', {'days': milestone});
  } else if (allDone && dayHabits.length > 1) {
    message = l10n.dayComplete;
    ref.track('day_complete', {'count': dayHabits.length});
  }
  if (message == null) return;

  confetti.burst();
  Haptics.success();
  showToast(context, message);
  // Happy moment → good time to ask for a rating (rate-limited inside).
  unawaited(
    Future<void>.delayed(const Duration(milliseconds: 1800)).then(
      (_) => ref
          .read(reviewServiceProvider)
          .maybeRequestReview(
            trigger: milestone != null ? 'milestone' : 'day_complete',
          ),
    ),
  );
}
