import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/calc/prayer_times.dart';
import '../data/hijri.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/permissions.dart';
import '../state/providers.dart';
import 'format.dart';
import 'holy_days_page.dart';
import 'ramadan_cards.dart';
import 'setup_view.dart';
import 'sky.dart';
import 'widgets.dart';

/// "Bugün": the next time with a live countdown under a sky that follows
/// the day, today's six times, Ramadan, today's verse and the Qibla.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(profileLoadedProvider)) {
      return const Scaffold(body: SizedBox.expand());
    }
    final calc = ref.watch(calculatorProvider);
    if (calc == null) return const SetupView();
    return const _Today();
  }
}

class _Today extends ConsumerWidget {
  const _Today();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ramadan = ref.watch(ramadanProvider);
    final verse = ref.watch(todayVerseProvider);
    final children = <Widget>[
      const _NotificationCards(),
      const _TimesCard(),
      if (ramadan.isEid) const EidCard(),
      if (ramadan.isRamadan) const RamadanTodayCard(),
      if (ramadan.showCountdown) const RamadanCountdownCard(),
      const NextHolyDayCard(),
      if (verse != null)
        VerseCard(
          verse: verse,
          title: ramadan.isRamadan
              ? l10n.ramadanVerseTitle(ramadan.day!)
              : l10n.verseOfTheDay,
          onTap: () => context.push('/verse/${verse.ref}'),
        ),
      const _QiblaTile(),
    ];
    return Scaffold(
      // Platform physics (no forced bounce: on Android it let the page be
      // dragged far off screen).
      body: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(child: _SkyHeader()),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              Space.page,
              Space.md,
              Space.page,
              Space.xxl,
            ),
            sliver: SliverList.list(
              children: [
                for (var i = 0; i < children.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Space.md),
                    child: children[i]
                        .animate()
                        .fadeIn(delay: (60 * i).ms, duration: Motion.slow)
                        .slideY(begin: 0.05, curve: Motion.emphasized),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// What the big countdown counts to: in Ramadan iftar (by day) or the end
/// of sahur (by night); otherwise the next prayer time.
({String label, DateTime target, Prayer prayer})? countdownTarget(
  AppLocalizations l10n,
  PrayerCalculator calc,
  DateTime now,
) {
  final today = calc.day(calc.dateAt(now));
  final status = RamadanStatus.at(today.date);
  if (status.isRamadan &&
      now.isAfter(today[Prayer.fajr]) &&
      now.isBefore(today[Prayer.maghrib])) {
    return (
      label: l10n.iftarIn,
      target: today[Prayer.maghrib],
      prayer: Prayer.maghrib,
    );
  }
  final next = calc.next(now);
  if (next.prayer == Prayer.fajr && RamadanStatus.at(next.day.date).isRamadan) {
    return (label: l10n.imsakIn, target: next.at, prayer: Prayer.fajr);
  }
  return (
    label: l10n.nextPrayerIn(prayerName(l10n, next.prayer)),
    target: next.at,
    prayer: next.prayer,
  );
}

class _SkyHeader extends ConsumerWidget {
  const _SkyHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final calc = ref.watch(calculatorProvider)!;
    final now = ref.watch(minuteProvider);
    final day = ref.watch(todayTimesProvider)!;
    final hijri = ref.watch(hijriProvider);
    final ramadan = ref.watch(ramadanProvider);
    final place = ref.watch(placeNameProvider) ?? '';
    final lang = localeTag(context);
    final target = countdownTarget(l10n, calc, now)!;
    final white = Colors.white;
    final shadow = [
      Shadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 12),
    ];
    final date = DateFormat.MMMMEEEEd(lang).format(calc.local(now));
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(Radii.xl),
      ),
      child: SkyBackground(
        phase: skyPhase(day, now),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.page,
              Space.xs,
              Space.sm,
              Space.xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: _CityButton(
                        name: place,
                        onTap: () => context.push('/city'),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: l10n.qiblaTitle,
                      onPressed: () => context.push('/qibla'),
                      icon: Icon(Icons.explore_outlined, color: white),
                    ),
                  ],
                ),
                const Gap(Space.xs),
                Padding(
                  padding: const EdgeInsets.only(right: Space.sm),
                  child: Text(
                    '$date · ${formatHijri(l10n, hijri)}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: white.withValues(alpha: 0.9),
                      shadows: shadow,
                    ),
                  ),
                ),
                const Gap(Space.xl),
                if (ramadan.isRamadan || ramadan.isEve) ...[
                  Pill(
                    onDark: true,
                    icon: Icons.nightlight_round,
                    label: ramadan.isRamadan
                        ? l10n.ramadanDay(ramadan.day!)
                        : l10n.ramadanEve,
                  ),
                  const Gap(Space.sm),
                ],
                Text(
                  target.label,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: white.withValues(alpha: 0.92),
                    shadows: shadow,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: CountdownText(
                    key: const ValueKey('countdown'),
                    target: target.target,
                    onDone: () => ref.read(minuteProvider.notifier).refresh(),
                    style: theme.textTheme.displayLarge?.copyWith(
                      color: white,
                      fontWeight: FontWeight.w800,
                      fontSize: 64,
                      height: 1.1,
                      shadows: shadow,
                    ),
                  ),
                ),
                Text(
                  l10n.atTime(formatClock(context, calc.local(target.target))),
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: white.withValues(alpha: 0.85),
                    shadows: shadow,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CityButton extends StatelessWidget {
  const _CityButton({required this.name, required this.onTap});

  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Pressable(
      onTap: onTap,
      semanticLabel: l10n.changeCity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(Radii.pill),
          border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 7, 8, 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.place_rounded, size: 18, color: Colors.white),
              const Gap(6),
              Flexible(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(color: Colors.white),
                ),
              ),
              const Icon(
                Icons.expand_more_rounded,
                size: 18,
                color: Colors.white,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Today's six times; the current one highlighted, a bell per time.
class _TimesCard extends ConsumerWidget {
  const _TimesCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final calc = ref.watch(calculatorProvider)!;
    final day = ref.watch(todayTimesProvider)!;
    final current = ref.watch(currentPrayerProvider)!;
    final next = ref.watch(nextPrayerProvider)!;
    final prefs = ref.watch(profileProvider.select((p) => p.notifications));
    final ramadan = ref.watch(ramadanProvider);
    final method = ref.watch(profileProvider.select((p) => p.calc.method));
    final brand = BrandTheme.of(context);
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: Space.xs),
      child: Column(
        children: [
          for (final p in Prayer.values)
            _TimeRow(
              prayer: p,
              label: ramadan.isRamadan && p == Prayer.maghrib
                  ? l10n.iftarLabel
                  : ramadan.isRamadan && p == Prayer.fajr
                  ? l10n.imsakLabel
                  : prayerName(l10n, p),
              time: formatClock(context, calc.local(day[p])),
              current:
                  current.prayer == p &&
                  Dates.isSameDay(current.day.date, day.date),
              next:
                  next.prayer == p && Dates.isSameDay(next.day.date, day.date),
              notify: prefs.isOn(p),
              color: theme.colorScheme.primary,
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.md,
              Space.xs,
              Space.md,
              Space.xs,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calculate_outlined,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const Gap(Space.xs),
                Expanded(
                  child: Text(
                    methodName(l10n, method),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                TextButton(
                  onPressed: () => context.push('/times'),
                  child: Text(l10n.monthlyTimes),
                ),
              ],
            ),
          ),
          if (day.highLatitude)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.md,
                0,
                Space.md,
                Space.sm,
              ),
              child: Pressable(
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (c) => AlertDialog(
                    title: Text(l10n.highLatitudeTitle),
                    content: Text(l10n.highLatitudeBody),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(c).pop(),
                        child: Text(MaterialLocalizations.of(c).okButtonLabel),
                      ),
                    ],
                  ),
                ),
                child: Pill(
                  icon: Icons.info_outline_rounded,
                  color: brand.warning,
                  label: l10n.highLatitudeNote,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TimeRow extends ConsumerWidget {
  const _TimeRow({
    required this.prayer,
    required this.label,
    required this.time,
    required this.current,
    required this.next,
    required this.notify,
    required this.color,
  });

  final Prayer prayer;
  final String label;
  final String time;
  final bool current;
  final bool next;
  final bool notify;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dim = prayer == Prayer.sunrise;
    final textColor = current ? scheme.onSurface : null;
    return AnimatedContainer(
      duration: Motion.normal,
      margin: const EdgeInsets.symmetric(horizontal: Space.xs, vertical: 1),
      decoration: BoxDecoration(
        color: current ? color.withValues(alpha: 0.13) : null,
        borderRadius: Radii.mdAll,
        border: current
            ? Border.all(color: color.withValues(alpha: 0.35))
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.sm, 2, 0, 2),
        child: Row(
          children: [
            Icon(
              prayerIcon(prayer),
              size: 22,
              color: current || next ? color : scheme.onSurfaceVariant,
            ),
            const Gap(Space.sm),
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: current ? FontWeight.w800 : FontWeight.w600,
                        color: dim && !current
                            ? scheme.onSurfaceVariant
                            : textColor,
                      ),
                    ),
                  ),
                  if (current) ...[
                    const Gap(Space.xs),
                    Pill(label: l10n.nowBadge, color: color),
                  ],
                ],
              ),
            ),
            Text(
              time,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: current ? FontWeight.w800 : FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
                color: dim && !current ? scheme.onSurfaceVariant : textColor,
              ),
            ),
            IconButton(
              tooltip: notify ? l10n.notifyOn : l10n.notifyOff,
              onPressed: () => _toggle(context, ref),
              icon: Icon(
                notify
                    ? Icons.notifications_active_rounded
                    : Icons.notifications_off_outlined,
                size: 20,
                color: notify
                    ? color
                    : scheme.onSurfaceVariant.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggle(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final prefs = ref.read(profileProvider).notifications;
    final on = !prefs.isOn(prayer);
    if (on) {
      final access = ref.read(notificationAccessProvider).value;
      if (access != null && !access.enabled) {
        await ref
            .read(notificationAccessProvider.notifier)
            .requestNotifications();
      }
    }
    await ref
        .read(prayerActionsProvider)
        .setNotifications(prefs.withAtTime(prayer, on));
    ref.track('notification_toggled', {'prayer': prayer.name, 'on': on});
    if (context.mounted) {
      showToast(
        context,
        on ? l10n.notifyOnToast(label) : l10n.notifyOffToast(label),
        icon: on
            ? Icons.notifications_active_rounded
            : Icons.notifications_off_rounded,
      );
    }
  }
}

/// Asks for notifications once a city is chosen, then (Android 12+) for
/// exact alarms, each dismissible.
class _NotificationCards extends ConsumerWidget {
  const _NotificationCards();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final access = ref.watch(notificationAccessProvider).value;
    final kv = ref.watch(kvStoreProvider);
    if (access == null) return const SizedBox.shrink();
    if (!access.enabled && !kv.getBool(Dismissed.notifications)) {
      return const NotificationPromptCard();
    }
    if (access.enabled && access.exactDenied && !kv.getBool(Dismissed.exact)) {
      return const ExactAlarmCard();
    }
    return const SizedBox.shrink();
  }
}

