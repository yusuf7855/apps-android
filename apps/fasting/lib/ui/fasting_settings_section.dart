import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../services/notification_access.dart';
import '../state/providers.dart';
import 'format.dart';
import 'plan_sheet.dart';

/// Fasting rows injected into the shared settings screen: plan and the
/// three notification toggles.
class FastingSettingsSection extends ConsumerWidget {
  const FastingSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(currentProfileProvider);
    final plan = ref.watch(activePlanProvider);
    final repo = ref.read(fastingRepositoryProvider);
    // An alert is on only with notifications allowed: turned off in the
    // system settings (or never allowed), its switch shows off and says
    // why.
    final allowed = ref.watch(notificationsAllowedProvider).value ?? true;
    String sub(bool on, String text) =>
        on && !allowed ? l10n.reminderBlocked : text;

    Future<void> toggle(
      String alert,
      bool value,
      FastingProfile Function(FastingProfile p) update,
    ) async {
      if (value && !await allowNotificationsForReminder(context, ref)) {
        return;
      }
      ref.track('alert_toggle', {'alert': alert, 'on': value});
      await repo.saveProfile(update(ref.read(currentProfileProvider)));
    }

    return SettingsGroup(
      title: l10n.fastingSection,
      children: [
        SettingsTile(
          icon: Icons.timelapse_rounded,
          color: const Color(0xFFF43F5E),
          title: l10n.plan,
          subtitle: planSummary(l10n, plan),
          trailing: Text(
            plan.label,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          onTap: () => pickPlan(context, ref),
        ),
        SettingsSwitchTile(
          icon: Icons.emoji_events_rounded,
          color: const Color(0xFFF59E0B),
          title: l10n.notifyComplete,
          subtitle: sub(profile.notifyComplete, l10n.notifyCompleteSub),
          value: profile.notifyComplete && allowed,
          onChanged: (v) =>
              toggle('complete', v, (p) => p.copyWith(notifyComplete: v)),
        ),
        SettingsSwitchTile(
          icon: Icons.hourglass_bottom_rounded,
          color: const Color(0xFF8B5CF6),
          title: l10n.notifyHalfway,
          subtitle: sub(profile.notifyHalfway, l10n.notifyHalfwaySub),
          value: profile.notifyHalfway && allowed,
          onChanged: (v) =>
              toggle('halfway', v, (p) => p.copyWith(notifyHalfway: v)),
        ),
        SettingsSwitchTile(
          icon: Icons.restaurant_rounded,
          color: const Color(0xFF14B8A6),
          title: l10n.notifyStart,
          subtitle: sub(profile.notifyStart, l10n.notifyStartSub),
          value: profile.notifyStart && allowed,
          onChanged: (v) =>
              toggle('start', v, (p) => p.copyWith(notifyStart: v)),
        ),
      ],
    );
  }
}
