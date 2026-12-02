import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/calc/prayer_times.dart';
import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../services/notification_sync.dart';
import '../state/permissions.dart';
import '../state/providers.dart';
import 'format.dart';
import 'widgets.dart';

/// Everything about notifications (all free): per time on/off and a
/// reminder before, the sound, the daily verse, sahur and iftar, Eid.
class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final prefs = ref.watch(profileProvider.select((p) => p.notifications));
    final access = ref.watch(notificationAccessProvider).value;
    final premium = ref.watch(premiumUnlockedProvider);
    final until = ref.watch(notificationsUntilProvider);
    final calc = ref.watch(calculatorProvider);
    final ios = ref.watch(platformInfoProvider).isIos;
    final brand = BrandTheme.of(context);
    Future<void> save(NotificationPrefs p) =>
        ref.read(prayerActionsProvider).setNotifications(p);

    final sections = <Widget>[
      if (access != null && !access.enabled)
        _Banner(
          icon: Icons.notifications_off_rounded,
          color: Theme.of(context).colorScheme.error,
          text: l10n.notifOffBanner,
          action: l10n.notifPromptAction,
          onAction: () => ref
              .read(notificationAccessProvider.notifier)
              .requestNotifications(),
        ),
      if (access != null && access.enabled && access.exactDenied)
        _Banner(
          icon: Icons.alarm_rounded,
          color: brand.warning,
          text: l10n.exactBody,
          action: l10n.exactAction,
          onAction: () =>
              ref.read(notificationAccessProvider.notifier).requestExact(),
        ),
      SettingsGroup(
        title: l10n.notifPrayerTimes,
        children: [
          for (final p in Prayer.values)
            _PrayerRow(prayer: p, prefs: prefs, onChanged: save),
          SettingsTile(
            icon: Icons.music_note_rounded,
            color: const Color(0xFF8B5CF6),
            title: l10n.notifSound,
            subtitle: l10n.notifSoundHint,
            trailing: _Value(soundName(l10n, prefs.sound)),
            onTap: () async {
              final picked = await showAppSheet<PrayerSound>(
                context,
                builder: (c) => _OptionSheet<PrayerSound>(
                  title: l10n.notifSound,
                  options: {
                    for (final s in PrayerSound.values) s: soundName(l10n, s),
                  },
                  selected: prefs.sound,
                ),
              );
              if (picked != null) await save(prefs.copyWith(sound: picked));
            },
          ),
        ],
      ),
      SettingsGroup(
        title: l10n.notifVerse,
        children: [
          SettingsSwitchTile(
            icon: Icons.auto_stories_rounded,
            color: kGoldDeep,
            title: l10n.notifVerseDaily,
            subtitle: l10n.notifVerseHint,
            value: prefs.verse,
            onChanged: (v) => save(prefs.copyWith(verse: v)),
          ),
          if (prefs.verse)
            for (var slot = 0; slot < 3; slot++)
              _VerseTimeRow(
                slot: slot,
                prefs: prefs,
                premium: premium,
                onChanged: save,
              ),
        ],
      ),
      SettingsGroup(
        title: l10n.notifRamadan,
        children: [
          SettingsSwitchTile(
            icon: Icons.alarm_rounded,
            color: const Color(0xFF4F46E5),
            title: l10n.notifSahur,
            subtitle: l10n.notifSahurHint(prefs.sahurMinutes),
            value: prefs.sahur,
            onChanged: (v) => save(prefs.copyWith(sahur: v)),
          ),
          if (prefs.sahur)
            SettingsTile(
              icon: Icons.timer_outlined,
              color: const Color(0xFF4F46E5),
              title: l10n.notifSahurBefore,
              trailing: _Value(l10n.minutesShort(prefs.sahurMinutes)),
              onTap: () async {
                final picked = await showAppSheet<int>(
                  context,
                  builder: (c) => _OptionSheet<int>(
                    title: l10n.notifSahurBefore,
                    options: {
                      for (final m in const [15, 30, 45, 60, 90])
                        m: l10n.minutesBefore(m),
                    },
                    selected: prefs.sahurMinutes,
                  ),
                );
                if (picked != null) {
                  await save(prefs.copyWith(sahurMinutes: picked));
                }
              },
            ),
          SettingsSwitchTile(
            icon: Icons.restaurant_rounded,
            color: const Color(0xFFD97706),
            title: l10n.notifIftar,
            subtitle: l10n.notifIftarHint,
            value: prefs.iftar,
            onChanged: (v) => save(prefs.copyWith(iftar: v)),
          ),
          SettingsSwitchTile(
            icon: Icons.celebration_rounded,
            color: const Color(0xFF16A34A),
            title: l10n.notifEid,
            value: prefs.eid,
            onChanged: (v) => save(prefs.copyWith(eid: v)),
          ),
        ],
      ),
      SettingsGroup(
        title: l10n.holyDaysTitle,
        children: [
          SettingsSwitchTile(
            icon: Icons.mode_night_rounded,
            color: kGoldDeep,
            title: l10n.holyDaysNotify,
            subtitle: l10n.holyDaysNotifyHint,
            value: prefs.holyDays,
            onChanged: (v) => save(prefs.copyWith(holyDays: v)),
          ),
          SettingsSwitchTile(
            icon: Icons.mosque_rounded,
            color: const Color(0xFF0F766E),
            title: l10n.fridayNotify,
            subtitle: l10n.fridayNotifyHint(prefs.fridayMinutes),
            value: prefs.friday,
            onChanged: (v) => save(prefs.copyWith(friday: v)),
          ),
          if (prefs.friday)
            SettingsTile(
              icon: Icons.timer_outlined,
              color: const Color(0xFF0F766E),
              title: l10n.notifSahurBefore,
              trailing: _Value(l10n.minutesShort(prefs.fridayMinutes)),
              onTap: () async {
                final picked = await showAppSheet<int>(
                  context,
                  builder: (c) => _OptionSheet<int>(
                    title: l10n.fridayNotify,
                    options: {
                      for (final m in const [30, 45, 60, 90, 120])
                        m: l10n.minutesBefore(m),
                    },
                    selected: prefs.fridayMinutes,
                  ),
                );
                if (picked != null) {
                  await save(prefs.copyWith(fridayMinutes: picked));
                }
              },
            ),
          SettingsTile(
            icon: Icons.event_note_rounded,
            color: const Color(0xFF16A34A),
            title: l10n.holyDaysAll,
            onTap: () => context.push('/holy-days'),
          ),
        ],
      ),
      if (until != null && calc != null)
        Padding(
          padding: const EdgeInsets.only(top: Space.lg),
          child: Text(
            '${l10n.notifUntil(DateFormat.MMMMEEEEd(localeTag(context)).add_Hm().format(calc.local(until)))}'
            '${ios ? '\n${l10n.notifIosHint}' : ''}',
            style: theme.textTheme.bodySmall,
          ),
        ),
    ];
    return SecondaryPage(
      title: l10n.settingsNotifications,
      placement: 'notifications',
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          sliver: SliverList.list(children: sections),
        ),
      ],
    );
  }
}

