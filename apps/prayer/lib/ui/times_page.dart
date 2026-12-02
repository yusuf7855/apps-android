import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/calc/prayer_times.dart';
import '../data/hijri.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'format.dart';
import 'widgets.dart';

/// The month's times, and the imsakiye (the Ramadan timetable: imsak and
/// iftar for every fasting day) before and during Ramadan.
class TimesPage extends ConsumerStatefulWidget {
  const TimesPage({super.key, this.imsakiye = false});

  /// Open on the imsakiye.
  final bool imsakiye;

  @override
  ConsumerState<TimesPage> createState() => _TimesPageState();
}

class _TimesPageState extends ConsumerState<TimesPage> {
  late bool _imsakiye = widget.imsakiye;
  int _monthOffset = 0;

  @override
  void initState() {
    super.initState();
    final status = ref.read(ramadanProvider);
    if (status.isRamadan || status.showCountdown) _imsakiye = true;
    unawaited(
      ref.read(analyticsProvider).log('times_open', {'imsakiye': _imsakiye}),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final calc = ref.watch(calculatorProvider);
    final status = ref.watch(ramadanProvider);
    final period = status.period;
    if (calc == null) {
      return SecondaryPage(title: l10n.monthlyTimes, slivers: const []);
    }
    final place = ref.watch(placeNameProvider) ?? '';
    final method = ref.watch(profileProvider.select((p) => p.calc.method));
    final showImsakiye = _imsakiye && period != null;
    return SecondaryPage(
      title: showImsakiye ? l10n.imsakiyeTitle : l10n.monthlyTimes,
      overline: '$place · ${methodName(l10n, method)}',
      placement: showImsakiye ? 'imsakiye' : 'times',
      slivers: [
        if (period != null)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              Space.page,
              Space.xs,
              Space.page,
              Space.sm,
            ),
            sliver: SliverToBoxAdapter(
              child: SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: true,
                    label: Text(l10n.imsakiyeYear(period.hijriYear)),
                  ),
                  ButtonSegment(value: false, label: Text(l10n.thisMonth)),
                ],
                selected: {showImsakiye},
                onSelectionChanged: (s) => setState(() => _imsakiye = s.first),
              ),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          sliver: SliverToBoxAdapter(
            child: showImsakiye
                ? _Imsakiye(calc: calc, period: period)
                : _Month(
                    calc: calc,
                    offset: _monthOffset,
                    onOffset: (o) => setState(() => _monthOffset = o),
                  ),
          ),
        ),
      ],
    );
  }
}

class _Imsakiye extends ConsumerWidget {
  const _Imsakiye({required this.calc, required this.period});

