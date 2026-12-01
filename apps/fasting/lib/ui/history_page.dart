import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'edit_fast_sheet.dart';
import 'format.dart';
import 'widgets.dart';

class HistoryPage extends ConsumerStatefulWidget {
  const HistoryPage({super.key});

  @override
  ConsumerState<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends ConsumerState<HistoryPage> {
  StatsRange _range = StatsRange.week;

  @override
  void initState() {
    super.initState();
    // Opening history is a natural break: allowed interstitial slot.
    ref.read(adsServiceProvider).onAction('history_open');
  }

  void _select(StatsRange range, bool premium) {
    if (range != StatsRange.week && !premium) {
      context.push('/paywall?source=history_range');
      return;
    }
    Haptics.selection();
    setState(() => _range = range);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final past = ref.watch(pastFastsProvider);
    final premium = ref.watch(premiumUnlockedProvider);
    final today = ref.watch(todayProvider);
    final plan = ref.watch(activePlanProvider);
    final streak = ref.watch(streakProvider);
    final range = premium ? _range : StatsRange.week;
    final stats = statsFor(past, since: range.since(today));
    final perDay = longestPerDay(past);
    final completedDays = {
      for (final f in past)
        if (f.completed) f.dayKey!,
    };
    final chartDays = range == StatsRange.week ? 7 : 30;
    final days = Dates.lastDays(chartDays, end: today);
    final hoursFormat = NumberFormat('0.#', locale);
    String duration(Duration d) =>
        d == Duration.zero ? '–' : formatDuration(l10n, d);

    final tiles = [
      ('🔥', l10n.statStreak, l10n.days(streak)),
      ('🏆', l10n.statLongest, duration(stats.longest)),
      ('⏱️', l10n.statAverage, duration(stats.average)),
      (
        '🎯',
        l10n.statSuccess,
        stats.count == 0
            ? '–'
            : '${formatPercent(context, stats.successRate)} '
                  '(${stats.completed}/${stats.count})',
      ),
    ];

    return AppPage(
      title: l10n.historyTitle,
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
                                StatsRange.all => l10n.rangeAll,
                              }),
                              if (!premium && r != StatsRange.week) ...[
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
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: Space.sm,
                crossAxisSpacing: Space.sm,
                childAspectRatio: 1.45,
                children: [
                  for (final (i, tile) in tiles.indexed)
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(
                        Space.md,
                        Space.sm,
                        Space.md,
                        Space.sm,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            tile.$1,
                            style: const TextStyle(fontSize: 20, height: 1.2),
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              tile.$3,
                              style: theme.textTheme.headlineSmall,
                            ),
                          ),
                          Text(
                            tile.$2,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: (60 * i).ms).slideY(begin: 0.1),
                ],
              ),
              SectionHeader(
                chartDays == 7 ? l10n.lastSevenDays : l10n.lastThirtyDays,
              ),
              AppCard(
                child: AnimatedBarChart(
                  key: ValueKey(chartDays),
                  height: 180,
                  goal: plan.fastHours.toDouble(),
                  valueLabel: chartDays == 7
                      ? (v) => l10n.hoursValue(hoursFormat.format(v))
                      : null,
                  bars: [
                    for (final (i, d) in days.indexed)
                      BarDatum(
                        label: chartDays == 7
                            ? DateFormat.E(locale).format(d)
                            : (i % 7 == 0 ? '${d.day}' : ''),
                        value: (perDay[Dates.dayKey(d)]?.inMinutes ?? 0) / 60,
                        highlight: completedDays.contains(Dates.dayKey(d)),
                      ),
                  ],
                ),
              ),
              SectionHeader(l10n.fastsTitle),
              if (past.isEmpty)
                EmptyState(
                  emoji: '⏳',
                  title: l10n.emptyHistoryTitle,
                  message: l10n.emptyHistoryBody,
                ),
            ],
          ),
        ),
        if (past.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: Space.page),
            sliver: SliverList.separated(
              itemCount: past.length,
              separatorBuilder: (_, _) => const Gap(Space.xs),
              itemBuilder: (context, i) => FastTile(
                key: ValueKey(past[i].id),
                fast: past[i],
                onTap: () => editFast(context, ref, past[i]),
              ).animate().fadeIn(delay: Motion.stagger * i.clamp(0, 8)),
            ),
          ),
      ],
    );
  }
}
