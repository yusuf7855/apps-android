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
import 'mood_face.dart';
import 'mood_style.dart';
import 'widgets.dart';

/// Streaks, weekly chart, trend, weekdays, distribution and — premium —
/// what lifts your mood and the 90-day / year views.
class InsightsPage extends ConsumerStatefulWidget {
  const InsightsPage({super.key});

  @override
  ConsumerState<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends ConsumerState<InsightsPage> {
  InsightRange _range = InsightRange.month;

  @override
  void initState() {
    super.initState();
    ref.track('insights_open');
    // Opening insights is a natural break: an allowed interstitial slot
    // (never on the check-in itself).
    ref.read(adsServiceProvider).onAction('insights_open');
  }

  void _select(InsightRange range, bool premium) {
    if (range != InsightRange.month && !premium) {
      context.push('/paywall?source=insights_range');
      return;
    }
    Haptics.selection();
    setState(() => _range = range);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = localeTag(context);
    final premium = ref.watch(premiumUnlockedProvider);
    final today = ref.watch(todayProvider);
    final all = ref.watch(allEntriesProvider);
    final days = ref.watch(daysProvider);
    final streak = ref.watch(streakProvider);
    final best = ref.watch(longestStreakProvider);
    final range = premium ? _range : InsightRange.month;
    final since = range.since(today);
    final entries = entriesSince(all, since);
    final rangeDays = [
      for (final d in days.values)
        if (!d.day.isBefore(since)) d,
    ];
    final average = averageMood(entries);
    final week = Dates.lastDays(7, end: today);
    final weekdays = weekdayAverages(rangeDays);
    final start = firstWeekday(context);
    final weekdayOrder = [for (var i = 0; i < 7; i++) (start - 1 + i) % 7 + 1];
    final bestWeekday = weekdays.entries.isEmpty
        ? null
        : weekdays.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
    final avgFormat = NumberFormat('0.0', locale);
    final byId = ref.watch(tagsByIdProvider);
    final impacts = tagImpacts(entries, knownTags: byId.keys.toSet());

    final tiles = [
      (
        const Text('🔥', style: TextStyle(fontSize: 20)),
        l10n.days(streak),
        l10n.statStreak,
      ),
      (
        const Text('🏆', style: TextStyle(fontSize: 20)),
        l10n.days(best),
        l10n.statBestStreak,
      ),
      (
        const Text('📝', style: TextStyle(fontSize: 20)),
        '${entries.length}',
        l10n.statCheckIns,
      ),
      (
        average == null
            ? const Text('🌱', style: TextStyle(fontSize: 20))
            : MoodFace(mood: average, size: 26, shadow: false),
        average == null ? '–' : formatAverage(context, average),
        l10n.statAverage,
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
                                InsightRange.month => l10n.rangeMonth,
                                InsightRange.quarter => l10n.rangeQuarter,
                                InsightRange.year => l10n.rangeYear,
                              }),
                              if (!premium && r != InsightRange.month) ...[
                                const Gap(4),
                                const Icon(Icons.lock_rounded, size: 14),
                              ],
                            ],
                          ),
                          selected: range == r,
                          onSelected: (_) => _select(r, premium),
                        ),
                      ),
                  ],
                ),
              ),
              const Gap(Space.md),
              if (all.isEmpty)
                EmptyState(
                  emoji: '🌱',
                  title: l10n.emptyInsightsTitle,
                  message: l10n.emptyInsightsBody,
                )
              else ...[
                // Rows of equal-height tiles that grow with the text size
                // (a fixed-ratio grid would clip large text).
                for (final row in [0, 2]) ...[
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
                                    .fadeIn(delay: (60 * i).ms)
                                    .slideY(begin: 0.1),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                SectionHeader(l10n.thisWeek),
                AppCard(
                  child: AnimatedBarChart(
                    height: 170,
                    maxValue: 5,
                    valueLabel: (v) => avgFormat.format(v),
                    bars: [
                      for (final d in week)
                        BarDatum(
                          label: DateFormat.E(locale).format(d),
                          value: days[Dates.dayKey(d)]?.average ?? 0,
                          highlight: Dates.isSameDay(d, today),
                        ),
                    ],
                  ),
                ),
                // The most personal insight (and the premium hook) comes
                // right after this week's chart.
                SectionHeader(l10n.liftsTitle),
                _TagImpacts(impacts: impacts, byId: byId, locked: !premium),
                SectionHeader(l10n.trendTitle),
                AppCard(
                  child: MoodLineChart(
                    key: ValueKey(range),
                    points: moodTrend(
                      days,
                      from: since,
                      to: today,
                      bucketDays: range.bucketDays,
                    ),
                  ),
                ),
                SectionHeader(l10n.weekdayTitle),
                AppCard(
                  child: AnimatedBarChart(
                    key: ValueKey('weekday-$range'),
                    height: 150,
                    maxValue: 5,
                    valueLabel: (v) => avgFormat.format(v),
                    bars: [
                      for (final w in weekdayOrder)
                        BarDatum(
                          label: DateFormat.E(locale).format(
                            Dates.addDays(Dates.startOfWeek(today), w - 1),
                          ),
                          value: weekdays[w] ?? 0,
                          highlight: w == bestWeekday,
                        ),
                    ],
                  ),
                ),
                SectionHeader(l10n.distributionTitle),
                AppCard(
                  child: MoodDistribution(counts: moodDistribution(entries)),
                ),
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

class _TagImpacts extends StatelessWidget {
  const _TagImpacts({
    required this.impacts,
    required this.byId,
    required this.locked,
  });

  final List<TagImpact> impacts;
  final Map<String, MoodTag> byId;
  final bool locked;

  /// Placeholder rows behind the frosted glass when there is no data yet.
  static const _sample = [
    TagImpact(tagId: 'sleep', withAverage: 4.2, withoutAverage: 3.3, count: 9),
    TagImpact(tagId: 'nature', withAverage: 4.1, withoutAverage: 3.4, count: 6),
    TagImpact(tagId: 'friends', withAverage: 4, withoutAverage: 3.5, count: 5),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final shown = impacts.isEmpty && locked ? _sample : impacts;
    final lifts = [
      for (final i in shown)
        if (i.delta >= 0.05) i,
    ];
    final lows = [
      for (final i in shown.reversed)
        if (i.delta <= -0.05) i,
    ];
    Widget rows(List<TagImpact> list) => Column(
      children: [
        for (final i in list.take(6))
          TagImpactRow(
            emoji: byId[i.tagId]?.emoji ?? '🏷️',
            label: byId[i.tagId] == null
                ? i.tagId
                : tagLabel(l10n, byId[i.tagId]!),
            impact: i,
          ),
      ],
    );
    final content = AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.liftsSubtitle, style: theme.textTheme.bodySmall),
          const Gap(Space.xs),
          if (lifts.isEmpty && lows.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.md),
              child: Text(
                l10n.liftsEmpty,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          rows(lifts),
          if (lows.isNotEmpty) ...[
            const Gap(Space.sm),
            Text(l10n.lowsTitle, style: theme.textTheme.titleSmall),
            rows(lows),
          ],
        ],
      ),
    );
    return LockedOverlay(
      locked: locked,
      title: l10n.liftsLockedTitle,
      body: l10n.liftsLockedBody,
      onUnlock: () => context.push('/paywall?source=insights_tags'),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: locked ? 230 : 0),
        child: content,
      ),
    );
  }
}
