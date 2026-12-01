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
import 'day_sheet.dart';
import 'entries.dart';
import 'mood_face.dart';
import 'mood_style.dart';
import 'widgets.dart';

enum _View { month, year }

/// Every day colored by its mood: a swipeable month view and the "year in
/// pixels". Free users see the most recent months in color; the entry list
/// under the month is never locked.
class CalendarPage extends ConsumerStatefulWidget {
  const CalendarPage({super.key});

  @override
  ConsumerState<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends ConsumerState<CalendarPage> {
  _View _view = _View.month;
  late DateTime _month = monthOf(ref.read(todayProvider));
  late int _year = ref.read(todayProvider).year;

  /// Oldest month the pager offers: a year back, or the first check-in.
  DateTime _firstMonth(DateTime today, List<MoodEntry> entries) {
    var first = addMonths(monthOf(today), -12);
    if (entries.isNotEmpty && entries.last.at.isBefore(first)) {
      first = monthOf(entries.last.at);
    }
    return first;
  }

  void _unlock(String source) => context.push('/paywall?source=$source');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final today = ref.watch(todayProvider);
    final entries = ref.watch(allEntriesProvider);
    final days = ref.watch(daysProvider);
    final thisMonth = monthOf(today);
    final first = _firstMonth(today, entries);
    final count = monthsBetween(first, thisMonth) + 1;
    if (_month.isBefore(first)) _month = first;
    final index = monthsBetween(first, _month);
    final monthEntries = [
      for (final e in entries)
        if (e.at.year == _month.year && e.at.month == _month.month) e,
    ];

    return AppPage(
      title: l10n.calendarTitle,
      actions: [
        SegmentedButton<_View>(
          showSelectedIcon: false,
          style: const ButtonStyle(visualDensity: VisualDensity.compact),
          segments: [
            ButtonSegment(value: _View.month, label: Text(l10n.viewMonth)),
            ButtonSegment(value: _View.year, label: Text(l10n.viewYear)),
          ],
          selected: {_view},
          onSelectionChanged: (v) {
            Haptics.selection();
            ref.track('calendar_view', {'view': v.first.name});
            setState(() => _view = v.first);
          },
        ),
      ],
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          sliver: SliverToBoxAdapter(
            child: AnimatedSwitcher(
              duration: Motion.normal,
              switchInCurve: Motion.standard,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, 0.03),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: _view == _View.month
                  ? Column(
                      key: const ValueKey('month'),
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Gap(Space.sm),
                        _MonthPager(
                          // A new first month (older data restored) starts
                          // a fresh pager at the month shown.
                          key: ValueKey(first),
                          first: first,
                          count: count,
                          initialIndex: index,
                          days: days,
                          today: today,
                          onMonth: (m) => setState(() => _month = m),
                          onDay: (d) => openDay(context, d),
                          onLocked: () => _unlock('calendar_month'),
                        ),
                        const Gap(Space.sm),
                        _MonthSummary(
                          entries: monthEntries,
                          days: days,
                          month: _month,
                        ),
                        SectionHeader(l10n.monthEntriesTitle),
                        if (monthEntries.isEmpty)
                          Text(
                            l10n.noEntriesMonth,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    )
                  : _YearView(
                      key: const ValueKey('year'),
                      year: _year,
                      today: today,
                      days: days,
                      onYear: (y) => setState(() => _year = y),
                      onDay: (d) => openDay(context, d),
                      onLocked: () => _unlock('calendar_year'),
                    ),
            ),
          ),
        ),
        // The list itself is never locked: every check-in stays reachable.
        if (_view == _View.month && monthEntries.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: Space.page),
            sliver: SliverList.separated(
              itemCount: monthEntries.length,
              separatorBuilder: (_, _) => const Gap(Space.xs),
              itemBuilder: (context, i) => EntryTile(
                key: ValueKey(monthEntries[i].id),
                entry: monthEntries[i],
                showDate: true,
                onTap: () => editEntry(context, ref, monthEntries[i]),
              ).animate().fadeIn(delay: Motion.stagger * i.clamp(0, 8)),
            ),
          ),
      ],
    );
  }
}

const double _gap = 6;

