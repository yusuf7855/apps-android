import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/timer.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'dial.dart';
import 'format.dart';
import 'widgets.dart';

/// "Best hours" looks at this many days (enough sessions for a pattern).
const kBestHoursDays = 90;

/// Today, the range's totals, sessions per day against the goal, the goal
/// streak, focus by label and — premium — 30/90-day ranges and your best
/// hours.
class StatsPage extends ConsumerStatefulWidget {
  const StatsPage({super.key});

  @override
  ConsumerState<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends ConsumerState<StatsPage> {
  StatsRange _range = StatsRange.week;

  @override
  void initState() {
    super.initState();
    ref.track('stats_open');
    // Opening the stats is a natural break: an allowed interstitial slot,
    // but never while a focus session is going on.
    if (!ref.read(timerProvider).isFocusActive) {
      ref.read(adsServiceProvider).onAction('stats_open');
    }
  }

  void _select(StatsRange range) {
    if (!ref.read(rangeUnlockedProvider(range))) {
      context.push('/paywall?source=stats_range');
      return;
    }
    Haptics.selection();
    setState(() => _range = range);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = localeTag(context);
    final today = ref.watch(todayProvider);
    final sessions = ref.watch(allSessionsProvider);
    final days = ref.watch(daysProvider);
    final goal = ref.watch(profileProvider).dailyGoal;
    final streak = ref.watch(goalStreakProvider);
    final labels = ref.watch(labelsByIdProvider);
    final bestUnlocked = ref.watch(bestHoursUnlockedProvider);
    final range = ref.watch(rangeUnlockedProvider(_range))
        ? _range
        : StatsRange.week;
    final since = range.since(today);
    final todayDay = days[Dates.dayKey(today)];
    final first = sessions.isEmpty ? null : sessions.last.start;
    final stats = statsFor(
      days,
      from: since,
      to: today,
      goal: goal,
      firstDay: first,
    );
    final buckets = dayBuckets(
      days,
      from: since,
      to: today,
      bucketDays: range.bucketDays,
    );
    final inRange = sessionsSince(sessions, since);
    final byLabel = labelTotals(inRange, known: labels.keys.toSet());
    final hours = hourTotals(
      sessionsSince(sessions, Dates.addDays(today, -(kBestHoursDays - 1))),
    );

    final tiles = [
      (
        '⏱️',
        formatDuration(l10n, todayDay?.focused ?? Duration.zero),
        l10n.statToday,
      ),
      ('🎯', '${todayDay?.completed ?? 0}/$goal', l10n.statTodaySessions),
      ('🔥', l10n.days(streak), l10n.statStreak),
      (
        '✅',
        stats.days == 0 ? '–' : '${stats.goalMet}/${stats.days}',
        l10n.statGoalDays,
      ),
      ('📈', formatDuration(l10n, stats.focused), l10n.statTotal),
      ('📅', formatDuration(l10n, stats.dailyAverage), l10n.statAverage),
    ];

    return AppPage(
      title: l10n.statsTitle,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          sliver: SliverList.list(
            children: [
              const Gap(Space.sm),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  children: [
                    for (final r in StatsRange.values)
                      Padding(
                        padding: const EdgeInsets.only(right: Space.xs),
                        child: ChoiceChip(
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(switch (r) {
                                StatsRange.week => l10n.rangeWeek,
                                StatsRange.month => l10n.rangeMonth,
                                StatsRange.quarter => l10n.rangeQuarter,
                              }),
                              if (!ref.watch(rangeUnlockedProvider(r))) ...[
                                const Gap(4),
                                const Icon(Icons.lock_rounded, size: 14),
                              ],
                            ],
                          ),
                          selected: range == r,
                          onSelected: (_) => _select(r),
                        ),
                      ),
                  ],
                ),
              ),
              const Gap(Space.md),
              if (sessions.isEmpty)
                EmptyState(
                  emoji: '📊',
                  title: l10n.emptyStatsTitle,
                  message: l10n.emptyStatsBody,
                )
              else ...[
                // Rows of equal-height tiles that grow with the text size
                // (a fixed-ratio grid would clip large text).
                for (final row in [0, 2, 4]) ...[
                  if (row > 0) const Gap(Space.sm),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final i in [row, row + 1]) ...[
                          if (i > row) const Gap(Space.sm),
                          Expanded(
                            child:
                                StatTile(
                                      emoji: tiles[i].$1,
                                      value: tiles[i].$2,
                                      label: tiles[i].$3,
                                    )
                                    .animate()
                                    .fadeIn(delay: (50 * i).ms)
                                    .slideY(begin: 0.1),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                SectionHeader(l10n.chartSessions),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AnimatedBarChart(
                        key: ValueKey(range),
                        height: 180,
                        goal: goal.toDouble(),
                        maxValue: goal + 2,
                        valueLabel: range == StatsRange.week
                            ? (v) => formatNumber(context, v)
                            : null,
                        bars: [
                          for (final (i, b) in buckets.indexed)
                            BarDatum(
                              label: switch (range) {
                                StatsRange.week => DateFormat.E(
                                  locale,
                                ).format(b.start),
                                StatsRange.month =>
                                  i % 7 == (buckets.length - 1) % 7
                                      ? '${b.start.day}'
                                      : '',
                                StatsRange.quarter =>
                                  i % 4 == (buckets.length - 1) % 4
                                      ? DateFormat.MMMd(locale).format(b.start)
                                      : '',
                              },
                              value: b.sessions,
                              highlight: b.sessions >= goal,
                            ),
                        ],
                      ),
                      const Gap(Space.xs),
                      Text(
                        range == StatsRange.quarter
                            ? l10n.chartLegendWeekly(goal)
                            : l10n.chartLegend(goal),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                SectionHeader(l10n.byLabelTitle),
                _LabelBreakdown(totals: byLabel, labels: labels),
                SectionHeader(l10n.bestHoursTitle),
                LockedOverlay(
                  locked: !bestUnlocked,
                  title: l10n.bestHoursLockedTitle,
                  body: l10n.bestHoursLockedBody,
                  onUnlock: () => context.push('/paywall?source=best_hours'),
                  child: _BestHours(hours: hours, locked: !bestUnlocked),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Horizontal bars: where the range's focus time went.
class _LabelBreakdown extends StatelessWidget {
  const _LabelBreakdown({required this.totals, required this.labels});

  final List<LabelTotal> totals;
  final Map<String, FocusLabel> labels;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    if (totals.isEmpty) {
      return AppCard(
        child: Text(
          l10n.byLabelEmpty,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }
    final all = totals.fold(Duration.zero, (sum, t) => sum + t.focused);
    final top = totals.first.focused.inSeconds;
    return AppCard(
      child: Column(
        children: [
          for (final (i, t) in totals.take(6).indexed)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : Space.sm),
              child: Row(
                children: [
                  SizedBox(
                    width: 28,
                    child: Text(
                      labelEmoji(labels[t.labelId]),
                      style: const TextStyle(fontSize: 18),
                      textScaler: TextScaler.noScaling,
                    ),
                  ),
                  const Gap(Space.xs),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                labelName(l10n, labels[t.labelId]),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall,
                              ),
                            ),
                            const Gap(Space.xs),
                            Text(
                              formatPercent(
                                context,
                                all.inSeconds == 0
                                    ? 0
                                    : t.focused.inSeconds / all.inSeconds,
                              ),
                              style: theme.textTheme.titleSmall,
                            ),
                          ],
                        ),
                        const Gap(Space.xxs),
                        LayoutBuilder(
                          builder: (context, c) => Align(
                            alignment: Alignment.centerLeft,
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(
                                begin: 0,
                                end: top == 0 ? 0 : t.focused.inSeconds / top,
                              ),
                              duration: Motion.slower,
                              curve: Interval(
                                math.min(0.5, i * 0.08),
                                1,
                                curve: Motion.emphasized,
                              ),
                              builder: (context, f, _) => Container(
                                width: math.max(6, c.maxWidth * f),
                                height: 8,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  gradient: LinearGradient(
                                    colors: [
                                      for (final c in phaseColors(Phase.focus))
                                        i == 0 ? c : c.withValues(alpha: 0.5),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const Gap(2),
                        Text(
                          '${formatDuration(l10n, t.focused)} · '
                          '${l10n.sessions(t.count)}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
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

/// Focus per hour of the day over the last 90 days, and the best window.
class _BestHours extends StatelessWidget {
  const _BestHours({required this.hours, required this.locked});

  final List<Duration> hours;
  final bool locked;

  /// Placeholder shape behind the frosted glass when there is no data yet.
  static final _sample = [
    for (var h = 0; h < 24; h++)
      Duration(
        minutes: h >= 8 && h <= 18
            ? (40 + 50 * math.sin((h - 7) / 11 * math.pi)).round()
            : 0,
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final empty = hours.every((h) => h == Duration.zero);
    final shown = locked && empty ? _sample : hours;
    final best = bestHours(shown);
    final peak = shown.map((h) => h.inMinutes).reduce(math.max);
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: locked ? 240 : 0),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                AnimatedBarChart(
                  height: 150,
                  bars: [
                    for (var h = 0; h < 24; h++)
                      BarDatum(
                        label: '',
                        value: shown[h].inMinutes.toDouble(),
                        highlight:
                            best != null &&
                            (h == best || h == (best + 1) % 24),
                      ),
                  ],
                  maxValue: math.max(peak, 1).toDouble(),
                ),
                // The bars are too narrow for their own labels: clock
                // times every six hours, centred under their bar, in the
                // chart's label row.
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 3,
                  height: 18,
                  child: LayoutBuilder(
                    builder: (context, c) => Stack(
                      clipBehavior: Clip.none,
                      children: [
                        for (final h in const [0, 6, 12, 18])
                          Positioned(
                            left: c.maxWidth * (h + 0.5) / 24,
                            child: FractionalTranslation(
                              translation: const Offset(-0.5, 0),
                              child: Text(
                                formatHour(context, h),
                                maxLines: 1,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const Gap(Space.xs),
            Text(
              best == null
                  ? l10n.bestHoursEmpty
                  : l10n.bestHoursLine(
                      formatHour(context, best),
                      formatHour(context, best + 2),
                    ),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
