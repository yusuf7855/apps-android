import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';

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

    final tiles = [
      ('📊', l10n.average, vol(average)),
      ('🎯', l10n.goalDays, '$goalDays'),
      ('🔥', l10n.streak, l10n.days(streak)),
      ('🏆', l10n.bestDay, vol(best)),
    ];

    return AppPage(
      title: l10n.historyTitle,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          sliver: SliverList.list(
            children: [
              const Gap(Space.md),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: Space.sm,
                crossAxisSpacing: Space.sm,
                childAspectRatio: 1.6,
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
                          FittedBox(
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
              _Locked(
                locked: !isPremium,
                label: l10n.unlockStats,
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

class _Locked extends StatelessWidget {
  const _Locked({
    required this.locked,
    required this.label,
    required this.child,
  });

  final bool locked;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!locked) return child;
    return ClipRRect(
      borderRadius: Radii.lgAll,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
            child: IgnorePointer(child: child),
          ),
          Pressable(
            onTap: () => context.push('/paywall?source=history_trend'),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: BrandTheme.of(context).linearGradient,
                borderRadius: BorderRadius.circular(Radii.pill),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Space.lg,
                  vertical: Space.sm,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.lock_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                    const Gap(Space.xs),
                    Text(
                      label,
                      style: Theme.of(context).textTheme.labelLarge
                          ?.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
