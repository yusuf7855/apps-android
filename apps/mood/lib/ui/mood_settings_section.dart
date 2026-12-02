import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import '../services/notification_access.dart';
import '../state/providers.dart';
import 'mood_style.dart';
import 'tags.dart';

/// Journal rows injected into the shared settings screen: daily reminder,
/// activities and the "not a medical tool" note.
class MoodSettingsSection extends ConsumerWidget {
  const MoodSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(currentProfileProvider);
    final repo = ref.read(moodRepositoryProvider);
    final time = formatMinutes(context, profile.reminderMinutes);
    // On only with notifications allowed: turned off in the system
    // settings, the switch shows off and says why.
    final allowed = ref.watch(notificationsAllowedProvider).value ?? true;
    final reminderOn = profile.reminderOn && allowed;

    Future<void> pickTime() async {
      final picked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(
          hour: profile.reminderMinutes ~/ 60,
          minute: profile.reminderMinutes % 60,
        ),
      );
      if (picked == null) return;
      await repo.saveProfile(
        ref
            .read(currentProfileProvider)
            .copyWith(reminderMinutes: picked.hour * 60 + picked.minute),
      );
    }

    return SettingsGroup(
      title: l10n.journalSection,
      children: [
        SettingsSwitchTile(
          icon: Icons.notifications_active_rounded,
          color: const Color(0xFF10B981),
          title: l10n.reminder,
          subtitle: profile.reminderOn && !allowed
              ? l10n.reminderBlocked
              : l10n.reminderSub(time),
          value: reminderOn,
          onChanged: (v) async {
            if (v && !await allowNotificationsForReminder(context, ref)) {
              return;
            }
            ref.track('reminder_toggle', {'on': v});
            await repo.saveProfile(
              ref.read(currentProfileProvider).copyWith(reminderOn: v),
            );
          },
        ),
        if (reminderOn)
          SettingsTile(
            icon: Icons.schedule_rounded,
            color: const Color(0xFF0E7490),
            title: l10n.reminderTime,
            trailing: Text(
              time,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            onTap: pickTime,
          ),
        SettingsTile(
          icon: Icons.sell_rounded,
          color: const Color(0xFFF59E0B),
          title: l10n.manageTags,
          subtitle: l10n.manageTagsSub,
          onTap: () => showAppSheet<void>(
            context,
            builder: (_) => const ManageTagsSheet(),
          ),
        ),
        SettingsTile(
          icon: Icons.favorite_rounded,
          color: const Color(0xFFEC4899),
          title: l10n.notMedicalTitle,
          subtitle: l10n.notMedicalBody,
        ),
      ],
    );
  }
}
