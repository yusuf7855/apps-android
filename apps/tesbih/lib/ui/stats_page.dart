import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/days.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'format.dart';
import 'sheets.dart';
import 'widgets.dart';

/// Today against the daily goal, streaks and the lifetime total; the last
/// 7 (or, with premium, 30) days as a chart with totals per dhikr; and the
/// history of days (the last 7 free).
class StatsPage extends ConsumerStatefulWidget {
  const StatsPage({super.key});

  @override
  ConsumerState<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends ConsumerState<StatsPage> {
  StatsRange _range = StatsRange.week;

  void _pickRange(StatsRange range) {
    if (!ref.read(rangeUnlockedProvider(range))) {
      ref.track('stats_range_locked', {'days': range.days});
      context.push('/paywall?source=stats_range');
      return;
    }
    Haptics.selection();
    setState(() => _range = range);
    ref.track('stats_range', {'days': range.days});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final days = ref.watch(daysProvider);
    final today = ref.watch(todayProvider);
    final goal = ref.watch(profileProvider.select((p) => p.dailyGoal));
    final premium = ref.watch(premiumUnlockedProvider);
    final freeDays = ref.watch(freeHistoryDaysProvider);
    // Back to the week if the month is no longer open (premium ended).
    final range = ref.watch(rangeUnlockedProvider(_range))
        ? _range
        : StatsRange.week;
    final from = range.since(today);
    final stats = statsFor(days, from: from, to: today, goal: goal);
    final series = dailySeries(days, from: from, to: today);
    final byId = ref.watch(dhikrByIdProvider);
    final totals = dhikrTotals(
      days,
      from: from,
      to: today,
      known: byId.keys.toSet(),
    );
    final history = historyDays(days);
    final open = [
      for (final d in history)
        if (isDayUnlocked(d.day, today, freeDays: freeDays, premium: premium))
          d,
    ];
    final locked = history.length - open.length;
    final locale = localeTag(context);

    return AppPage(
      title: l10n.statsTitle,
      bottom: const BannerAdSlot(placement: 'stats'),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Gap(Space.xs),
                const _TodayCard()
                    .animate()
                    .fadeIn(duration: Motion.slow)
                    .slideY(begin: 0.06),
                const Gap(Space.sm),
                TileRows(
                  tiles: [
                    StatTile(
                      emoji: '🔥',
                      value: l10n.daysCount(ref.watch(streakProvider)),
                      label: l10n.streakTile,
                    ),
                    StatTile(
                      emoji: '🏆',
                      value: l10n.daysCount(ref.watch(bestStreakProvider)),
                      label: l10n.bestStreakTile,
                    ),
                    StatTile(
                      emoji: '🌙',
                      value: formatCount(context, ref.watch(lifetimeProvider)),
                      label: l10n.lifetimeTile,
                    ),
                    StatTile(
                      emoji: '✨',
                      value: '${stats.activeDays}/${stats.days}',
                      label: l10n.activeDays,
                    ),
                  ],
                ),
                if (days.isEmpty)
                  EmptyState(
                    emoji: '📿',
                    title: l10n.emptyStatsTitle,
                    message: l10n.emptyStatsBody,
                  )
                else ...[
                  const Gap(Space.lg),
                  SegmentedButton<StatsRange>(
                    key: const ValueKey('range'),
                    showSelectedIcon: false,
                    style: SegmentedButton.styleFrom(
                      selectedBackgroundColor: theme.colorScheme.primary
                          .withValues(alpha: 0.14),
                      selectedForegroundColor: theme.colorScheme.onSurface,
                    ),
                    segments: [
                      for (final r in StatsRange.values)
                        ButtonSegment(
                          value: r,
                          label: Text(
                            r == StatsRange.week
                                ? l10n.rangeWeek
                                : l10n.rangeMonth,
                          ),
                          icon: ref.watch(rangeUnlockedProvider(r))
                              ? null
                              : const Icon(Icons.lock_rounded, size: 16),
                        ),
                    ],
                    selected: {range},
                    onSelectionChanged: (s) => _pickRange(s.first),
                  ),
                  if (!ref.watch(rangeUnlockedProvider(StatsRange.month))) ...[
                    const Gap(Space.xxs),
                    Text(
                      l10n.rangeLockedBody,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                  const Gap(Space.sm),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AnimatedBarChart(
                          key: ValueKey('chart-${range.name}'),
                          height: 170,
                          goal: goal.toDouble(),
                          valueLabel: (v) => formatCount(context, v.round()),
                          bars: [
                            for (final (i, s) in series.indexed)
                              BarDatum(
                                label: range == StatsRange.week
                                    ? DateFormat.E(locale).format(s.day)
                                    : (i % 5 == 0 || i == series.length - 1
                                          ? '${s.day.day}'
                                          : ''),
                                value: s.total.toDouble(),
                                highlight: i == series.length - 1,
                              ),
                          ],
                        ),
                        const Gap(Space.xs),
                        Text(
                          l10n.chartLegend,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const Gap(Space.sm),
                  TileRows(
                    tiles: [
                      StatTile(
                        emoji: '📿',
                        value: formatCount(context, stats.total),
                        label: l10n.rangeTotal,
                      ),
                      StatTile(
                        emoji: '⚖️',
                        value: formatCount(context, stats.dailyAverage),
                        label: l10n.dailyAverage,
                      ),
                    ],
                  ),
                  if (totals.isNotEmpty) ...[
                    SectionHeader(l10n.byDhikr),
                    _ByDhikr(totals: totals),
                  ],
                  SectionHeader(l10n.history),
                ],
              ],
            ),
          ),
        ),
        if (days.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: Space.page),
            sliver: SliverList.builder(
              itemCount: open.length + (locked > 0 ? 1 : 0),
              itemBuilder: (context, i) {
                if (i == open.length) {
                  return _LockedHistory(freeDays: freeDays);
                }
                return Padding(
                  padding: const EdgeInsets.only(bottom: Space.xs),
                  child: _DayRow(
                    key: ValueKey(open[i].key),
                    day: open[i],
                    today: today,
                    goal: goal,
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

/// Today's ring against the daily goal; tap to change the goal.
class _TodayCard extends ConsumerWidget {
  const _TodayCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    final today = ref.watch(todayTotalProvider) ?? 0;
    final goal = ref.watch(profileProvider.select((p) => p.dailyGoal));
    final done = today >= goal;
    return AppCard(
      key: const ValueKey('today-card'),
      padding: const EdgeInsets.all(Space.lg),
      semanticLabel: l10n.dailyGoal,
      onTap: () => editDailyGoal(context, ref),
      child: Row(
        children: [
          ProgressRing(
            progress: today / goal,
            size: 112,
            stroke: 11,
            child: Padding(
              padding: const EdgeInsets.all(Space.md),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedCount(
                      value: today,
                      format: (v) => formatCount(context, v.round()),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(l10n.today, style: theme.textTheme.labelMedium),
                  ],
                ),
              ),
            ),
          ),
          const Gap(Space.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        l10n.dailyGoal,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const Gap(Space.xxs),
                    Icon(
                      Icons.edit_rounded,
                      size: 14,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
                Text(
                  formatCount(context, goal),
                  style: theme.textTheme.headlineSmall,
                ),
                const Gap(Space.xs),
                Row(
                  children: [
                    Icon(
                      done ? Icons.check_circle_rounded : Icons.flag_rounded,
                      size: 18,
                      color: done ? brand.success : theme.colorScheme.primary,
                    ),
                    const Gap(Space.xs),
                    Expanded(
                      child: Text(
                        done ? l10n.goalReached : l10n.goalLeft(goal - today),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: done ? brand.success : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Counts per dhikr over the range.
class _ByDhikr extends ConsumerWidget {
  const _ByDhikr({required this.totals});

  final List<({String id, int count})> totals;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    final byId = ref.watch(dhikrByIdProvider);
    final top = totals.first.count;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, t) in totals.indexed)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : Space.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          byId[t.id] == null
                              ? l10n.otherDhikr
                              : dhikrName(l10n, byId[t.id]!),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      const Gap(Space.xs),
                      Text(
                        formatCount(context, t.count),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const Gap(Space.xxs),
                  ThinBar(
                    value: t.count / top,
                    color: Color.lerp(
                      brand.gradient.first,
                      brand.gradient.last,
                      math.min(1, i / math.max(1, totals.length - 1)),
                    )!,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// One day of the history: its total against the goal.
class _DayRow extends ConsumerWidget {
  const _DayRow({
    super.key,
    required this.day,
    required this.today,
    required this.goal,
  });

  final DayTotal day;
  final DateTime today;
  final int goal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    final met = day.total >= goal;
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.md,
        vertical: Space.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dayLabel(context, day.day, today),
                  style: theme.textTheme.titleSmall,
                ),
                const Gap(Space.xxs),
                ThinBar(
                  value: day.total / goal,
                  color: met ? brand.success : brand.gradient.first,
                  height: 5,
                ),
              ],
            ),
          ),
          const Gap(Space.md),
          if (met) ...[
            Icon(Icons.check_circle_rounded, size: 18, color: brand.success),
            const Gap(Space.xxs),
          ],
          Text(
            formatCount(context, day.total),
            style: theme.textTheme.titleMedium?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// Older days are premium.
class _LockedHistory extends ConsumerWidget {
  const _LockedHistory({required this.freeDays});

  final int freeDays;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: Space.xs),
      child: AppCard(
        key: const ValueKey('history-locked'),
        padding: const EdgeInsets.all(Space.lg),
        onTap: () {
          ref.track('history_locked');
          context.push('/paywall?source=history');
        },
        child: Row(
          children: [
            const Icon(Icons.lock_rounded),
            const Gap(Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.historyLockedTitle,
                    style: theme.textTheme.titleSmall,
                  ),
                  Text(
                    l10n.historyLockedBody(freeDays),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const Gap(Space.xs),
            const PremiumBadge(),
          ],
        ),
      ),
    );
  }
}
