import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';

/// Large volume readout over a slider from [kMinCupMl] to [kMaxCupMl] in
/// [kCupStepMl] steps, labelled in the user's unit.
class VolumeSlider extends StatelessWidget {
  const VolumeSlider({
    super.key,
    required this.ml,
    required this.unit,
    required this.onChanged,
  });

  final int ml;
  final VolumeUnit unit;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final label = formatVolume(ml, unit, locale);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: theme.textTheme.displaySmall),
        Slider(
          value: ml.clamp(kMinCupMl, kMaxCupMl).toDouble(),
          min: kMinCupMl.toDouble(),
          max: kMaxCupMl.toDouble(),
          divisions: (kMaxCupMl - kMinCupMl) ~/ kCupStepMl,
          label: label,
          onChanged: (v) {
            final next = v.round();
            if (next == ml) return;
            Haptics.selection();
            onChanged(next);
          },
        ),
      ],
    );
  }
}

/// Premium: changes the amount quick-add button [index] logs. The sizes
/// live in [WaterProfile.customSizes], so they are part of backups.
class CupSizeSheet extends ConsumerStatefulWidget {
  const CupSizeSheet({super.key, required this.index});

  final int index;

  @override
  ConsumerState<CupSizeSheet> createState() => _CupSizeSheetState();
}

class _CupSizeSheetState extends ConsumerState<CupSizeSheet> {
  late int _ml = ref.read(currentProfileProvider).quickSizes[widget.index];

  Future<void> _save(WaterProfile profile) async {
    ref.track('cup_size_changed', {'slot': widget.index, 'ml': _ml});
    await ref
        .read(waterRepositoryProvider)
        .saveProfile(profile.withQuickSize(widget.index, _ml));
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _reset(WaterProfile profile) async {
    ref.track('cup_sizes_reset');
    await ref
        .read(waterRepositoryProvider)
        .saveProfile(profile.copyWith(customSizes: const []));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final core = CoreLocalizations.of(context);
    final theme = Theme.of(context);
    final profile = ref.watch(currentProfileProvider);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.cupSizeTitle, style: theme.textTheme.titleLarge),
            const Gap(Space.xxs),
            Text(
              l10n.cupSizeHint,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const Gap(Space.lg),
            VolumeSlider(
              ml: _ml,
              unit: profile.unit,
              onChanged: (v) => setState(() => _ml = v),
            ),
            const Gap(Space.md),
            GradientButton(
              label: core.commonSave,
              icon: Icons.check_rounded,
              onPressed: () => _save(profile),
            ),
            if (profile.customSizes.isNotEmpty) ...[
              const Gap(Space.xs),
              TextButton(
                onPressed: () => _reset(profile),
                child: Text(l10n.cupSizesReset),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
