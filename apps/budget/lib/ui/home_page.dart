import 'package:app_core/app_core.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/money.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'budget_settings_section.dart';
import 'entry_page.dart';
import 'format.dart';
import 'widgets.dart';

/// This month: spent against the budget, what is left per day, today's
/// spending and the month's transactions by day. The button adds an
/// expense.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  // Toasts from this page show in its own Scaffold, so they push the add
  // button up instead of covering it (the shell's Scaffold would show
  // them over it).
  @override
  Widget build(BuildContext context) =>
      const ScaffoldMessenger(child: _HomeBody());
}

/// Room the add button takes at the bottom of the list (its height, its
/// margin and a gap): a row scrolled into view sits above it.
const kFabClearance = 56.0 + 16 + Space.sm;

class _HomeBody extends ConsumerStatefulWidget {
  const _HomeBody();

  @override
  ConsumerState<_HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends ConsumerState<_HomeBody> {
  final _scroll = ScrollController();
  final _savedKey = GlobalKey();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Scrolls the row just saved into view above the add button (or below
  /// the top edge), once the list shows it.
  void _revealSaved([int tries = 0]) {
    if (!mounted) return;
    final row = _savedKey.currentContext?.findRenderObject();
    if (row is! RenderBox || !row.attached || !_scroll.hasClients) {
      if (tries < 30) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _revealSaved(tries + 1),
        );
        WidgetsBinding.instance.scheduleFrame();
      }
      return;
    }
    final viewport = RenderAbstractViewport.of(row);
    final position = _scroll.position;
    // The least scroll that lifts the row clear of the button, and the
    // most that still shows its top (with its day header).
    final aboveButton =
        viewport.getOffsetToReveal(row, 1).offset + kFabClearance;
    final belowTop = viewport.getOffsetToReveal(row, 0).offset - Space.xxxl;
    final target = position.pixels < aboveButton
        ? aboveButton
        : position.pixels > belowTop
        ? belowTop
        : null;
    if (target == null) return;
    position.animateTo(
      target.clamp(position.minScrollExtent, position.maxScrollExtent),
      duration: Motion.slow,
      curve: Motion.standard,
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<String?>(justSavedProvider, (_, id) {
      if (id != null) _revealSaved();
    });
    final justSaved = ref.watch(justSavedProvider);
    final l10n = AppLocalizations.of(context);
    final money = moneyOf(context, ref);
    final today = ref.watch(todayProvider);
    final period = ref.watch(currentPeriodProvider);
    final hasEntries = ref.watch(allEntriesProvider).isNotEmpty;
    final days = ref.watch(currentDaysProvider);
    final totals = ref.watch(currentTotalsProvider);
    // Income logged but "left" counts down from the budget: what came in
    // and what is left of it still deserve a look.
    final incomeTiles =
        totals.income > 0 && !ref.watch(profileProvider).incomeBased;
    final byId = ref.watch(categoriesByIdProvider);

    // Day headers and entries in one lazy list.
    final items = <Object>[
      for (final d in days) ...[d, ...d.entries],
    ];

    return AppPage(
      controller: _scroll,
      overline: l10n.homeOverline,
      title: periodLabel(context, period),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add',
        onPressed: () => openEntry(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.addExpense),
      ).animate().scale(delay: 200.ms, duration: Motion.normal),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          // One box, not a lazy list: lazily built cards of changing
          // heights make the viewport's scroll corrections loop.
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Gap(Space.xs),
                const _SummaryCard()
                    .animate()
                    .fadeIn(duration: Motion.slow)
                    .slideY(begin: 0.06),
                const Gap(Space.sm),
                TileRows(
                  tiles: [
                    StatTile(
                      emoji: '🗓️',
                      value: money.format(ref.watch(spentTodayProvider)),
                      label: l10n.spentToday,
                    ),
                    StatTile(
                      emoji: '📆',
                      value: money.format(ref.watch(spentThisWeekProvider)),
                      label: l10n.spentThisWeek,
                    ),
                    if (incomeTiles) ...[
                      StatTile(
                        emoji: '💰',
                        value: money.format(totals.income),
                        label: l10n.incomeThisMonth,
                      ),
                      StatTile(
                        emoji: '⚖️',
                        value: money.format(totals.income - totals.spent),
                        label: l10n.incomeMinusSpent,
                      ),
                    ],
                  ],
                ),
                if (hasEntries) SectionHeader(l10n.transactions),
              ],
            ),
          ),
        ),
        if (!hasEntries)
          SliverToBoxAdapter(
            child: EmptyState(
              emoji: '🐷',
              title: l10n.emptyTitle,
              message: l10n.emptyBody,
            ),
          )
        else if (items.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.page,
                vertical: Space.md,
              ),
              child: Text(
                l10n.emptyPeriodBody,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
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
                final tile = EntryTile(
                  key: ValueKey(e.id),
                  entry: e,
                  category: displayCategory(e, byId),
                  money: money,
                  onTap: () => openEntry(context, ref, entry: e),
                );
                return Padding(
                  padding: const EdgeInsets.only(bottom: Space.xs),
                  child: e.id == justSaved
                      ? SavedFlash(key: _savedKey, child: tile)
                      : tile,
                ).animate().fadeIn(delay: Motion.stagger * i.clamp(0, 8));
              },
            ),
          ),
      ],
    );
  }
}

