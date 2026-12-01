import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/profile.dart';
import '../l10n/gen/app_localizations.dart';
import '../services/notification_access.dart';
import '../state/providers.dart';
import 'format.dart';
import 'sheets.dart';

/// Tasbih rows injected into the shared settings screen: daily goal,
/// theme, click sound and the daily reminder.
class TesbihSettingsSection extends ConsumerWidget {
  const TesbihSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final profile = ref.watch(profileProvider);
    final palette = ref.watch(paletteProvider);
    final repo = ref.read(tesbihRepositoryProvider);
    final value = theme.textTheme.titleMedium;
    final time = formatMinutes(context, profile.reminderMinutes);
    // On only with notifications allowed: turned off in the system
    // settings, the switch shows off and says why.
    final allowed = ref.watch(notificationsAllowedProvider).value ?? true;
    final reminderOn = profile.reminderOn && allowed;

    Future<void> save(TesbihProfile Function(TesbihProfile p) update) =>
        repo.saveProfile(update(ref.read(profileProvider)));

    Future<void> pickTime() async {
      final picked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(
          hour: profile.reminderMinutes ~/ 60,
          minute: profile.reminderMinutes % 60,
        ),
      );
      if (picked == null) return;
      await save(
        (p) => p.copyWith(reminderMinutes: picked.hour * 60 + picked.minute),
      );
      ref.track('reminder_time_set', {'hour': picked.hour});
    }

    return SettingsGroup(
      title: l10n.tesbihSection,
      children: [
        SettingsTile(
          icon: Icons.flag_rounded,
          color: const Color(0xFF7A3B69),
          title: l10n.dailyGoal,
          subtitle: l10n.dailyGoalSub,
          trailing: Text(formatCount(context, profile.dailyGoal), style: value),
          onTap: () => editDailyGoal(context, ref),
        ),
        SettingsTile(
          icon: Icons.palette_rounded,
          color: const Color(0xFFC2865E),
          title: l10n.themeSetting,
          trailing: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.32,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Text(paletteName(l10n, palette), style: value),
            ),
          ),
          onTap: () => context.push('/themes'),
        ),
        SettingsSwitchTile(
          icon: Icons.volume_up_rounded,
          color: const Color(0xFF0EA5E9),
          title: l10n.clickSound,
          subtitle: l10n.clickSoundSub,
          value: profile.sound,
          onChanged: (v) {
            ref.track('click_sound_toggle', {'on': v});
            save((p) => p.copyWith(sound: v));
          },
        ),
        SettingsSwitchTile(
          icon: Icons.notifications_active_rounded,
          color: const Color(0xFFF59E0B),
          title: l10n.reminder,
          subtitle: profile.reminderOn && !allowed
              ? l10n.reminderBlocked
              : l10n.reminderSub(time),
          value: reminderOn,
          onChanged: (v) async {
            if (v && !await allowNotificationsForReminder(context, ref)) {
              return;
            }
            ref.track('reminder_toggle', {'on': v, 'source': 'settings'});
            await save((p) => p.copyWith(reminderOn: v));
          },
        ),
        if (reminderOn)
          SettingsTile(
            icon: Icons.schedule_rounded,
            color: const Color(0xFF6366F1),
            title: l10n.reminderTime,
            trailing: Text(time, style: value),
            onTap: pickTime,
          ),
      ],
    );
  }
}
