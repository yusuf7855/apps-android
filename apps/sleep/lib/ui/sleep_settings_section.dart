import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../services/notification_access.dart';
import '../state/providers.dart';
import 'format.dart';

/// Sleep rows injected into the shared settings screen: goal, schedule,
/// bedtime reminder, morning nudge and the "not a medical device" note.
class SleepSettingsSection extends ConsumerWidget {
  const SleepSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final profile = ref.watch(profileProvider);
    final repo = ref.read(sleepRepositoryProvider);

    Future<void> save(SleepProfile Function(SleepProfile p) update) =>
        repo.saveProfile(update(ref.read(profileProvider)));

    Future<int?> pickClock(int minutes) async {
      final picked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
      );
      return picked == null ? null : picked.hour * 60 + picked.minute;
    }

    // Reminders are on only with notifications allowed: turned off in the
    // system settings, the switches show off and say why.
    final allowed = ref.watch(notificationsAllowedProvider).value ?? true;
    final bedtimeOn = profile.bedtimeReminder && allowed;
    final morningOn = profile.morningNudge && allowed;

    Future<void> toggle(
      String name,
      bool value,
      SleepProfile Function(SleepProfile p) update,
    ) async {
      if (value && !await allowNotificationsForReminder(context, ref)) {
        return;
      }
      ref.track('reminder_toggle', {'kind': name, 'on': value});
      await save(update);
    }

    final reminderAt =
        (profile.bedtimeMinutes - profile.reminderLead) % kMinutesPerDay;
    final value = theme.textTheme.titleMedium;
    return SettingsGroup(
      title: l10n.sleepSection,
      children: [
        SettingsTile(
          icon: Icons.flag_rounded,
          color: const Color(0xFF6366F1),
          title: l10n.sleepGoal,
          subtitle: l10n.sleepGoalSub,
          trailing: Text(formatDuration(l10n, profile.goal), style: value),
          onTap: () async {
            final minutes = await showAppSheet<int>(
              context,
              builder: (_) => GoalSheet(initial: profile.goalMinutes),
            );
            if (minutes == null) return;
            ref.track('goal_changed', {'hours': minutes / 60});
            await save((p) => p.copyWith(goalMinutes: minutes));
          },
        ),
        SettingsTile(
          icon: Icons.bedtime_rounded,
          color: const Color(0xFF1E3A8A),
          title: l10n.targetBedtime,
          trailing: Text(
            formatClock(context, profile.bedtimeMinutes),
            style: value,
          ),
          onTap: () async {
            final m = await pickClock(profile.bedtimeMinutes);
            if (m != null) await save((p) => p.copyWith(bedtimeMinutes: m));
          },
        ),
        SettingsTile(
          icon: Icons.wb_sunny_rounded,
          color: const Color(0xFFF59E0B),
          title: l10n.targetWake,
          trailing: Text(
            formatClock(context, profile.wakeMinutes),
            style: value,
          ),
          onTap: () async {
            final m = await pickClock(profile.wakeMinutes);
            if (m != null) await save((p) => p.copyWith(wakeMinutes: m));
          },
        ),
        SettingsSwitchTile(
          icon: Icons.notifications_active_rounded,
          color: const Color(0xFF8B5CF6),
          title: l10n.bedtimeReminder,
          subtitle: profile.bedtimeReminder && !allowed
              ? l10n.reminderBlocked
              : profile.reminderLead == 0
              ? l10n.bedtimeReminderAtSub(formatClock(context, reminderAt))
              : l10n.bedtimeReminderSub(
                  profile.reminderLead,
                  formatClock(context, reminderAt),
                ),
          value: bedtimeOn,
          onChanged: (v) =>
              toggle('bedtime', v, (p) => p.copyWith(bedtimeReminder: v)),
        ),
        if (bedtimeOn)
          SettingsTile(
            icon: Icons.timer_outlined,
            color: const Color(0xFF0EA5E9),
            title: l10n.reminderLead,
            trailing: Text(
              l10n.leadMinutes(profile.reminderLead),
              style: value,
            ),
            onTap: () async {
              final lead = await showAppSheet<int>(
                context,
                builder: (_) => _LeadSheet(selected: profile.reminderLead),
              );
              if (lead == null) return;
              await save((p) => p.copyWith(reminderLead: lead));
            },
          ),
        SettingsSwitchTile(
          icon: Icons.light_mode_rounded,
          color: const Color(0xFFF97316),
          title: l10n.morningNudge,
          subtitle: profile.morningNudge && !allowed
              ? l10n.reminderBlocked
              : l10n.morningNudgeSub(
                  formatClock(context, profile.morningNudgeMinutes),
                ),
          value: morningOn,
          onChanged: (v) =>
              toggle('morning', v, (p) => p.copyWith(morningNudge: v)),
        ),
        SettingsTile(
          icon: Icons.health_and_safety_rounded,
          color: const Color(0xFF14B8A6),
          title: l10n.notMedicalTitle,
          subtitle: l10n.notMedicalBody,
        ),
      ],
    );
  }
}

/// Sleep goal in 15-minute steps.
class GoalSheet extends StatefulWidget {
  const GoalSheet({super.key, required this.initial});

  final int initial;

  @override
  State<GoalSheet> createState() => _GoalSheetState();
}

class _GoalSheetState extends State<GoalSheet> {
  late int _minutes = widget.initial;

  void _step(int delta) {
    final next = (_minutes + delta).clamp(kMinGoalMinutes, kMaxGoalMinutes);
    if (next == _minutes) return;
    Haptics.selection();
    setState(() => _minutes = next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final core = CoreLocalizations.of(context);
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.sleepGoal, style: theme.textTheme.titleLarge),
            const Gap(Space.xs),
            Text(
              l10n.goalHint,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const Gap(Space.lg),
            Row(
              children: [
                CircleIconButton(
                  icon: Icons.remove_rounded,
                  tooltip: l10n.less,
                  onPressed: _minutes > kMinGoalMinutes
                      ? () => _step(-kGoalStepMinutes)
                      : null,
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: Motion.fast,
                    child: FittedBox(
                      key: ValueKey(_minutes),
                      fit: BoxFit.scaleDown,
                      child: Text(
                        formatDuration(l10n, Duration(minutes: _minutes)),
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
                CircleIconButton(
                  icon: Icons.add_rounded,
                  tooltip: l10n.more,
                  onPressed: _minutes < kMaxGoalMinutes
                      ? () => _step(kGoalStepMinutes)
                      : null,
                ),
              ],
            ),
            const Gap(Space.xl),
            GradientButton(
              label: core.commonSave,
              icon: Icons.check_rounded,
              onPressed: () => Navigator.of(context).pop(_minutes),
            ),
          ],
        ),
      ),
    );
  }
}

class _LeadSheet extends StatelessWidget {
  const _LeadSheet({required this.selected});

  final int selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: Space.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.reminderLead, style: theme.textTheme.titleLarge),
            const Gap(Space.sm),
            for (final lead in kReminderLeads)
              ListTile(
                title: Text(lead == 0 ? l10n.atBedtime : l10n.leadBefore(lead)),
                trailing: lead == selected
                    ? Icon(
                        Icons.check_rounded,
                        color: theme.colorScheme.primary,
                      )
                    : null,
                onTap: () => Navigator.of(context).pop(lead),
              ),
          ],
        ),
      ),
    );
  }
}
