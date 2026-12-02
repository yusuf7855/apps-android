import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/habit.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'habit_actions.dart';
import 'stat_grid.dart';

class HabitDetailPage extends ConsumerStatefulWidget {
  const HabitDetailPage({super.key, required this.habitId});

  final String habitId;

  @override
  ConsumerState<HabitDetailPage> createState() => _HabitDetailPageState();
}

class _HabitDetailPageState extends ConsumerState<HabitDetailPage> {
  @override
  void initState() {
    super.initState();
    ref.read(adsServiceProvider).onAction('habit_detail');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final core = CoreLocalizations.of(context);
    final habits = ref.watch(allHabitsProvider).value ?? const <Habit>[];
    final habit = habits.where((h) => h.id == widget.habitId).firstOrNull;
    if (habit == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final stats = ref.watch(habitStatsProvider(habit.id));
    final counts =
        ref.watch(habitLogsProvider).value?[habit.id] ?? const <String, int>{};
    final today = ref.watch(todayProvider);
    final color = Color(habit.color);
    final theme = Theme.of(context);

    final tiles = [
      _StatTile(
        emoji: '🔥',
        label: l10n.currentStreak,
        value: stats.currentStreak,
        formatter: (v) => l10n.days(v.round()),
        color: color,
      ),
      _StatTile(
        emoji: '🏆',
        label: l10n.bestStreak,
        value: stats.bestStreak,
        formatter: (v) => l10n.days(v.round()),
        color: color,
      ),
      _StatTile(
        emoji: '🎯',
        label: l10n.successRate,
        value: (stats.rate30 * 100).round(),
        formatter: (v) => formatPercent(context, v / 100),
        color: color,
      ),
      _StatTile(
        emoji: '✅',
        label: l10n.totalDone,
        value: stats.totalCompletions,
        formatter: (v) => formatCount(context, v),
        color: color,
      ),
    ];

    return Scaffold(
      bottomNavigationBar: const BannerAdSlot(placement: 'habit_detail'),
      body: AuroraBackground(
        child: CustomScrollView(
          slivers: [
            SliverSafeArea(
              bottom: false,
              sliver: SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Space.sm,
                    Space.xs,
                    Space.sm,
                    0,
                  ),
                  child: Row(
                    children: [
                      CircleIconButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: MaterialLocalizations.of(context)
                            .backButtonTooltip,
                        onPressed: () => context.pop(),
                      ),
                      const Spacer(),
                      CircleIconButton(
                        icon: Icons.edit_rounded,
                        tooltip: core.commonEdit,
                        onPressed: () =>
                            context.push('/habit/${habit.id}/edit'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: Space.page),
              sliver: SliverList.list(
                children: [
                  const Gap(Space.md),
                  Row(
                    children: [
                      IconBubble(emoji: habit.emoji, color: color, size: 64),
                      const Gap(Space.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              habit.name,
                              style: theme.textTheme.headlineSmall,
                            ),
                            Text(
                              l10n.timesPerDay(habit.goal),
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ).animate().fadeIn().slideY(begin: 0.1),
                  const Gap(Space.lg),
                  StatGrid(
                    children: [
                      for (var i = 0; i < tiles.length; i++)
                        tiles[i]
                            .animate()
                            .fadeIn(delay: (80 * i).ms)
                            .scaleXY(begin: 0.92, curve: Motion.emphasized),
                    ],
                  ),
                  SectionHeader(l10n.history),
                  AppCard(
                    child: HabitHeatmap(
                      habit: habit,
                      counts: counts,
                      today: today,
                    ),
                  ),
                  SectionHeader(l10n.bestDays),
                  AppCard(
                    child: _WeekdayChart(
                      habit: habit,
                      counts: counts,
                      today: today,
                    ),
                  ),
                  const Gap(Space.xl),
                  OutlinedButton.icon(
                    onPressed: () async {
                      if (habit.archived) {
                        await ref
                            .read(habitRepositoryProvider)
                            .save(habit.copyWith(archived: false));
                      } else {
                        // Says so, with Undo, on the screen below.
                        await archiveHabit(context, ref, habit);
                      }
                      if (context.mounted) context.pop();
                    },
                    icon: Icon(
                      habit.archived
                          ? Icons.unarchive_rounded
                          : Icons.archive_rounded,
                    ),
                    label: Text(habit.archived ? l10n.unarchive : l10n.archive),
                  ),
                  const Gap(Space.xxl),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.emoji,
    required this.label,
    required this.value,
    required this.color,
    this.formatter,
  });

  final String emoji;
  final String label;
  final int value;
  final Color color;
  final String Function(num)? formatter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(Space.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const Gap(Space.xs),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: AnimatedCount(
                  value: value,
                  format: formatter,
                  style: theme.textTheme.headlineSmall?.copyWith(color: color),
                ),
              ),
              Text(
                label,
                style: theme.textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// GitHub-style contribution heatmap of the last [weeks] weeks, revealed
/// with a left-to-right wave.
class HabitHeatmap extends StatelessWidget {
  const HabitHeatmap({
    super.key,
    required this.habit,
    required this.counts,
    required this.today,
    this.weeks = 17,
  });

  final Habit habit;
  final Map<String, int> counts;
  final DateTime today;
  final int weeks;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final start = Dates.addDays(Dates.startOfWeek(today), -(weeks - 1) * 7);
    final color = Color(habit.color);

    final monthLabels = <int, String>{};
    for (var w = 0; w < weeks; w++) {
      final first = Dates.addDays(start, w * 7);
      final prev = Dates.addDays(first, -7);
      if (w == 0 || first.month != prev.month) {
        monthLabels[w] = DateFormat.MMM(locale).format(first);
      }
    }
    final labelStyle = theme.textTheme.labelSmall;
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 3.0;
        final cell = (constraints.maxWidth - gap * (weeks - 1)) / weeks;
        final placed = placeMonthLabels([
          for (final e in monthLabels.entries)
            (
              x: e.key * (cell + gap),
              width: (TextPainter(
                text: TextSpan(text: e.value, style: labelStyle),
                textDirection: direction,
                textScaler: scaler,
                maxLines: 1,
              )..layout()).width,
              text: e.value,
            ),
        ], maxWidth: constraints.maxWidth);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: scaler.scale(16),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  for (final l in placed)
                    Positioned(
                      left: l.x,
                      child: Text(l.text, maxLines: 1, style: labelStyle),
                    ),
                ],
              ),
            ),
            const Gap(Space.xxs),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 1100),
              curve: Curves.easeOutCubic,
              builder: (context, t, _) => CustomPaint(
                size: Size(constraints.maxWidth, cell * 7 + gap * 6),
                painter: _HeatmapPainter(
                  start: start,
                  today: today,
                  weeks: weeks,
                  cell: cell,
                  gap: gap,
                  progress: t,
                  color: color,
                  empty: theme.colorScheme.onSurface.withValues(alpha: 0.06),
                  intensity: (day) {
                    final c = counts[Dates.dayKey(day)] ?? 0;
                    return c == 0 ? 0 : math.min(1, c / habit.goal);
                  },
                ),
              ),
            ),
            const Gap(Space.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(l10n.less, style: theme.textTheme.labelSmall),
                const Gap(Space.xxs),
                for (final a in [0.06, 0.35, 0.65, 1.0])
                  Container(
                    width: 12,
                    height: 12,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: a == 0.06
                          ? theme.colorScheme.onSurface.withValues(alpha: a)
                          : color.withValues(alpha: a),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                const Gap(Space.xxs),
                Text(l10n.more, style: theme.textTheme.labelSmall),
              ],
            ),
          ],
        );
      },
    );
  }
}

typedef MonthLabel = ({double x, double width, String text});

/// Month names over the heatmap's weeks, left to right: none runs past
/// [maxWidth] (it moves left) or over the one before it (it is dropped).
/// The first label marks a partial month, so it gives way to the next.
List<MonthLabel> placeMonthLabels(
  List<MonthLabel> labels, {
  required double maxWidth,
  double spacing = 4,
}) {
  final out = <MonthLabel>[];
  for (final (i, l) in labels.indexed) {
    final x = math.max(0.0, math.min(l.x, maxWidth - l.width));
    if (i == 0 && labels.length > 1 && x + l.width + spacing > labels[1].x) {
      continue;
    }
    if (out.isNotEmpty && x < out.last.x + out.last.width + spacing) continue;
    out.add((x: x, width: l.width, text: l.text));
  }
  return out;
}

class _HeatmapPainter extends CustomPainter {
  _HeatmapPainter({
    required this.start,
    required this.today,
    required this.weeks,
    required this.cell,
    required this.gap,
    required this.progress,
    required this.color,
    required this.empty,
    required this.intensity,
  });

  final DateTime start;
  final DateTime today;
  final int weeks;
  final double cell;
  final double gap;
  final double progress;
  final Color color;
  final Color empty;
  final double Function(DateTime day) intensity;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final radius = Radius.circular(math.max(2, cell * 0.22));
    for (var w = 0; w < weeks; w++) {
      final reveal = (progress * (weeks + 4) - w).clamp(0.0, 1.0);
      if (reveal <= 0) continue;
      for (var d = 0; d < 7; d++) {
        final day = Dates.addDays(start, w * 7 + d);
        if (day.isAfter(today)) continue;
        final v = intensity(day);
        final base = v == 0 ? empty : color.withValues(alpha: 0.25 + 0.75 * v);
        paint.color = base.withValues(alpha: base.a * reveal);
        final rect = Rect.fromLTWH(
          w * (cell + gap),
          d * (cell + gap),
          cell,
          cell,
        );
        canvas.drawRRect(RRect.fromRectAndRadius(rect, radius), paint);
        if (Dates.isSameDay(day, today)) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect.deflate(0.75), radius),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5
              ..color = color.withValues(alpha: reveal),
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_HeatmapPainter old) =>
      old.progress != progress || old.color != color || old.today != today;
}

class _WeekdayChart extends StatelessWidget {
  const _WeekdayChart({
    required this.habit,
    required this.counts,
    required this.today,
  });

  final Habit habit;
  final Map<String, int> counts;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final scheduled = List.filled(8, 0);
    final done = List.filled(8, 0);
    final start = Dates.dateOnly(habit.createdAt);
    for (
      var d = start.isAfter(Dates.addDays(today, -180))
          ? start
          : Dates.addDays(today, -180);
      !d.isAfter(today);
      d = Dates.addDays(d, 1)
    ) {
      final isDone = (counts[Dates.dayKey(d)] ?? 0) >= habit.goal;
      if (habit.isScheduledOn(d) || isDone) {
        scheduled[d.weekday]++;
        if (isDone) done[d.weekday]++;
      }
    }
    final rates = [
      for (var w = 1; w <= 7; w++)
        scheduled[w] == 0 ? 0.0 : done[w] / scheduled[w],
    ];
    final best = rates.reduce(math.max);
    return AnimatedBarChart(
      height: 150,
      maxValue: 1,
      valueLabel: (v) => formatPercent(context, v),
      bars: [
        for (var w = 1; w <= 7; w++)
          BarDatum(
            label: DateFormat.E(locale).format(DateTime(2024, 1, w)),
            value: rates[w - 1],
            highlight: best > 0 && rates[w - 1] == best,
          ),
      ],
    );
  }
}
