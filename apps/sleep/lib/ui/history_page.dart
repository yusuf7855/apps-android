import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'format.dart';
import 'night_sheet.dart';
import 'widgets.dart';

/// This week against the goal, then every night (never locked): tap to
/// edit, or log a missed one.
class HistoryPage extends ConsumerWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = localeTag(context);
    final today = ref.watch(todayProvider);
    final nights = ref.watch(pastNightsProvider);
    final days = ref.watch(daysProvider);
    final profile = ref.watch(profileProvider);
    final week = Dates.lastDays(7, end: today);
    final stats = statsFor(
      days,
      from: week.first,
      to: today,
      goalMinutes: profile.goalMinutes,
    );

    Future<void> add() async {
      await logNight(
        context,
        ref,
        wakeDay: missedNightDay(
          DateTime.now(),
          loggedToday: ref.read(lastNightProvider) != null,
          loggedDays: ref.read(daysProvider).keys.toSet(),
        ),
      );
    }

    return AppPage(
      title: l10n.historyTitle,
      actions: [
        IconButton.filledTonal(
          tooltip: l10n.logNight,
          onPressed: add,
          icon: const Icon(Icons.add_rounded),
        ),
      ],
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          sliver: SliverList.list(
            children: [
              SectionHeader(l10n.thisWeek),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AnimatedBarChart(
                      height: 180,
                      goal: profile.goalMinutes / 60,
                      maxValue: 10,
                      valueLabel: (v) =>
                          l10n.hoursValue(formatHours(context, v)),
                      bars: [
                        for (final d in week)
                          BarDatum(
                            label: DateFormat.E(locale).format(d),
                            value:
                                (days[Dates.dayKey(d)]?.total.inMinutes ?? 0) /
                                60,
                            highlight:
                                days[Dates.dayKey(d)]?.metGoal(
                                  profile.goalMinutes,
                                ) ??
                                false,
                          ),
                      ],
                    ),
                    const Gap(Space.xs),
                    Text(
                      stats.average == null
                          ? l10n.goalLine(formatDuration(l10n, profile.goal))
                          : l10n.weekSummary(
                              formatDuration(l10n, stats.average!),
                              stats.goalMet,
                              stats.days,
                            ),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              SectionHeader(l10n.nightsTitle),
              if (nights.isEmpty)
                EmptyState(
                  emoji: '🌙',
                  title: l10n.emptyHistoryTitle,
                  message: l10n.emptyHistoryBody,
                  actionLabel: l10n.logNight,
                  onAction: add,
                ),
            ],
          ),
        ),
        if (nights.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: Space.page),
            sliver: SliverList.separated(
              itemCount: nights.length,
              separatorBuilder: (_, _) => const Gap(Space.xs),
              itemBuilder: (context, i) => NightTile(
                key: ValueKey(nights[i].id),
                night: nights[i],
                goalMinutes: profile.goalMinutes,
                onTap: () => editNight(context, ref, nights[i]),
              ).animate().fadeIn(delay: Motion.stagger * i.clamp(0, 8)),
            ),
          ),
      ],
    );
  }
}
