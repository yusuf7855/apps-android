import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import '../services/notification_access.dart';
import '../services/reminder_scheduler.dart';
import '../state/providers.dart';

/// Habit-specific rows injected into the shared settings screen.
class HabitSettingsSection extends ConsumerWidget {
  const HabitSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final evening = ref.watch(eveningReminderProvider);
    final archived = ref.watch(archivedHabitsProvider);
    final time = TimeOfDay(
      hour: evening.minutes ~/ 60,
      minute: evening.minutes % 60,
    );
    // On only with notifications allowed: turned off in the system
    // settings (or never allowed), the switch shows off and says why.
    final allowed = ref.watch(notificationsAllowedProvider).value ?? true;
    final eveningOn = evening.enabled && allowed;
    return SettingsGroup(
      title: l10n.habitsSection,
      children: [
        SettingsSwitchTile(
          icon: Icons.nightlight_round,
          color: const Color(0xFFF97316),
          title: l10n.eveningReminder,
          subtitle: evening.enabled && !allowed
              ? l10n.reminderBlocked
              : l10n.eveningReminderSub,
          value: eveningOn,
          onChanged: (v) async {
            if (v && !await allowNotificationsForReminder(context, ref)) {
              return;
            }
            ref.track('evening_reminder_toggle', {'on': v});
            await ref.read(eveningReminderProvider.notifier).setEnabled(v);
          },
        ),
        if (eveningOn)
          SettingsTile(
            icon: Icons.schedule_rounded,
            color: const Color(0xFFF97316),
            title: l10n.reminder,
            trailing: Text(time.format(context)),
            onTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: time,
              );
              if (picked != null) {
                await ref
                    .read(eveningReminderProvider.notifier)
                    .setMinutes(picked.hour * 60 + picked.minute);
              }
            },
          ),
        SettingsTile(
          icon: Icons.archive_rounded,
          color: const Color(0xFF64748B),
          title: l10n.archived,
          trailing: Text('${archived.length}'),
          onTap: () => showAppSheet<void>(
            context,
            builder: (_) => const _ArchivedSheet(),
          ),
        ),
      ],
    );
  }
}

class _ArchivedSheet extends ConsumerWidget {
  const _ArchivedSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final archived = ref.watch(archivedHabitsProvider);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(Space.xs),
              child: Text(
                l10n.archived,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            if (archived.isEmpty)
              Padding(
                padding: const EdgeInsets.all(Space.lg),
                child: Center(child: Text(l10n.archivedEmpty)),
              ),
            for (final h in archived)
              ListTile(
                leading: IconBubble(
                  emoji: h.emoji,
                  color: Color(h.color),
                  size: 40,
                ),
                title: Text(h.name),
                trailing: TextButton(
                  onPressed: () => ref
                      .read(habitRepositoryProvider)
                      .save(h.copyWith(archived: false)),
                  child: Text(l10n.unarchive),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
