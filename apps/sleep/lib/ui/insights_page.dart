import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'charts.dart';
import 'format.dart';
import 'moon.dart';
import 'widgets.dart';

/// "What affects your sleep" looks at this many days (more nights, steadier
/// patterns than the selected range).
const kImpactDays = 90;

/// Averages, consistency, sleep debt, streaks, durations against the goal,
/// bed/wake times and — premium — what affects your sleep and the 30/90-day
/// ranges.
class InsightsPage extends ConsumerStatefulWidget {
  const InsightsPage({super.key});

  @override
  ConsumerState<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends ConsumerState<InsightsPage> {
  InsightRange _range = InsightRange.week;

  @override
  void initState() {
    super.initState();
    ref.track('insights_open');
    // Opening insights is a natural break: an allowed interstitial slot
    // (never on logging a night).
    ref.read(adsServiceProvider).onAction('insights_open');
  }

  void _select(InsightRange range) {
    if (!ref.read(rangeUnlockedProvider(range))) {
      context.push('/paywall?source=insights_range');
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
    final days = ref.watch(daysProvider);
    final nights = ref.watch(pastNightsProvider);
    final profile = ref.watch(profileProvider);
    final streak = ref.watch(loggedStreakProvider);
    final impactsUnlocked = ref.watch(impactsUnlockedProvider);
    final range = ref.watch(rangeUnlockedProvider(_range))
        ? _range
        : InsightRange.week;
    final since = range.since(today);
    final stats = statsFor(
      days,
      from: since,
      to: today,
      goalMinutes: profile.goalMinutes,
    );
    final buckets = durationBuckets(
      days,
      from: since,
      to: today,
      bucketDays: range.bucketDays,
    );
    final windowDays = range == InsightRange.week
        ? Dates.lastDays(7, end: today)
        : Dates.lastDays(14, end: today);
    final impacts = tagImpacts(
      nightsSince(nights, Dates.addDays(today, -(kImpactDays - 1))),
    );

    final tiles = [
      (
        const Text('⏱️', style: TextStyle(fontSize: 20)),
        stats.average == null ? '–' : formatDuration(l10n, stats.average!),
        l10n.statAverage,
      ),
      (
        stats.quality == null
            ? const Text('🌙', style: TextStyle(fontSize: 20))
            : QualityMoon(quality: stats.quality!, size: 26, glow: false),
        stats.quality == null ? '–' : formatAverage(context, stats.quality!),
        l10n.statQuality,
      ),
      (
        const Text('🎯', style: TextStyle(fontSize: 20)),
        stats.spread == null ? '–' : l10n.plusMinusMinutes(stats.spread!),
        l10n.statConsistency,
      ),
      (
        const Text('💤', style: TextStyle(fontSize: 20)),
        stats.days == 0 ? '–' : formatDuration(l10n, stats.debt),
        l10n.statDebt,
      ),
      (
        const Text('🔥', style: TextStyle(fontSize: 20)),
        l10n.nights(streak),
        l10n.statStreak,
      ),
      (
        const Text('✅', style: TextStyle(fontSize: 20)),
        stats.days == 0 ? '–' : '${stats.goalMet}/${stats.days}',
        l10n.statGoalMet,
      ),
    ];

    return AppPage(
      title: l10n.insightsTitle,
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
                    for (final r in InsightRange.values)
                      Padding(
                        padding: const EdgeInsets.only(right: Space.xs),
                        child: ChoiceChip(
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(switch (r) {
                                InsightRange.week => l10n.rangeWeek,
                                InsightRange.month => l10n.rangeMonth,
                                InsightRange.quarter => l10n.rangeQuarter,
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
              if (nights.isEmpty)
                EmptyState(
                  emoji: '🌙',
                  title: l10n.emptyInsightsTitle,
                  message: l10n.emptyInsightsBody,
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
                                      leading: tiles[i].$1,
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
                SectionHeader(l10n.durationTitle),
                AppCard(
                  child: AnimatedBarChart(
                    key: ValueKey(range),
                    height: 180,
                    goal: profile.goalMinutes / 60,
                    maxValue: 10,
                    valueLabel: range == InsightRange.week
                        ? (v) => l10n.hoursValue(formatHours(context, v))
                        : null,
                    bars: [
                      for (final (i, b) in buckets.indexed)
                        BarDatum(
                          label: switch (range) {
                            InsightRange.week => DateFormat.E(
                              locale,
                            ).format(b.start),
                            InsightRange.month =>
                              i % 7 == (buckets.length - 1) % 7
                                  ? '${b.start.day}'
                                  : '',
                            InsightRange.quarter =>
                              i % 4 == (buckets.length - 1) % 4
                                  ? DateFormat.MMMd(locale).format(b.start)
                                  : '',
                          },
                          value: b.hours ?? 0,
                          highlight:
                              b.hours != null &&
                              b.hours! * 60 >= profile.goalMinutes,
                        ),
                    ],
                  ),
                ),
                SectionHeader(l10n.windowTitle),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SleepWindowChart(
                        key: ValueKey('window-$range'),
                        targetBed: profile.bedtimeMinutes,
                        targetWake: profile.wakeMinutes,
                        windows: [
                          for (final d in windowDays)
                            (day: d, night: days[Dates.dayKey(d)]?.main),
                        ],
                      ),
                      if (stats.bedtime != null) ...[
                        const Gap(Space.sm),
                        Text(
                          l10n.usuallyBedWake(
                            formatClock(context, stats.bedtime!),
                            formatClock(context, stats.wake!),
                          ),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
                SectionHeader(l10n.affectsTitle),
                _Impacts(impacts: impacts, locked: !impactsUnlocked),
              ],
              const Gap(Space.lg),
              const DisclaimerCard(),
            ],
          ),
        ),
      ],
    );
  }
}

class _Impacts extends StatelessWidget {
  const _Impacts({required this.impacts, required this.locked});

  final List<TagImpact> impacts;
  final bool locked;

  /// Placeholder rows behind the frosted glass when there is no data yet.
  static const _sample = [
    TagImpact(
      tagId: 'exercise',
      count: 9,
      qualityWith: 4.1,
      qualityWithout: 3.4,
      durationWith: Duration(hours: 7, minutes: 40),
      durationWithout: Duration(hours: 7, minutes: 10),
    ),
    TagImpact(
      tagId: 'caffeine',
      count: 7,
      qualityWith: 2.8,
      qualityWithout: 3.7,
      durationWith: Duration(hours: 6, minutes: 35),
      durationWithout: Duration(hours: 7, minutes: 20),
    ),
    TagImpact(
      tagId: 'screen',
      count: 8,
      qualityWith: 3.0,
      qualityWithout: 3.6,
      durationWith: Duration(hours: 6, minutes: 50),
      durationWithout: Duration(hours: 7, minutes: 15),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    // Locked: a short teaser (real rows when there are some).
    final shown = locked
        ? (impacts.isEmpty ? _sample : impacts.take(3).toList())
        : impacts;
    double score(TagImpact i) =>
        (i.qualityDelta ?? 0) + i.durationDelta.inMinutes / 120;
    final helps = [
      for (final i in shown)
        if (score(i) >= 0.05) i,
    ];
    final hurts = [
      for (final i in shown.reversed)
        if (score(i) <= -0.05) i,
    ];
    final content = AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.affectsSubtitle(kImpactDays),
            style: theme.textTheme.bodySmall,
          ),
          if (helps.isEmpty && hurts.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.md),
              child: Text(
                l10n.affectsEmpty,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          if (hurts.isNotEmpty) ...[
            const Gap(Space.sm),
            Text(l10n.affectsWorse, style: theme.textTheme.titleSmall),
            for (final i in hurts) ImpactRow(impact: i),
          ],
          if (helps.isNotEmpty) ...[
            const Gap(Space.sm),
            Text(l10n.affectsBetter, style: theme.textTheme.titleSmall),
            for (final i in helps) ImpactRow(impact: i),
          ],
        ],
      ),
    );
    return LockedOverlay(
      locked: locked,
      title: l10n.affectsLockedTitle,
      body: l10n.affectsLockedBody,
      onUnlock: () => context.push('/paywall?source=insights_tags'),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: locked ? 250 : 0),
        child: content,
      ),
    );
  }
}
