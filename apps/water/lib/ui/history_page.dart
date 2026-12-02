import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'stat_grid.dart';

class HistoryPage extends ConsumerStatefulWidget {
  const HistoryPage({super.key});

  @override
  ConsumerState<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends ConsumerState<HistoryPage> {
  @override
  void initState() {
    super.initState();
    // Opening history is a natural break: allowed interstitial slot.
    ref.read(adsServiceProvider).onAction('history_open');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final profile = ref.watch(currentProfileProvider);
    final totals = ref.watch(dailyTotalsProvider);
    final today = ref.watch(todayProvider);
    final isPremium = ref.watch(premiumUnlockedProvider);
    String vol(int ml) => formatVolume(ml, profile.unit, locale);

    final week = Dates.lastDays(7, end: today);
    final month = Dates.lastDays(30, end: today);
    final monthValues = [for (final d in month) totals[Dates.dayKey(d)] ?? 0];
    final tracked = monthValues.where((v) => v > 0).toList();
    final average = tracked.isEmpty
        ? 0
        : (tracked.reduce((a, b) => a + b) / tracked.length).round();
    final goalDays = monthValues.where((v) => v >= profile.goalMl).length;
    final best = monthValues.fold<int>(0, math.max);
    final streak = goalStreak(totals, profile.goalMl, today);

    // Nothing logged yet: a dash, not an average of "0 ml".
    final tiles = [
      ('📊', l10n.average, tracked.isEmpty ? '–' : vol(average)),
      ('🎯', l10n.goalDays, '$goalDays'),
      ('🔥', l10n.streak, l10n.days(streak)),
      ('🏆', l10n.bestDay, best == 0 ? '–' : vol(best)),
    ];

    return AppPage(
      title: l10n.historyTitle,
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
                            child: Text(
                              tiles[i].$3,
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
                  height: 180,
                  goal: profile.goalMl.toDouble(),
                  valueLabel: (v) => vol(v.round()),
                  bars: [
                    for (final d in week)
                      BarDatum(
                        label: DateFormat.E(locale).format(d),
                        value: (totals[Dates.dayKey(d)] ?? 0).toDouble(),
                        highlight: Dates.isSameDay(d, today),
                      ),
                  ],
                ),
              ),
              SectionHeader(l10n.trendTitle),
              PremiumLock(
                locked: !isPremium,
                label: l10n.unlockStats,
                onUnlock: () => context.push('/paywall?source=history_trend'),
                child: AppCard(
                  child: AnimatedBarChart(
                    height: 150,
                    goal: profile.goalMl.toDouble(),
                    bars: [
                      for (var i = 0; i < month.length; i++)
                        BarDatum(
                          label: i % 7 == 0 ? '${month[i].day}' : '',
                          value: monthValues[i].toDouble(),
                          highlight: monthValues[i] >= profile.goalMl,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