/// Month title with arrows over a swipeable month grid. Owns its page
/// controller, so it always opens on the month the page shows.
class _MonthPager extends ConsumerStatefulWidget {
  const _MonthPager({
    super.key,
    required this.first,
    required this.count,
    required this.initialIndex,
    required this.days,
    required this.today,
    required this.onMonth,
    required this.onDay,
    required this.onLocked,
  });

  final DateTime first;
  final int count;
  final int initialIndex;
  final Map<String, DayMood> days;
  final DateTime today;
  final ValueChanged<DateTime> onMonth;
  final ValueChanged<DateTime> onDay;
  final VoidCallback onLocked;

  @override
  ConsumerState<_MonthPager> createState() => _MonthPagerState();
}

class _MonthPagerState extends ConsumerState<_MonthPager> {
  late final _pages = PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int delta) {
    Haptics.selection();
    _pages.animateToPage(
      _index + delta,
      duration: Motion.slow,
      curve: Motion.standard,
    );
  }

  @override
  Widget build(BuildContext context) {
    final month = addMonths(widget.first, _index);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _MonthHeader(
          title: DateFormat.yMMMM(localeTag(context)).format(month),
          canBack: _index > 0,
          canForward: _index < widget.count - 1,
          onBack: () => _go(-1),
          onForward: () => _go(1),
        ),
        const Gap(Space.xs),
        AppCard(
          padding: const EdgeInsets.all(Space.sm),
          child: Column(
            children: [
              const _WeekdayLabels(),
              const Gap(Space.xs),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cell = (constraints.maxWidth - 6 * _gap) / 7;
                  return SizedBox(
                    height: 6 * cell + 5 * _gap,
                    child: PageView.builder(
                      controller: _pages,
                      itemCount: widget.count,
                      onPageChanged: (i) {
                        setState(() => _index = i);
                        widget.onMonth(addMonths(widget.first, i));
                      },
                      itemBuilder: (context, i) {
                        final m = addMonths(widget.first, i);
                        return _MonthGrid(
                          month: m,
                          days: widget.days,
                          today: widget.today,
                          locked: !ref.watch(monthUnlockedProvider(m)),
                          onDay: widget.onDay,
                          onLocked: widget.onLocked,
                        );
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MonthHeader extends StatelessWidget {
  const _MonthHeader({
    required this.title,
    required this.canBack,
    required this.canForward,
    required this.onBack,
    required this.onForward,
  });

  final String title;
  final bool canBack;
  final bool canForward;
  final VoidCallback onBack;
  final VoidCallback onForward;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Row(
      children: [
        IconButton(
          tooltip: l10n.previousMonth,
          onPressed: canBack ? onBack : null,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: Motion.normal,
            child: Text(
              title,
              key: ValueKey(title),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
          ),
        ),
        IconButton(
          tooltip: l10n.nextMonth,
          onPressed: canForward ? onForward : null,
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }
}

class _WeekdayLabels extends StatelessWidget {
  const _WeekdayLabels();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final narrow = MaterialLocalizations.of(context).narrowWeekdays;
    final start = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Text(
              narrow[(start + i) % 7],
              textAlign: TextAlign.center,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.days,
    required this.today,
    required this.locked,
    required this.onDay,
    required this.onLocked,
  });

  final DateTime month;
  final Map<String, DayMood> days;
  final DateTime today;
  final bool locked;
  final ValueChanged<DateTime> onDay;
  final VoidCallback onLocked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = localeTag(context);
    final cells = monthGrid(month, firstWeekday: firstWeekday(context));
    final grid = Column(
      children: [
        for (var row = 0; row < 6; row++) ...[
          if (row > 0) const SizedBox(height: _gap),
          Expanded(
            child: Row(
              children: [
                for (var col = 0; col < 7; col++) ...[
                  if (col > 0) const SizedBox(width: _gap),
                  Expanded(
                    child: Builder(
                      builder: (context) {
                        final d = cells[row * 7 + col];
                        final inMonth = d.month == month.month;
                        final day = inMonth ? days[Dates.dayKey(d)] : null;
                        final isToday = Dates.isSameDay(d, today);
                        final future = d.isAfter(today);
                        final color = day == null ? null : moodColor(day.mood);
                        final cell = AnimatedContainer(
                          duration: Motion.normal,
                          decoration: BoxDecoration(
                            color: !inMonth || color != null
                                ? null
                                : scheme.onSurface.withValues(
                                    alpha: future ? 0.025 : 0.055,
                                  ),
                            gradient: color == null
                                ? null
                                : LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Color.lerp(color, Colors.white, 0.18)!,
                                      color,
                                    ],
                                  ),
                            borderRadius: BorderRadius.circular(10),
                            border: isToday
                                ? Border.all(color: scheme.primary, width: 2)
                                : null,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${d.day}',
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: day != null || isToday
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                              color: !inMonth
                                  ? scheme.onSurfaceVariant.withValues(
                                      alpha: 0.35,
                                    )
                                  : day != null
                                  ? const Color(0xFF1E2533)
                                  : future
                                  ? scheme.onSurfaceVariant.withValues(
                                      alpha: 0.5,
                                    )
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        );
                        // Days of the months around are only filler.
                        if (!inMonth) return ExcludeSemantics(child: cell);
                        if (future) return cell;
                        return Pressable(
                          onTap: () => onDay(d),
                          semanticLabel: [
                            DateFormat.MMMMd(locale).format(d),
                            if (day != null) moodLabel(l10n, day.mood),
                          ].join(', '),
                          child: ExcludeSemantics(child: cell),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
    return LockedOverlay(
      locked: locked,
      title: l10n.lockedMonthTitle,
      body: l10n.lockedMonthBody,
      onUnlock: onLocked,
      // A page of the pager is one semantics node that would swallow the
      // days: each day stays its own button for screen readers.
      child: Semantics(container: true, explicitChildNodes: true, child: grid),
    );
  }
}

class _MonthSummary extends StatelessWidget {
  const _MonthSummary({
    required this.entries,
    required this.days,
    required this.month,
  });

  final List<MoodEntry> entries;
  final Map<String, DayMood> days;
  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final average = averageMood(entries);
    final logged = {for (final e in entries) e.dayKey}.length;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            // The face shows the mood; screen readers hear it in words.
            container: true,
            excludeSemantics: average != null,
            label: average == null
                ? null
                : '${l10n.monthAverage}: '
                      '${moodLabel(l10n, Mood.nearest(average))}, '
                      '${formatAverage(context, average)}',
            child: AppCard(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.md,
                vertical: Space.sm,
              ),
              child: Row(
                children: [
                  if (average != null)
                    MoodFace(mood: average, size: 34, shadow: false)
                  else
                    const Text('🌱', style: TextStyle(fontSize: 26)),
                  const Gap(Space.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Just the number, like the days card next to it:
                        // "Harika · 4,5" was cut to "Harik…" on a 360 dp
                        // phone even at normal text size.
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            average == null
                                ? '–'
                                : formatAverage(context, average),
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            l10n.monthAverage,
                            maxLines: 1,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const Gap(Space.xs),
        Expanded(
          child: AppCard(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.md,
              vertical: Space.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '$logged / ${daysInMonth(month)}',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Text(
                  l10n.daysLogged,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Year in pixels: one column per month, one row per day.
class _YearView extends ConsumerWidget {
  const _YearView({
    super.key,
    required this.year,
    required this.today,
    required this.days,
    required this.onYear,
    required this.onDay,
    required this.onLocked,
  });

  final int year;
  final DateTime today;
  final Map<String, DayMood> days;
  final ValueChanged<int> onYear;
  final ValueChanged<DateTime> onDay;
  final VoidCallback onLocked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = localeTag(context);
    final firstYear = math.min(
      today.year - 1,
      ref.watch(allEntriesProvider).lastOrNull?.at.year ?? today.year,
    );
    final unlocked = [
      for (var m = 1; m <= 12; m++)
        ref.watch(monthUnlockedProvider(DateTime(year, m))),
    ];
    final anyLocked = unlocked.any((u) => !u);
    final yearDays = [
      for (final d in days.values)
        if (d.day.year == year) d,
    ];
    final yearAverage = yearDays.isEmpty
        ? null
        : yearDays.fold<double>(0, (s, d) => s + d.average) / yearDays.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Gap(Space.sm),
        _MonthHeader(
          title: '$year',
          canBack: year > firstYear,
          canForward: year < today.year,
          onBack: () => onYear(year - 1),
          onForward: () => onYear(year + 1),
        ),
        const Gap(Space.xs),
        if (anyLocked) ...[
          AppCard(
            onTap: onLocked,
            gradient: LinearGradient(
              colors: [
                for (final c in BrandTheme.of(context).gradient)
                  c.withValues(alpha: 0.14),
              ],
            ),
            child: Row(
              children: [
                Icon(Icons.lock_rounded, color: theme.colorScheme.primary),
                const Gap(Space.sm),
                Expanded(
                  child: Text(
                    l10n.lockedYearBody,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                const Gap(Space.xs),
                Text(
                  l10n.unlock,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          const Gap(Space.sm),
        ],
        AppCard(
          padding: const EdgeInsets.fromLTRB(
            Space.xs,
            Space.sm,
            Space.sm,
            Space.sm,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              const labelW = 20.0;
              const cellH = 11.0;
              const gap = 2.5;
              final cellW = (constraints.maxWidth - labelW) / 12 - gap;
              final monthLabels = [
                for (var m = 1; m <= 12; m++)
                  DateFormat.MMM(locale)
                      .format(DateTime(year, m))[0]
                      .toUpperCase(),
              ];
              return Column(
                children: [
                  Row(
                    children: [
                      const SizedBox(width: labelW),
                      for (var m = 0; m < 12; m++)
                        SizedBox(
                          width: cellW + gap,
                          child: Text(
                            monthLabels[m],
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const Gap(Space.xxs),
                  for (var day = 1; day <= 31; day++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: gap),
                      child: Row(
                        children: [
                          SizedBox(
                            width: labelW,
                            child: Text(
                              day % 5 == 1 ? '$day' : '',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontSize: 9,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          for (var m = 1; m <= 12; m++)
                            Padding(
                              padding: const EdgeInsets.only(right: gap),
                              child: _Pixel(
                                width: cellW,
                                height: cellH,
                                date: day <= daysInMonth(DateTime(year, m))
                                    ? DateTime(year, m, day)
                                    : null,
                                day: days[Dates.dayKey(DateTime(year, m, day))],
                                today: today,
                                locked: !unlocked[m - 1],
                                onDay: onDay,
                                onLocked: onLocked,
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ).animate().fadeIn(duration: Motion.slow),
        const Gap(Space.sm),
        _Legend(),
        const Gap(Space.sm),
        Text(
          [
            l10n.daysLoggedCount(yearDays.length),
            if (yearAverage != null)
              l10n.averageValue(formatAverage(context, yearAverage)),
          ].join(' · '),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _Pixel extends StatelessWidget {
  const _Pixel({
    required this.width,
    required this.height,
    required this.date,
    required this.day,
    required this.today,
    required this.locked,
    required this.onDay,
    required this.onLocked,
  });

  final double width;
  final double height;

  /// Null where the month is shorter.
  final DateTime? date;
  final DayMood? day;
  final DateTime today;
  final bool locked;
  final ValueChanged<DateTime> onDay;
  final VoidCallback onLocked;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final d = date;
    if (d == null) return SizedBox(width: width, height: height);
    final future = d.isAfter(today);
    final color = locked
        ? scheme.onSurface.withValues(alpha: day == null ? 0.05 : 0.14)
        : day != null
        ? moodColor(day!.mood)
        : scheme.onSurface.withValues(alpha: future ? 0.025 : 0.06);
    final box = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
        border: Dates.isSameDay(d, today)
            ? Border.all(color: scheme.primary, width: 1.5)
            : null,
      ),
    );
    if (future) return box;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: locked ? onLocked : () => onDay(d),
      child: box,
    );
  }
}

class _Legend extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: Space.sm,
      runSpacing: Space.xxs,
      children: [
        for (final mood in Mood.values)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              MoodFace(mood: mood.value.toDouble(), size: 18, shadow: false),
              const Gap(Space.xxs),
              Text(moodLabel(l10n, mood), style: theme.textTheme.labelMedium),
            ],
          ),
      ],
    );
  }
}
