import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/money.dart';
import '../data/period.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'entry_page.dart';
import 'format.dart';
import 'widgets.dart';

/// How many periods the chart shows.
const kChartPeriods = 6;

/// The stats always reach back a year (empty months included) and
/// further as long as there are entries.
const kStatsMinHistory = 12;

/// The first period the stats can go back to: the oldest entry's, or a
/// year before [current] when that is earlier. [current] itself without
/// any entries (nothing to browse).
BudgetPeriod earliestStatsPeriod(
  Iterable<Entry> entries,
  BudgetPeriod current,
) {
  DateTime? oldest;
  for (final e in entries) {
    if (oldest == null || e.day.isBefore(oldest)) oldest = e.day;
  }
  if (oldest == null) return current;
  final first = BudgetPeriod.of(oldest, current.startDay);
  final yearBack = current.shift(-(kStatsMinHistory - 1));
  return first.start.isBefore(yearBack.start) ? first : yearBack;
}

/// A month at a time (back through every month with entries): spent and
/// how it compares with the month before, the average per day, where the
/// money went by category, the last six months and the month's
/// transactions.
class StatsPage extends ConsumerStatefulWidget {
  const StatsPage({super.key});

  @override
  ConsumerState<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends ConsumerState<StatsPage> {
  /// 0 = the current period, −1 the one before…
  int _offset = 0;

  void _move(int delta) {
    Haptics.selection();
    setState(() => _offset += delta);
    ref.track('stats_period', {'back': -_offset});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final money = moneyOf(context, ref);
    final today = ref.watch(todayProvider);
    final entries = ref.watch(allEntriesProvider);
    final known = ref.watch(categoryIdsProvider);
    final byId = ref.watch(categoriesByIdProvider);
    final profile = ref.watch(profileProvider);
    final current = ref.watch(currentPeriodProvider);

    // Back a year at least, further while there are entries; never past
    // the current period.
    final maxBack = current.periodsSince(earliestStatsPeriod(entries, current));
    final offset = _offset.clamp(-maxBack, 0);
    final period = current.shift(offset);
    final canGoBack = offset > -maxBack;
    final canGoForward = offset < 0;
    final periodEmpty = !entries.any((e) => period.contains(e.day));

    final totals = ref.watch(periodTotalsProvider(period));
    // What this period counted down from: its income or the budget.
    final fromIncome = countsFromIncome(profile, totals.income);
    final base = budgetBase(profile, totals.income);
    // The dashed line is the monthly budget, so only while the period
    // counts down from it (incomes differ from month to month).
    final budgetLine = profile.hasBudget && !fromIncome;
    final comparison = comparePeriods(entries, period, today, known: known);
    final periods = period.lastPeriods(kChartPeriods);
    final series = spentPerPeriod(entries, periods);
    final biggest = totals.biggest;
    final biggestCategory = biggest == null ? null : byId[biggest.categoryId];
    final days = groupByDay(entries.where((e) => period.contains(e.day)));
    final items = <Object>[
      for (final d in days) ...[d, ...d.entries],
    ];

    final tiles = [
      StatTile(
        emoji: '📅',
        value: money.format(averagePerDay(totals.spent, period, today)),
        label: l10n.averagePerDay,
      ),
      StatTile(
        emoji: biggestCategory?.emoji ?? '🏷️',
        value: biggestCategory == null
            ? '–'
            : categoryName(l10n, biggestCategory),
        label: l10n.statBiggest,
      ),
      StatTile(
        emoji: '💰',
        value: money.format(totals.income),
        label: l10n.incomeThisMonth,
      ),
      StatTile(
        emoji: '🧾',
        value: '${totals.expenses}',
        label: l10n.statExpenses,
      ),
    ];

    // The last six months, the shown one highlighted (also above an
    // empty month, for context).
    final chart = <Widget>[
      SectionHeader(l10n.lastMonths),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AnimatedBarChart(
              key: ValueKey('chart-${period.key}'),
              height: 180,
              goal: budgetLine ? money.toMajor(profile.budget) : null,
              valueLabel: (v) => money.compact((v * money.scale).round()),
              bars: [
                for (final (i, p) in periods.indexed)
                  BarDatum(
                    label: periodShortLabel(context, p),
                    value: money.toMajor(series[i]),
                    highlight: p == period,
                  ),
              ],
            ),
            if (budgetLine) ...[
              const Gap(Space.xs),
              Text(
                l10n.chartLegend,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    ];

    return AppPage(
      title: l10n.statsTitle,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Gap(Space.xs),
                Row(
                  children: [
                    _PeriodArrow(
                      icon: Icons.chevron_left_rounded,
                      tooltip: l10n.previousPeriod,
                      onPressed: canGoBack ? () => _move(-1) : null,
                    ),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: Motion.fast,
                        child: Text(
                          periodLabel(context, period),
                          key: ValueKey(period.key),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                    ),
                    _PeriodArrow(
                      icon: Icons.chevron_right_rounded,
                      tooltip: l10n.nextPeriod,
                      onPressed: canGoForward ? () => _move(1) : null,
                    ),
                  ],
                ),
                const Gap(Space.md),
                if (entries.isEmpty)
                  EmptyState(
                    emoji: '📊',
                    title: l10n.emptyStatsTitle,
                    message: l10n.emptyStatsBody,
                  )
                else if (periodEmpty) ...[
                  EmptyState(
                    key: ValueKey('empty-${period.key}'),
                    emoji: '🗓️',
                    title: period == current
                        ? l10n.statsEmptyCurrentTitle
                        : l10n.statsEmptyPastTitle,
                    message: period == current
                        ? l10n.statsEmptyCurrentBody
                        : l10n.statsEmptyPastBody,
                  ),
                  ...chart,
                ] else ...[
                  _TotalCard(
                    key: ValueKey('total-${period.key}'),
                    totals: totals,
                    comparison: comparison,
                    base: base,
                    fromIncome: fromIncome,
                    money: money,
                  ),
                  const Gap(Space.sm),
                  TileRows(tiles: tiles),
                  SectionHeader(l10n.byCategory),
                  _CategoryBreakdown(
                    key: ValueKey('cats-${period.key}'),
                    totals: totals.categories,
                    byId: byId,
                    limits: ref.watch(categoryLimitsProvider),
                    money: money,
                  ),
                  ...chart,
                  if (items.isNotEmpty) SectionHeader(l10n.transactions),
                ],
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          sliver: SliverList.builder(
            itemCount: items.length,
            itemBuilder: (context, i) {
              final item = items[i];
              if (item is EntryDay) {
                return DayHeader(
                  key: ValueKey(item.key),
                  day: item,
                  today: today,
                  money: money,
                );
              }
              final e = item as Entry;
              return Padding(
                padding: const EdgeInsets.only(bottom: Space.xs),
                child: EntryTile(
                  key: ValueKey(e.id),
                  entry: e,
                  category: displayCategory(e, byId),
                  money: money,
                  onTap: () => openEntry(context, ref, entry: e),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// The period's total, its budget bar and the comparison with the month
/// before.
class _TotalCard extends StatelessWidget {
  const _TotalCard({
    super.key,
    required this.totals,
    required this.comparison,
    required this.base,
    required this.fromIncome,
    required this.money,
  });

  final PeriodTotals totals;
  final PeriodComparison comparison;

  /// The budget (or the period's income) it counted down from; 0 = none.
  final int base;
  final bool fromIncome;
  final Money money;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    final change = comparison.change;
    final rounded = change == null ? null : (change * 100).round();
    final (icon, text, color) = switch (rounded) {
      null => (
        Icons.hourglass_empty_rounded,
        l10n.compareNone,
        theme.colorScheme.onSurfaceVariant,
      ),
      0 => (
        Icons.drag_handle_rounded,
        l10n.compareSame,
        theme.colorScheme.onSurfaceVariant,
      ),
      < 0 => (
        Icons.south_east_rounded,
        l10n.compareLess(formatPercent(context, -change!)),
        brand.success,
      ),
      _ => (
        Icons.north_east_rounded,
        l10n.compareMore(formatPercent(context, change!)),
        brand.warning,
      ),
    };
    return AppCard(
      padding: const EdgeInsets.all(Space.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.spent,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          MoneyCount(
            minor: totals.spent,
            money: money,
            style: theme.textTheme.displaySmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          if (base > 0) ...[
            const Gap(Space.xs),
            ThinBar(value: totals.spent / base, color: brand.gradient.first),
            const Gap(Space.xxs),
            Text(
              fromIncome
                  ? l10n.ofIncome(money.format(base))
                  : l10n.ofBudget(money.format(base)),
              style: theme.textTheme.bodySmall,
            ),
          ],
          const Gap(Space.sm),
          Row(
            children: [
              Icon(icon, size: 18, color: color),
              const Gap(Space.xs),
              Expanded(
                child: Text(
                  text,
                  style: theme.textTheme.titleSmall?.copyWith(color: color),
                ),
              ),
            ],
          ),
          if (rounded != null && comparison.sameDays)
            Padding(
              padding: const EdgeInsets.only(left: 26),
              child: Text(
                l10n.compareSameDays,
                style: theme.textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}

/// A stacked bar of the whole period and a row per category: share,
/// amount and (premium) how it stands against its limit.
class _CategoryBreakdown extends StatelessWidget {
  const _CategoryBreakdown({
    super.key,
    required this.totals,
    required this.byId,
    required this.limits,
    required this.money,
  });

  final List<CategoryTotal> totals;
  final Map<String, Category> byId;
  final Map<String, int> limits;
  final Money money;

  /// "28% · ₺1.200 of ₺1.500" (the limit part with premium only).
  Widget _detail(BuildContext context, CategoryTotal t, int all) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final limit = limits[t.categoryId];
    final over = limit != null && t.amount > limit;
    return Text(
      [
        formatPercent(context, t.amount / all),
        if (limit != null)
          over
              ? l10n.overLimit(money.format(t.amount - limit))
              : l10n.ofLimit(money.format(t.amount), money.format(limit)),
      ].join(' · '),
      style: theme.textTheme.bodySmall?.copyWith(
        color: over ? BrandTheme.of(context).warning : null,
        fontWeight: over ? FontWeight.w700 : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    if (totals.isEmpty) {
      return AppCard(
        child: Text(
          l10n.byCategoryEmpty,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }
    final all = totals.fold(0, (sum, t) => sum + t.amount);
    final top = totals.first.amount;
    Category cat(CategoryTotal t) =>
        byId[t.categoryId] ?? kBuiltInCategories.last;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(Radii.pill),
            child: SizedBox(
              height: 14,
              child: Row(
                children: [
                  for (final t in totals)
                    Expanded(
                      flex: math.max(1, (t.amount * 1000 / all).round()),
                      child: Container(color: Color(cat(t).color)),
                    ),
                ],
              ),
            ),
          ).animate().fadeIn(duration: Motion.slow),
          const Gap(Space.md),
          for (final (i, t) in totals.indexed)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : Space.sm),
              child: Row(
                children: [
                  CategoryBubble(category: cat(t), size: 36),
                  const Gap(Space.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                categoryName(l10n, cat(t)),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall,
                              ),
                            ),
                            const Gap(Space.xs),
                            Text(
                              money.format(t.amount),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Gap(Space.xxs),
                        ThinBar(
                          value: t.amount / top,
                          color: Color(cat(t).color),
                          delay: i * 0.06,
                        ),
                        const Gap(2),
                        _detail(context, t, all),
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

/// ‹ or › next to the period: faded and inert at either end (the core's
/// round button looks the same whether it can be tapped or not).
class _PeriodArrow extends StatelessWidget {
  const _PeriodArrow({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      child: AnimatedOpacity(
        duration: Motion.fast,
        opacity: enabled ? 1 : 0.3,
        child: CircleIconButton(
          icon: icon,
          tooltip: tooltip,
          onPressed: onPressed,
        ),
      ),
    );
  }
}