  final PrayerCalculator calc;
  final RamadanPeriod period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = localeTag(context);
    final today = ref.watch(cityDateProvider);
    final adjust = ref.watch(profileProvider.select((p) => p.hijriAdjustment));
    final months = l10n.hijriMonths.split('|');
    final hm = DateFormat.Hm(lang);
    final dayFmt = DateFormat.MMMd(lang);
    final weekday = DateFormat.E(lang);
    final brand = BrandTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: Space.sm),
          child: Text(
            l10n.imsakiyeSummary(
              DateFormat.MMMMEEEEd(lang).format(period.start),
              DateFormat.MMMMEEEEd(lang).format(period.eid),
            ),
            style: theme.textTheme.bodyMedium,
          ),
        ),
        if (period.approximate)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.sm),
            child: Pill(
              icon: Icons.info_outline_rounded,
              color: brand.warning,
              label: l10n.ramadanApproximate,
            ),
          ),
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: Space.xs),
          child: Column(
            children: [
              _Row(
                header: true,
                cells: [
                  l10n.colDay,
                  l10n.colHijri,
                  l10n.imsakLabel,
                  l10n.iftarLabel,
                ],
                flex: const [5, 3, 3, 3],
              ),
              for (final date in period.dates)
                () {
                  final day = calc.day(date);
                  final h = HijriDate.of(date, adjustment: adjust);
                  final qadr = Dates.isSameDay(date, period.qadrEvening);
                  return _Row(
                    highlight: Dates.isSameDay(date, today),
                    badge: qadr ? l10n.qadrNight : null,
                    cells: [
                      '${dayFmt.format(date)} ${weekday.format(date)}',
                      '${h.day} ${_abbr(months[h.month - 1])}',
                      hm.format(calc.local(day[Prayer.fajr])),
                      hm.format(calc.local(day[Prayer.maghrib])),
                    ],
                    flex: const [5, 3, 3, 3],
                  );
                }(),
            ],
          ),
        ),
        const Gap(Space.md),
        Text(l10n.imsakiyeFooter, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

class _Month extends ConsumerWidget {
  const _Month({
    required this.calc,
    required this.offset,
    required this.onOffset,
  });

  final PrayerCalculator calc;
  final int offset;
  final ValueChanged<int> onOffset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = localeTag(context);
    final today = ref.watch(cityDateProvider);
    final first = DateTime(today.year, today.month + offset);
    final days = DateUtils.getDaysInMonth(first.year, first.month);
    final hm = DateFormat.Hm(lang);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: MaterialLocalizations.of(context).previousMonthTooltip,
              onPressed: () => onOffset(offset - 1),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Expanded(
              child: Text(
                DateFormat.yMMMM(lang).format(first),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
            ),
            IconButton(
              tooltip: MaterialLocalizations.of(context).nextMonthTooltip,
              onPressed: () => onOffset(offset + 1),
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        const Gap(Space.xs),
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: Space.xs),
          child: Column(
            children: [
              _Row(
                header: true,
                cells: [
                  l10n.colDay,
                  for (final p in Prayer.values)
                    p == Prayer.sunrise ? l10n.colSunrise : prayerName(l10n, p),
                ],
                flex: const [4, 3, 3, 3, 3, 3, 3],
                small: true,
              ),
              for (var d = 1; d <= days; d++)
                () {
                  final date = DateTime(first.year, first.month, d);
                  final day = calc.day(date);
                  return _Row(
                    highlight: Dates.isSameDay(date, today),
                    small: true,
                    cells: [
                      '$d ${DateFormat.E(lang).format(date)}',
                      for (final p in Prayer.values)
                        hm.format(calc.local(day[p])),
                    ],
                    flex: const [4, 3, 3, 3, 3, 3, 3],
                  );
                }(),
            ],
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.cells,
    required this.flex,
    this.header = false,
    this.highlight = false,
    this.small = false,
    this.badge,
  });

  final List<String> cells;
  final List<int> flex;
  final bool header;
  final bool highlight;
  final bool small;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brand = BrandTheme.of(context);
    final base = small ? theme.textTheme.bodySmall : theme.textTheme.bodyMedium;
    final style = base?.copyWith(
      fontWeight: header || highlight ? FontWeight.w800 : FontWeight.w500,
      color: header ? scheme.onSurfaceVariant : scheme.onSurface,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: Space.xs),
      padding: EdgeInsets.symmetric(
        horizontal: small ? Space.xs : Space.sm,
        vertical: small ? 6 : 8,
      ),
      decoration: BoxDecoration(
        color: highlight
            ? brand.gradient.first.withValues(alpha: 0.14)
            : badge != null
            ? kGold.withValues(alpha: 0.14)
            : null,
        borderRadius: Radii.smAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: header
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.center,
            children: [
              for (var i = 0; i < cells.length; i++)
                Expanded(
                  flex: flex[i],
                  // The seven narrow month columns shrink a long word
                  // rather than cut it ("Maghrib", "10 mer."); the wider
                  // imsakiye titles may wrap ("Suhoor ends"), cells never.
                  // A little air on each side, so neighbours never touch
                  // on a narrow phone ("İmsakGüneş").
                  child: small
                      ? Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: i == 0
                                ? AlignmentDirectional.centerStart
                                : Alignment.center,
                            child: Text(cells[i], maxLines: 1, style: style),
                          ),
                        )
                      : Text(
                          cells[i],
                          maxLines: header ? 2 : 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: i == 0
                              ? TextAlign.start
                              : TextAlign.center,
                          style: style,
                        ),
                ),
            ],
          ),
          if (badge != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Row(
                children: [
                  const Icon(
                    Icons.auto_awesome_rounded,
                    size: 14,
                    color: kGoldDeep,
                  ),
                  const Gap(4),
                  Flexible(
                    child: Text(
                      badge!,
                      maxLines: 2,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: kGoldDeep,
                      ),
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

/// "Ramadan" → "Ram.", short names stay.
String _abbr(String month) {
  final word = month.split(' ').first;
  return word.length <= 4 ? word : '${word.substring(0, 3)}.';
}