/// The ring of spent vs. budget, what is left and the daily allowance.
class _SummaryCard extends ConsumerWidget {
  const _SummaryCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    final money = moneyOf(context, ref);
    final status = ref.watch(budgetStatusProvider);
    final period = ref.watch(currentPeriodProvider);
    final today = ref.watch(todayProvider);
    final over = status.over;
    final warn = [brand.warning, Color.lerp(brand.warning, Colors.red, 0.4)!];

    final ring = ProgressRing(
      progress: status.hasBudget
          ? status.progress
          : period.daysElapsed(today) / period.days,
      size: 124,
      stroke: 12,
      colors: over ? warn : null,
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: status.hasBudget
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedCount(
                      value: (status.progress * 100).round(),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                      format: (v) => formatPercent(context, v / 100),
                    ),
                    Text(l10n.spent, style: theme.textTheme.labelMedium),
                  ],
                )
              : Text(
                  l10n.dayOfPeriod(period.dayNumber(today), period.days),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleSmall,
                ),
        ),
      ),
    );

    final label = theme.textTheme.labelLarge?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return AppCard(
      padding: const EdgeInsets.all(Space.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ring,
              const Gap(Space.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.spent, style: label),
                    MoneyCount(
                      minor: status.spent,
                      money: money,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (status.hasBudget) ...[
                      Text(
                        status.fromIncome
                            ? l10n.ofIncome(money.format(status.base))
                            : l10n.ofBudget(money.format(status.base)),
                        style: theme.textTheme.bodySmall,
                      ),
                      const Gap(Space.sm),
                      Text(l10n.left, style: label),
                      MoneyCount(
                        minor: over ? 0 : status.remaining,
                        money: money,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: over ? brand.warning : brand.success,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const Gap(Space.md),
          _Hint(status: status, money: money),
        ],
      ),
    );
  }
}

/// One line under the ring: the daily allowance, how far over the budget
/// (or income), or a nudge to set a budget (or, counting down from
/// income, to add this month's).
class _Hint extends ConsumerWidget {
  const _Hint({required this.status, required this.money});

  final BudgetStatus status;
  final Money money;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    final incomeBased = ref.watch(profileProvider).incomeBased;

    if (!status.hasBudget) {
      final (title, body, action) = incomeBased
          ? (l10n.noIncomeTitle, l10n.noIncomeBody, l10n.addIncome)
          : (l10n.noBudgetTitle, l10n.noBudgetBody, l10n.setBudget);
      return Row(
        children: [
          const Text('🎯', style: TextStyle(fontSize: 22)),
          const Gap(Space.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall),
                Text(body, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          const Gap(Space.xs),
          FilledButton.tonal(
            // The theme's buttons are full width; this one sits in a row.
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: Space.md),
            ),
            onPressed: incomeBased
                ? () => openEntry(context, ref, kind: EntryKind.income)
                : () => editMonthlyBudget(context, ref),
            child: Text(action),
          ),
        ],
      );
    }

    final (emoji, title, body, color) = status.over
        ? (
            '⚠️',
            status.fromIncome
                ? l10n.overIncome(money.format(-status.remaining))
                : l10n.overBudget(money.format(-status.remaining)),
            l10n.overBudgetHint,
            brand.warning,
          )
        : (
            '💡',
            l10n.perDayHint(money.format(status.perDay), status.daysLeft),
            status.fromIncome
                ? l10n.fromIncome
                // Counting down from income, but none this month yet.
                : incomeBased
                ? l10n.budgetFallback
                : null,
            brand.success,
          );
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.md,
        vertical: Space.sm,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: Radii.mdAll,
      ),
      child: Row(
        children: [
          Text(
            emoji,
            style: const TextStyle(fontSize: 18),
            textScaler: TextScaler.noScaling,
          ),
          const Gap(Space.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (body != null) Text(body, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