class NotificationPromptCard extends ConsumerStatefulWidget {
  const NotificationPromptCard({super.key});

  @override
  ConsumerState<NotificationPromptCard> createState() =>
      _NotificationPromptCardState();
}

class _NotificationPromptCardState
    extends ConsumerState<NotificationPromptCard> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final place = ref.watch(placeNameProvider) ?? '';
    return _PromptCard(
      icon: Icons.notifications_active_rounded,
      title: l10n.notifPromptTitle,
      body: l10n.notifPromptBody(place),
      action: l10n.notifPromptAction,
      busy: _busy,
      onAction: () async {
        setState(() => _busy = true);
        final granted = await ref
            .read(notificationAccessProvider.notifier)
            .requestNotifications();
        if (!context.mounted) return;
        setState(() => _busy = false);
        if (!granted) {
          showToast(context, l10n.notifDeniedToast);
          await ref.read(kvStoreProvider).set(Dismissed.notifications, true);
          if (mounted) setState(() {});
        }
      },
      onDismiss: () async {
        await ref.read(kvStoreProvider).set(Dismissed.notifications, true);
        ref.invalidate(notificationAccessProvider);
      },
    );
  }
}

class ExactAlarmCard extends ConsumerWidget {
  const ExactAlarmCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return _PromptCard(
      icon: Icons.alarm_on_rounded,
      title: l10n.exactTitle,
      body: l10n.exactBody,
      action: l10n.exactAction,
      onAction: () =>
          ref.read(notificationAccessProvider.notifier).requestExact(),
      onDismiss: () async {
        await ref.read(kvStoreProvider).set(Dismissed.exact, true);
        ref.invalidate(notificationAccessProvider);
      },
    );
  }
}

