import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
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

    Future<int?> pickTime(int initial) async {
      final picked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: initial ~/ 60, minute: initial % 60),
      );
      return picked == null ? null : picked.hour * 60 + picked.minute;
    }

    return SettingsGroup(
      title: l10n.hydrationSection,
      children: [
        SettingsTile(
          icon: Icons.flag_rounded,
          color: const Color(0xFF0EA5E9),
          title: l10n.dailyGoal,
          trailing: Text(formatVolume(profile.goalMl, profile.unit, locale)),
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
          subtitle: l10n.remindersSub(
            profile.intervalHours,
            time(profile.startMinutes),
            time(profile.endMinutes),
          ),
          value: profile.remindersEnabled,
          onChanged: (v) async {
            if (v) {
              await ref.read(notificationServiceProvider).requestPermission();
            }
            await repo.saveProfile(profile.copyWith(remindersEnabled: v));
          },
        ),
        if (profile.remindersEnabled) ...[
          SettingsTile(
            icon: Icons.timelapse_rounded,
            color: const Color(0xFFF97316),
            title: l10n.interval,
            trailing: DropdownButton<int>(
              value: profile.intervalHours,
              underline: const SizedBox.shrink(),
              items: [
                for (var h = 1; h <= 4; h++)
                  DropdownMenuItem(value: h, child: Text(l10n.everyHours(h))),
              ],
              onChanged: (h) => h == null
                  ? null
                  : repo.saveProfile(profile.copyWith(intervalHours: h)),
            ),
          ),
          SettingsTile(
            icon: Icons.wb_sunny_rounded,
            color: const Color(0xFFF59E0B),
            title: l10n.startTime,
            trailing: Text(time(profile.startMinutes)),
            onTap: () async {
              final m = await pickTime(profile.startMinutes);
              if (m != null && m < profile.endMinutes) {
                await repo.saveProfile(profile.copyWith(startMinutes: m));
              }
            },
          ),
          SettingsTile(
            icon: Icons.bedtime_rounded,
            color: const Color(0xFF6366F1),
            title: l10n.endTime,
            trailing: Text(time(profile.endMinutes)),
            onTap: () async {
              final m = await pickTime(profile.endMinutes);
              if (m != null && m > profile.startMinutes) {
                await repo.saveProfile(profile.copyWith(endMinutes: m));
              }
            },
          ),
        ],
      ],
    );
  }
}
