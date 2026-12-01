import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../services/notification_access.dart';
import '../state/providers.dart';
import 'widgets.dart';

class WaterSettingsSection extends ConsumerWidget {
  const WaterSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final profile = ref.watch(currentProfileProvider);
    final repo = ref.read(waterRepositoryProvider);
    String time(int minutes) =>
        DateFormat.Hm(locale)
            .format(DateTime(2024, 1, 1, minutes ~/ 60, minutes % 60));

    // On only with notifications allowed: turned off in the system
    // settings (or never allowed), the switch shows off and says why.
    final allowed = ref.watch(notificationsAllowedProvider).value ?? true;
    final remindersOn = profile.remindersEnabled && allowed;

    Future<int?> pickTime(int initial) async {
      final picked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: initial ~/ 60, minute: initial % 60),
      );
      return picked == null ? null : picked.hour * 60 + picked.minute;
    }

    /// A window that ends before it starts is refused out loud.
    Future<void> saveWindow({int? start, int? end}) async {
      final from = start ?? profile.startMinutes;
      final until = end ?? profile.endMinutes;
      if (from >= until) {
        if (context.mounted) showToast(context, l10n.reminderWindowInvalid);
        return;
      }
      await repo.saveProfile(
        profile.copyWith(startMinutes: from, endMinutes: until),
      );
    }

    return SettingsGroup(
      title: l10n.hydrationSection,
      children: [
        SettingsTile(
          icon: Icons.flag_rounded,
          color: const Color(0xFF0EA5E9),
          title: l10n.dailyGoal,
          trailing: _Value(formatVolume(profile.goalMl, profile.unit, locale)),
          onTap: () =>
              showAppSheet<void>(context, builder: (_) => const GoalSheet()),
        ),
        SettingsTile(
          icon: Icons.straighten_rounded,
          color: const Color(0xFF0EA5E9),
          title: l10n.unit,
          trailing: SegmentedButton<VolumeUnit>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: VolumeUnit.ml, label: Text('ml')),
              ButtonSegment(value: VolumeUnit.oz, label: Text('oz')),
            ],
            selected: {profile.unit},
            onSelectionChanged: (v) =>
                repo.saveProfile(profile.copyWith(unit: v.first)),
          ),
        ),
        SettingsSwitchTile(
          icon: Icons.notifications_active_rounded,
          color: const Color(0xFFF97316),
          title: l10n.reminders,
          subtitle: profile.remindersEnabled && !allowed
              ? l10n.reminderBlocked
              : l10n.remindersSub(
                  profile.intervalHours,
                  time(profile.startMinutes),
                  time(profile.endMinutes),
                ),
          value: remindersOn,
          onChanged: (v) async {
            if (v && !await allowNotificationsForReminder(context, ref)) {
              return;
            }
            ref.track('reminders_toggle', {'on': v});
            await repo.saveProfile(
              ref.read(currentProfileProvider).copyWith(remindersEnabled: v),
            );
          },
        ),
        if (remindersOn) ...[
          SettingsTile(
            icon: Icons.timelapse_rounded,
            color: const Color(0xFFF97316),
            title: l10n.interval,
            // The value under the title and a sheet: a dropdown here ran
            // off the row with large text or a long language.
            subtitle: l10n.everyHours(profile.intervalHours),
            onTap: () async {
              final hours = await showAppSheet<int>(
                context,
                builder: (_) => _IntervalSheet(selected: profile.intervalHours),
              );
              if (hours == null || hours == profile.intervalHours) return;
              await repo.saveProfile(profile.copyWith(intervalHours: hours));
            },
          ),
          SettingsTile(
            icon: Icons.wb_sunny_rounded,
            color: const Color(0xFFF59E0B),
            title: l10n.startTime,
            trailing: _Value(time(profile.startMinutes)),
            onTap: () async {
              final m = await pickTime(profile.startMinutes);
              if (m != null) await saveWindow(start: m);
            },
          ),
          SettingsTile(
            icon: Icons.bedtime_rounded,
            color: const Color(0xFF6366F1),
            title: l10n.endTime,
            trailing: _Value(time(profile.endMinutes)),
            onTap: () async {
              final m = await pickTime(profile.endMinutes);
              if (m != null) await saveWindow(end: m);
            },
          ),
        ],
      ],
    );
  }
}

/// A settings value with a chevron: the row opens a picker.
class _Value extends StatelessWidget {
  const _Value(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium,
          ),
        ),
        Icon(
          Icons.chevron_right_rounded,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ],
    );
  }
}

/// How often reminders come: every 1 to 4 hours.
class _IntervalSheet extends StatelessWidget {
  const _IntervalSheet({required this.selected});

  final int selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(Space.xs),
              child: Text(l10n.interval, style: theme.textTheme.titleLarge),
            ),
            for (var h = 1; h <= 4; h++)
              ListTile(
                title: Text(l10n.everyHours(h)),
                trailing: h == selected
                    ? Icon(
                        Icons.check_rounded,
                        color: theme.colorScheme.primary,
                      )
                    : null,
                selected: h == selected,
                onTap: () => Navigator.of(context).pop(h),
              ),
          ],
        ),
      ),
    );
  }
}
