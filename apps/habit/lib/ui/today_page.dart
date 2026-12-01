import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/habit.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/check_in.dart';
import '../state/providers.dart';
import 'habit_actions.dart';
import 'reorder_habits_sheet.dart';

class TodayPage extends ConsumerStatefulWidget {
  const TodayPage({super.key});

  @override
  ConsumerState<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends ConsumerState<TodayPage> {
  final _confetti = ConfettiController();

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  String _greeting(AppLocalizations l10n) {
    final hour = DateTime.now().hour;
    if (hour < 5) return l10n.greetingNight;
    if (hour < 12) return l10n.greetingMorning;
    if (hour < 18) return l10n.greetingAfternoon;
    return l10n.greetingEvening;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final today = ref.watch(todayProvider);
    final selected = ref.watch(selectedDayProvider);
    final loading = ref.watch(allHabitsProvider).isLoading;
    final habits = ref.watch(activeHabitsProvider);
    final visible = [
      for (final h in habits)
        if (!Dates.dateOnly(h.createdAt).isAfter(selected)) h,
    ];
    final scheduled = visible.where((h) => h.isScheduledOn(selected)).toList();
    final resting = visible.where((h) => !h.isScheduledOn(selected)).toList();
    final isToday = Dates.isSameDay(selected, today);

    // The add button and the toasts live in the shell (see HomeShell).
    return ConfettiOverlay(
      controller: _confetti,
      child: AppPage(
        // The day being shown: another day picked in the week strip
        // must not read as today.
        overline: DateFormat.MMMMEEEEd(locale).format(selected),
        title: '${_greeting(l10n)} 👋',
        actions: [
          if (!isToday)
            CircleIconButton(
              icon: Icons.today_rounded,
              tooltip: l10n.backToToday,
              onPressed: () =>
                  ref.read(selectedDayProvider.notifier).select(today),
            ),
          if (habits.length >= 2)
            CircleIconButton(
              icon: Icons.swap_vert_rounded,
              tooltip: l10n.reorderHabits,
              onPressed: () => showReorderHabitsSheet(context),
            ),
        ],
        slivers: [
          if (loading)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (habits.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                emoji: '🌱',
                title: l10n.emptyTitle,
                message: l10n.emptyBody,
                actionLabel: l10n.addHabit,
                onAction: () => startAddHabit(context, ref),
              ),
            )
          else ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  Space.page,
                  Space.md,
                  Space.page,
                  0,
                ),
                child: Column(
                  children: [
                    _ProgressHero(day: selected, today: today),
                    const Gap(Space.md),
                    _WeekStrip(today: today, selected: selected),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                Space.page,
                Space.lg,
                Space.page,
                0,
              ),
              sliver: SliverList.separated(
                itemCount: scheduled.length,
                separatorBuilder: (_, _) => const Gap(Space.sm),
                itemBuilder: (context, i) =>
                    HabitCard(
                          key: ValueKey(scheduled[i].id),
                          habit: scheduled[i],
                          day: selected,
                          confetti: _confetti,
                        )
                        .animate()
                        .fadeIn(
                          delay: Motion.stagger * i,
                          duration: Motion.slow,
                        )
                        .slideY(begin: 0.12, curve: Motion.emphasized),
              ),
            ),
            if (scheduled.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(Space.xl),
                  child: Text(
                    l10n.todayNothingScheduled,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ),
            if (resting.isNotEmpty) ...[
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: Space.page),
                sliver: SliverToBoxAdapter(
                  child: SectionHeader('😴  ${l10n.restDay}'),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: Space.page),
                sliver: SliverList.separated(
                  itemCount: resting.length,
                  separatorBuilder: (_, _) => const Gap(Space.sm),
                  itemBuilder: (context, i) => Opacity(
                    opacity: 0.6,
                    child: HabitCard(
                      key: ValueKey('rest-${resting[i].id}'),
                      habit: resting[i],
                      day: selected,
                      confetti: _confetti,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _ProgressHero extends ConsumerWidget {
  const _ProgressHero({required this.day, required this.today});

  final DateTime day;
  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final progress = ref.watch(dayProgressProvider(day));
    final ratio = progress.total == 0 ? 0.0 : progress.done / progress.total;
    final allDone = progress.total > 0 && progress.done == progress.total;
    // Nothing scheduled that day: a rest day, not "0 of 0 done".
    final rest = progress.total == 0;
    final message = rest
        ? l10n.todayNothingScheduled
        : allDone
        ? l10n.todayAllDone
        : progress.done == 0
        ? l10n.todayStart
        : l10n.todayKeepGoing;
    return AppCard(
      padding: const EdgeInsets.all(Space.lg),
      child: Row(
        children: [
          ProgressRing(
            progress: ratio,
            size: 96,
            stroke: 11,
            child: rest
                ? const Text('😴', style: TextStyle(fontSize: 34))
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    child: AnimatedCount(
                      value: (ratio * 100).round(),
                      format: (v) => formatPercent(context, v / 100),
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
          ),
          const Gap(Space.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rest
                      ? l10n.restDay
                      : l10n.todayProgress(progress.done, progress.total),
                  style: theme.textTheme.titleMedium,
                ),
                const Gap(Space.xxs),
                AnimatedSwitcher(
                  duration: Motion.normal,
                  child: Text(
                    message,
                    key: ValueKey(message),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekStrip extends ConsumerWidget {
  const _WeekStrip({required this.today, required this.selected});

  final DateTime today;
  final DateTime selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    final days = Dates.lastDays(7, end: today);
    return Row(
      children: [
        for (final day in days)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Builder(
                builder: (context) {
                  final isSelected = Dates.isSameDay(day, selected);
                  final p = ref.watch(dayProgressProvider(day));
                  final complete = p.total > 0 && p.done == p.total;
                  final fg = isSelected
                      ? Colors.white
                      : theme.colorScheme.onSurface;
                  return Pressable(
                    onTap: () =>
                        ref.read(selectedDayProvider.notifier).select(day),
                    semanticLabel: DateFormat.MMMMEEEEd(locale).format(day),
                    child: AnimatedContainer(
                      duration: Motion.normal,
                      curve: Motion.standard,
                      padding: const EdgeInsets.symmetric(vertical: Space.sm),
                      decoration: BoxDecoration(
                        gradient: isSelected ? brand.linearGradient : null,
                        color: isSelected
                            ? null
                            : theme.colorScheme.surfaceContainerLow,
                        borderRadius: Radii.mdAll,
                        border: Border.all(color: brand.cardBorder),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: brand.glow,
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ]
                            : null,
                      ),
                      child: Column(
                        children: [
                          Text(
                            DateFormat.E(locale).format(day).toUpperCase(),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: fg.withValues(alpha: 0.7),
                            ),
                          ),
                          const Gap(2),
                          Text(
                            '${day.day}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: fg,
                            ),
                          ),
                          const Gap(Space.xxs),
                          AnimatedContainer(
                            duration: Motion.normal,
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: complete
                                  ? (isSelected ? Colors.white : brand.success)
                                  : p.done > 0
                                  ? fg.withValues(alpha: 0.4)
                                  : Colors.transparent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

class HabitCard extends ConsumerWidget {
  const HabitCard({
    super.key,
    required this.habit,
    required this.day,
    required this.confetti,
  });

  final Habit habit;
  final DateTime day;
  final ConfettiController confetti;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final logs = ref.watch(habitLogsProvider).value ?? const {};
    final count = logs[habit.id]?[Dates.dayKey(day)] ?? 0;
    final done = count >= habit.goal;
    final stats = ref.watch(habitStatsProvider(habit.id));
    final color = Color(habit.color);
    final isDark = theme.brightness == Brightness.dark;

    final subtitle = habit.goal > 1 && !done
        ? l10n.goalProgress(count, habit.goal)
        : l10n.streakDays(stats.currentStreak);

    return AppCard(
      onTap: () => context.push('/habit/${habit.id}'),
      onLongPress: () => showHabitActions(context, ref, habit),
      semanticLabel: habit.name,
      padding: const EdgeInsets.all(14),
      color: done
          ? Color.alphaBlend(
              color.withValues(alpha: isDark ? 0.20 : 0.10),
              theme.colorScheme.surfaceContainerLow,
            )
          : null,
      child: Row(
        children: [
          IconBubble(emoji: habit.emoji, color: color, size: 52),
          const Gap(14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  habit.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
                const Gap(2),
                Row(
                  children: [
                    if (stats.currentStreak > 0 && (done || habit.goal == 1))
                      const Text('🔥 ', style: TextStyle(fontSize: 13)),
                    Flexible(
                      child: AnimatedSwitcher(
                        duration: Motion.normal,
                        child: Text(
                          subtitle,
                          key: ValueKey(subtitle),
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Gap(Space.sm),
          _CheckButton(
            count: count,
            goal: habit.goal,
            color: color,
            label: l10n.markDone(habit.name),
            onTap: () => handleCheckIn(
              context,
              ref,
              habit: habit,
              day: day,
              confetti: confetti,
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckButton extends StatelessWidget {
  const _CheckButton({
    required this.count,
    required this.goal,
    required this.color,
    required this.label,
    required this.onTap,
  });

  final int count;
  final int goal;
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final done = count >= goal;
    final theme = Theme.of(context);
    return Semantics(
      checked: done,
      label: label,
      child: Pressable(
        onTap: onTap,
        scale: 0.85,
        haptic: false,
        child: SizedBox.square(
          dimension: 50,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (goal > 1)
                ProgressRing(
                  progress: count / goal,
                  size: 50,
                  stroke: 4,
                  colors: [color, color],
                ),
              AnimatedContainer(
                duration: Motion.normal,
                curve: Motion.spring,
                width: goal > 1 ? 38 : 44,
                height: goal > 1 ? 38 : 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? color : Colors.transparent,
                  border: done || goal > 1
                      ? null
                      : Border.all(
                          color: color.withValues(alpha: 0.55),
                          width: 2.5,
                        ),
                  boxShadow: done
                      ? [
                          BoxShadow(
                            color: color.withValues(alpha: 0.45),
                            blurRadius: 14,
                            offset: const Offset(0, 5),
                          ),
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: done
                    ? const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 26,
                          )
                          .animate(key: ValueKey('done-$count'))
                          .scaleXY(
                            begin: 0.2,
                            curve: Curves.elasticOut,
                            duration: 600.ms,
                          )
                    : goal > 1
                    ? Text(
                        '$count',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: color,
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Gradient floating action button.
class AddHabitButton extends StatelessWidget {
  const AddHabitButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final brand = BrandTheme.of(context);
    return Pressable(
      onTap: onPressed,
      semanticLabel: AppLocalizations.of(context).addHabit,
      child: Container(
        width: 62,
        height: 62,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: brand.linearGradient,
          boxShadow: [
            BoxShadow(
              color: brand.glow,
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 32),
      ),
    ).animate().scaleXY(
      begin: 0,
      delay: 300.ms,
      duration: 500.ms,
      curve: Curves.elasticOut,
    );
  }
}
