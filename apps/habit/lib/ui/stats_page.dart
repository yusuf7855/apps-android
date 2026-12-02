import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'habit_actions.dart';
import 'stat_grid.dart';

class StatsPage extends ConsumerWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final habits = ref.watch(activeHabitsProvider);
    final today = ref.watch(todayProvider);
    final isPremium = ref.watch(premiumUnlockedProvider);

    if (habits.isEmpty) {
      return AppPage(
        title: l10n.statsTitle,
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              emoji: '📊',
              title: l10n.emptyTitle,
              message: l10n.emptyBody,
              // Not a dead end: the first habit can start right here.
              actionLabel: l10n.addHabit,
              onAction: () => startAddHabit(context, ref),
            ),
          ),
        ],
      );
    }

    final week = Dates.lastDays(7, end: today);
    final weekProgress = [
      for (final d in week) ref.watch(dayProgressProvider(d)),
    ];
    final todayP = weekProgress.last;
    // "This week": the calendar week so far, not the last seven days
    // (that is the chart below).
    final weekStart = Dates.startOfWeek(today);
    var weekDone = 0;
    for (final (i, d) in week.indexed) {
      if (!d.isBefore(weekStart)) weekDone += weekProgress[i].done;
    }
    final stats = {
      for (final h in habits) h.id: ref.watch(habitStatsProvider(h.id)),
    };
    final longest = stats.values
        .map((s) => s.bestStreak)
        .fold<int>(0, math.max);
    final total = stats.values.fold<int>(0, (a, s) => a + s.totalCompletions);
    final ranked = [...habits]
      ..sort((a, b) => stats[b.id]!.rate30.compareTo(stats[a.id]!.rate30));

    final month = Dates.lastDays(30, end: today);
    final monthProgress = [
      for (final d in month) ref.watch(dayProgressProvider(d)),
    ];

    final tiles = [
      (
        '☀️',
        l10n.statToday,
        todayP.total == 0 ? 0 : (todayP.done / todayP.total * 100).round(),
        true,
      ),
      ('📅', l10n.statWeek, weekDone, false),
      ('🔥', l10n.statLongest, longest, false),
      ('✅', l10n.statTotal, total, false),
    ];

    return AppPage(
      title: l10n.statsTitle,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          sliver: SliverList.list(
            children: [
              const Gap(Space.md),
              StatGrid(
                children: [
                  for (var i = 0; i < tiles.length; i++)
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            tiles[i].$1,
                            style: const TextStyle(fontSize: 20),
                          ),
                          const Gap(Space.xs),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: AnimatedCount(
                              value: tiles[i].$3,
                              format: tiles[i].$4
                                  ? (v) => formatPercent(context, v / 100)
                                  : (v) => formatCount(context, v),
                              style: theme.textTheme.headlineSmall,
                            ),
                          ),
                          Text(tiles[i].$2, style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ).animate().fadeIn(delay: (60 * i).ms).slideY(begin: 0.1),
                ],
              ),
              SectionHeader(l10n.lastSevenDays),
              AppCard(
                child: AnimatedBarChart(
                  height: 170,
                  maxValue: 1,
                  valueLabel: (v) => formatPercent(context, v),
                  bars: [
                    for (var i = 0; i < week.length; i++)
                      BarDatum(
                        label: DateFormat.E(locale).format(week[i]),
                        value: weekProgress[i].total == 0
                            ? 0
                            : weekProgress[i].done / weekProgress[i].total,
                        highlight: i == week.length - 1,
                      ),
                  ],
                ),
              ),
              SectionHeader(l10n.trendTitle),
              PremiumLock(
                locked: !isPremium,
                label: l10n.unlockStats,
                onUnlock: () => context.push('/paywall?source=stats_trend'),
                child: AppCard(
                  child: AnimatedBarChart(
                    height: 140,
                    maxValue: 1,
                    bars: [
                      for (var i = 0; i < month.length; i++)
                        BarDatum(
                          label: i % 7 == 0 ? '${month[i].day}' : '',
                          value: monthProgress[i].total == 0
                              ? 0
                              : monthProgress[i].done / monthProgress[i].total,
                          highlight: i == month.length - 1,
                        ),
                    ],
                  ),
                ),
              ),
              SectionHeader(l10n.consistency),
              AppCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: Space.md,
                  vertical: Space.xs,
                ),
                child: Column(
                  children: [
                    for (var i = 0; i < ranked.length; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: Space.xs),
                        child: Pressable(
                          onTap: () => context.push('/habit/${ranked[i].id}'),
                          child: Row(
                            children: [
                              IconBubble(
                                emoji: ranked[i].emoji,
                                color: Color(ranked[i].color),
                                size: 40,
                              ),
                              const Gap(Space.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      ranked[i].name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleSmall,
                                    ),
                                    const Gap(6),
                                    TweenAnimationBuilder<double>(
                                      tween: Tween(
                                        begin: 0,
                                        end: stats[ranked[i].id]!.rate30,
                                      ),
                                      duration: Motion.slower,
                                      curve: Motion.emphasized,
                                      builder: (context, v, _) => ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: LinearProgressIndicator(
                                          value: v,
                                          minHeight: 7,
                                          color: Color(ranked[i].color),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Gap(Space.sm),
                              SizedBox(
                                width: 52,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    formatPercent(
                                      context,
                                      stats[ranked[i].id]!.rate30,
                                    ),
                                    style: theme.textTheme.labelLarge,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