class _PrayerRow extends StatelessWidget {
  const _PrayerRow({
    required this.prayer,
    required this.prefs,
    required this.onChanged,
  });

  final Prayer prayer;
  final NotificationPrefs prefs;
  final ValueChanged<NotificationPrefs> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final before = prefs.preAlertOf(prayer);
    final on = prefs.isOn(prayer);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.md,
        vertical: Space.xs,
      ),
      child: Row(
        children: [
          IconBubble(
            icon: prayerIcon(prayer),
            color: theme.colorScheme.primary,
            size: 36,
            filled: true,
          ),
          const Gap(Space.md),
          Expanded(
            child: Text(
              prayerName(l10n, prayer),
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          PopupMenuButton<int>(
            tooltip: l10n.notifBefore,
            initialValue: before,
            onSelected: (m) => onChanged(prefs.withPreAlert(prayer, m)),
            itemBuilder: (c) => [
              PopupMenuItem(value: 0, child: Text(l10n.notifBeforeNone)),
              for (final m in kPreAlertOptions)
                PopupMenuItem(value: m, child: Text(l10n.minutesBefore(m))),
            ],
            child: Pill(
              icon: Icons.alarm_add_rounded,
              color: before > 0 ? null : theme.colorScheme.onSurfaceVariant,
              label: before > 0 ? l10n.minutesShort(before) : l10n.notifBefore,
            ),
          ),
          Switch(
            value: on,
            onChanged: (v) => onChanged(prefs.withAtTime(prayer, v)),
          ),
        ],
      ),
    );
  }
}

class _VerseTimeRow extends StatelessWidget {
  const _VerseTimeRow({
    required this.slot,
    required this.prefs,
    required this.premium,
    required this.onChanged,
  });

  final int slot;
  final NotificationPrefs prefs;
  final bool premium;
  final ValueChanged<NotificationPrefs> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final minutes = prefs.verseTimes[slot];
    final active = slot == 0 || (premium && slot < prefs.versesPerDay);
    final time = TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
    return SettingsTile(
      icon: slot == 0 ? Icons.schedule_rounded : Icons.add_alarm_rounded,
      color: active ? kGoldDeep : Theme.of(context).colorScheme.outline,
      title: l10n.notifVerseSlot(slot + 1),
      subtitle: slot == 0 ? null : l10n.notifVerseExtra,
      trailing: slot > 0 && !premium
          ? const PremiumBadge()
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (active) _Value(time.format(context)),
                if (slot > 0)
                  Switch(
                    value: active,
                    onChanged: (v) => onChanged(
                      prefs.copyWith(versesPerDay: v ? slot + 1 : slot),
                    ),
                  ),
              ],
            ),
      onTap: () async {
        if (slot > 0 && !premium) {
          await context.push('/paywall?source=verses');
          return;
        }
        final picked = await showTimePicker(
          context: context,
          initialTime: time,
        );
        if (picked == null) return;
        final times = [...prefs.verseTimes];
        times[slot] = picked.hour * 60 + picked.minute;
        onChanged(
          prefs.copyWith(
            verseTimes: times,
            versesPerDay: slot + 1 > prefs.versesPerDay
                ? slot + 1
                : prefs.versesPerDay,
          ),
        );
      },
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.icon,
    required this.color,
    required this.text,
    required this.action,
    required this.onAction,
  });

  final IconData icon;
  final Color color;
  final String text;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: Space.md),
      child: AppCard(
        color: color.withValues(alpha: 0.1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: color),
                const Gap(Space.sm),
                Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
              ],
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: onAction, child: Text(action)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Value extends StatelessWidget {
  const _Value(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _OptionSheet<T> extends StatelessWidget {
  const _OptionSheet({
    required this.title,
    required this.options,
    required this.selected,
  });

  final String title;
  final Map<T, String> options;
  final T selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.xs,
                0,
                Space.xs,
                Space.sm,
              ),
              child: Text(title, style: theme.textTheme.titleLarge),
            ),
            for (final e in options.entries)
              ListTile(
                title: Text(e.value),
                trailing: e.key == selected
                    ? Icon(
                        Icons.check_circle_rounded,
                        color: theme.colorScheme.primary,
                      )
                    : const SizedBox(width: 24),
                onTap: () => Navigator.of(context).pop(e.key),
              ),
          ],
        ),
      ),
    );
  }
}
