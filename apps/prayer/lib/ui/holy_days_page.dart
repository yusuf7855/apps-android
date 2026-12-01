import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../data/holy_days.dart';
import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'format.dart';
import 'widgets.dart';

/// The days still to come in Diyanet's calendar, from the city's today.
final upcomingHolyDaysProvider = Provider<List<HolyDay>>(
  (ref) => upcomingHolyDays(ref.watch(cityDateProvider)),
);

/// "10 Aralık Perşembe akşamı", "9 Mart Salı – 11 Mart", "6 Haziran Pazar".
String holyDayWhen(BuildContext context, HolyDay day) {
  final l10n = AppLocalizations.of(context);
  final tag = localeTag(context);
  final date = DateFormat.MMMMEEEEd(tag).format(day.date);
  if (day.kind.isNight) return l10n.holyNightOf(date);
  if (day.days > 1) {
    return '$date – ${DateFormat.MMMMd(tag).format(day.lastDay)}';
  }
  return date;
}

/// Kandils, Eids and the other days of Diyanet's calendar, and the
/// reminders for them and for Friday.
class HolyDaysPage extends ConsumerWidget {
  const HolyDaysPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final days = ref.watch(upcomingHolyDaysProvider);
    final today = ref.watch(cityDateProvider);
    final prefs = ref.watch(profileProvider.select((p) => p.notifications));
    Future<void> save(NotificationPrefs Function(NotificationPrefs) change) =>
        ref
            .read(prayerActionsProvider)
            .setNotifications(change(ref.read(profileProvider).notifications));
    return SecondaryPage(
      title: l10n.holyDaysTitle,
      placement: 'holy_days',
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          sliver: SliverList.list(
            children: [
              const Gap(Space.sm),
              AppCard(
                padding: const EdgeInsets.symmetric(vertical: Space.xxs),
                child: Column(
                  children: [
                    SettingsSwitchTile(
                      key: const ValueKey('holy-notify'),
                      icon: Icons.mode_night_rounded,
                      color: kGoldDeep,
                      title: l10n.holyDaysNotify,
                      subtitle: l10n.holyDaysNotifyHint,
                      value: prefs.holyDays,
                      onChanged: (v) {
                        ref.track('holy_days_toggled', {'on': v});
                        save((p) => p.copyWith(holyDays: v));
                      },
                    ),
                    SettingsSwitchTile(
                      key: const ValueKey('friday-notify'),
                      icon: Icons.mosque_rounded,
                      color: theme.colorScheme.primary,
                      title: l10n.fridayNotify,
                      subtitle: l10n.fridayNotifyHint(prefs.fridayMinutes),
                      value: prefs.friday,
                      onChanged: (v) {
                        ref.track('friday_toggled', {'on': v});
                        save((p) => p.copyWith(friday: v));
                      },
                    ),
                  ],
                ),
              ),
              const Gap(Space.md),
              for (final day in days)
                Padding(
                  padding: const EdgeInsets.only(bottom: Space.sm),
                  child: HolyDayTile(day: day, today: today),
                ),
              if (days.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(Space.lg),
                  child: Text(
                    l10n.holyDaysEmpty,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              const Gap(Space.sm),
              Text(l10n.holyDaysSource, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

/// One day of the calendar: what, when, and how far away.
class HolyDayTile extends StatelessWidget {
  const HolyDayTile({
    super.key,
    required this.day,
    required this.today,
    this.onTap,
  });

  final HolyDay day;
  final DateTime today;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final n = daysUntil(today, day);
    final soon = n <= 1;
    final color = day.kind.isEid ? const Color(0xFF16A34A) : kGoldDeep;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: Space.md,
        vertical: Space.sm,
      ),
      child: Row(
        children: [
          IconBubble(icon: holyDayIcon(day.kind), color: color, size: 42),
          const Gap(Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(holyDayName(l10n, day), style: theme.textTheme.titleSmall),
                Text(
                  holyDayWhen(context, day),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const Gap(Space.xs),
          Pill(
            label: n == 0 && day.kind.isNight
                ? l10n.holyTonight
                : l10n.holyIn(n),
            color: soon ? color : theme.colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}

/// On the home screen: the next holy day when it's within a month.
class NextHolyDayCard extends ConsumerWidget {
  const NextHolyDayCard({super.key});

  /// How far ahead the card shows up.
  static const within = 30;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final days = ref.watch(upcomingHolyDaysProvider);
    final today = ref.watch(cityDateProvider);
    final next = days.where((d) => daysUntil(today, d) <= within).firstOrNull;
    if (next == null) return const SizedBox.shrink();
    return HolyDayTile(
      key: const ValueKey('next-holy-day'),
      day: next,
      today: today,
      onTap: () => context.push('/holy-days'),
    );
  }
}