class _PromptCard extends StatelessWidget {
  const _PromptCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.action,
    required this.onAction,
    required this.onDismiss,
    this.busy = false,
  });

  final IconData icon;
  final String title;
  final String body;
  final String action;
  final VoidCallback onAction;
  final VoidCallback onDismiss;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(Space.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconBubble(icon: icon, color: brand.gradient.first, size: 40),
              const Gap(Space.sm),
              Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
            ],
          ),
          const Gap(Space.sm),
          Text(body, style: theme.textTheme.bodyMedium),
          const Gap(Space.md),
          Row(
            children: [
              Expanded(
                child: GradientButton(
                  label: action,
                  height: 48,
                  loading: busy,
                  onPressed: onAction,
                ),
              ),
              const Gap(Space.xs),
              TextButton(onPressed: onDismiss, child: Text(l10n.notNow)),
            ],
          ),
        ],
      ),
    );
  }
}

class _QiblaTile extends ConsumerWidget {
  const _QiblaTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final calc = ref.watch(calculatorProvider)!;
    final bearing = calc.qibla;
    final km = NumberFormat.decimalPattern(localeTag(context))
        .format(calc.kaabaKm.round());
    return AppCard(
      onTap: () => context.push('/qibla'),
      child: Row(
        children: [
          IconBubble(icon: Icons.explore_rounded, color: kGoldDeep, size: 44),
          const Gap(Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.qiblaTitle, style: theme.textTheme.titleMedium),
                Text(
                  l10n.qiblaSummary(
                    bearing.round(),
                    compassPoint(l10n, bearing),
                    km,
                  ),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}

/// Opens the notifications settings when the access card isn't enough.
void openNotificationSettings(BuildContext context) =>
    unawaited(context.push('/settings/notifications'));
