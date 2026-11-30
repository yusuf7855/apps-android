import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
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

    Future<void> toggle(
      bool value,
      FastingProfile Function(FastingProfile p) update,
    ) async {
      if (value) {
        await ref.read(notificationServiceProvider).requestPermission();
      }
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
          subtitle: l10n.notifyCompleteSub,
          value: profile.notifyComplete,
          onChanged: (v) => toggle(v, (p) => p.copyWith(notifyComplete: v)),
        ),
        SettingsSwitchTile(
          icon: Icons.hourglass_bottom_rounded,
          color: const Color(0xFF8B5CF6),
          title: l10n.notifyHalfway,
          subtitle: l10n.notifyHalfwaySub,
          value: profile.notifyHalfway,
          onChanged: (v) => toggle(v, (p) => p.copyWith(notifyHalfway: v)),
        ),
        SettingsSwitchTile(
          icon: Icons.restaurant_rounded,
          color: const Color(0xFF14B8A6),
          title: l10n.notifyStart,
          subtitle: l10n.notifyStartSub,
          value: profile.notifyStart,
          onChanged: (v) => toggle(v, (p) => p.copyWith(notifyStart: v)),
        ),
      ],
    );
  }
}
