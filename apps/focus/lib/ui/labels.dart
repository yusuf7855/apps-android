import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'format.dart';
import 'widgets.dart';

/// A pill with a label's emoji and name.
class LabelChip extends StatelessWidget {
  const LabelChip({
    super.key,
    required this.emoji,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String emoji;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// Shown instead of the emoji (e.g. "+" on the add chip).
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brand = BrandTheme.of(context);
    return Semantics(
      selected: selected,
      child: Pressable(
        onTap: onTap,
        semanticLabel: label,
        child: AnimatedContainer(
          duration: Motion.normal,
          curve: Motion.standard,
          padding: const EdgeInsets.fromLTRB(
            Space.sm,
            Space.xs,
            Space.md,
            Space.xs,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Radii.pill),
            gradient: selected
                ? LinearGradient(
                    colors: [
                      for (final c in brand.gradient) c.withValues(alpha: 0.22),
                    ],
                  )
                : null,
            color: selected ? null : scheme.surfaceContainer,
            border: Border.all(
              color: selected
                  ? scheme.primary.withValues(alpha: 0.8)
                  : brand.cardBorder,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null)
                Icon(icon, size: 18, color: scheme.primary)
              else
                Text(
                  emoji,
                  style: const TextStyle(fontSize: 16, height: 1.2),
                  textScaler: TextScaler.noScaling,
                ),
              const Gap(Space.xxs + 2),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: selected ? scheme.onSurface : null,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Every label as a chip ("No label" first), plus "New label" when
/// [onAdd] is set. [selected] null = no label.
class LabelWrap extends ConsumerWidget {
  const LabelWrap({
    super.key,
    required this.selected,
    required this.onSelect,
    this.onAdd,
  });

  final String? selected;
  final ValueChanged<String?> onSelect;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final labels = ref.watch(allLabelsProvider);
    final known = labels.any((l) => l.id == selected);
    return Wrap(
      spacing: Space.xs,
      runSpacing: Space.xs,
      children: [
        LabelChip(
          key: const ValueKey('none'),
          emoji: '⏱️',
          label: l10n.noLabel,
          selected: selected == null || !known,
          onTap: () {
            Haptics.selection();
            onSelect(null);
          },
        ),
        for (final (i, label) in labels.indexed)
          LabelChip(
            key: ValueKey(label.id),
            emoji: label.emoji,
            label: labelName(l10n, label),
            selected: selected == label.id,
            onTap: () {
              Haptics.selection();
              onSelect(label.id);
            },
          ).animate().fadeIn(delay: (12 * i.clamp(0, 20)).ms),
        if (onAdd != null)
          LabelChip(
            key: const ValueKey('add'),
            emoji: '',
            icon: Icons.add_rounded,
            label: l10n.newLabel,
            selected: false,
            onTap: onAdd!,
          ),
      ],
    );
  }
}

/// The label under the dial: tap to change it.
class LabelButton extends ConsumerWidget {
  const LabelButton({super.key, required this.labelId, required this.onTap});

  final String? labelId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    final label = ref.watch(labelsByIdProvider)[labelId];
    final text = label == null ? l10n.addLabel : labelName(l10n, label);
    return Pressable(
      onTap: onTap,
      semanticLabel: '${l10n.whatAreYouWorkingOn} $text',
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          Space.md,
          Space.xs,
          Space.sm,
          Space.xs,
        ),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(Radii.pill),
          border: Border.all(color: brand.cardBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (label == null)
              Icon(
                Icons.sell_outlined,
                size: 18,
                color: theme.colorScheme.primary,
              )
            else
              Text(
                label.emoji,
                style: const TextStyle(fontSize: 17, height: 1.2),
                textScaler: TextScaler.noScaling,
              ),
            const Gap(Space.xs),
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall,
              ),
            ),
            const Gap(Space.xxs),
            Icon(
              Icons.expand_more_rounded,
              size: 20,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

/// The result of [LabelPickerSheet] (null when dismissed).
class LabelChoice {
  const LabelChoice(this.labelId);

  final String? labelId;
}

/// "What are you working on?": pick a label, or make a new one.
class LabelPickerSheet extends ConsumerWidget {
  const LabelPickerSheet({super.key, required this.selected});

  final String? selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.whatAreYouWorkingOn,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const Gap(Space.lg),
            LabelWrap(
              selected: selected,
              onSelect: (id) => Navigator.of(context).pop(LabelChoice(id)),
              onAdd: () async {
                final id = await createCustomLabel(context, ref);
                if (id != null && context.mounted) {
                  Navigator.of(context).pop(LabelChoice(id));
                }
              },
            ),
            const Gap(Space.md),
            TextButton.icon(
              onPressed: () => showAppSheet<void>(
                context,
                builder: (_) => const ManageLabelsSheet(),
              ),
              icon: const Icon(Icons.tune_rounded, size: 18),
              label: Text(l10n.manageLabels),
            ),
          ],
        ),
      ),
    );
  }
}

/// Opens the "new label" sheet (or the paywall once the free custom labels
/// are used up). Returns the new label's id.
Future<String?> createCustomLabel(BuildContext context, WidgetRef ref) async {
  if (!ref.read(canAddCustomLabelProvider)) {
    await context.push('/paywall?source=labels');
    return null;
  }
  final result = await showAppSheet<(String, String)>(
    context,
    builder: (_) => const NewLabelSheet(),
  );
  if (result == null || !context.mounted) return null;
  final label = await ref
      .read(focusRepositoryProvider)
      .addLabel(result.$1, result.$2);
  // Only that a label was made: never its name.
  ref.track('label_created');
  Haptics.success();
  if (context.mounted) {
    showConfirmation(context, AppLocalizations.of(context).labelCreated(label.name!));
  }
  return label.id;
}

class NewLabelSheet extends StatefulWidget {
  const NewLabelSheet({super.key});

  @override
  State<NewLabelSheet> createState() => _NewLabelSheetState();
}

class _NewLabelSheetState extends State<NewLabelSheet> {
  final _name = TextEditingController();
  String _emoji = kLabelEmojis.first;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    Navigator.of(context).pop((_emoji, name));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.newLabelTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const Gap(Space.md),
            TextField(
              controller: _name,
              autofocus: true,
              maxLength: kMaxLabelNameLength,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: l10n.labelNameHint,
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(Space.sm),
                  child: Text(_emoji, style: const TextStyle(fontSize: 22)),
                ),
              ),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _save(),
            ),
            const Gap(Space.xs),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: Space.xxs,
              runSpacing: Space.xxs,
              children: [
                for (final e in kLabelEmojis)
                  Pressable(
                    onTap: () => setState(() => _emoji = e),
                    semanticLabel: e,
                    child: AnimatedContainer(
                      duration: Motion.fast,
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: e == _emoji
                            ? scheme.primary.withValues(alpha: 0.16)
                            : null,
                        border: Border.all(
                          color: e == _emoji
                              ? scheme.primary
                              : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        e,
                        style: const TextStyle(fontSize: 22),
                        textScaler: TextScaler.noScaling,
                      ),
                    ),
                  ),
              ],
            ),
            const Gap(Space.lg),
            GradientButton(
              label: l10n.createLabel,
              icon: Icons.check_rounded,
              onPressed: _name.text.trim().isEmpty ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}

/// Settings → labels: your own labels (delete with undo right in the
/// sheet, add new) and the built-in ones.
class ManageLabelsSheet extends ConsumerStatefulWidget {
  const ManageLabelsSheet({super.key});

  @override
  ConsumerState<ManageLabelsSheet> createState() => _ManageLabelsSheetState();
}

class _ManageLabelsSheetState extends ConsumerState<ManageLabelsSheet> {
  /// The label just deleted (and whether the timer had it), until undone
  /// or the sheet closes.
  ({FocusLabel label, bool onTimer})? _deleted;

  Future<void> _delete(FocusLabel label) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showConfirmDialog(
      context,
      title: l10n.deleteLabelTitle(label.name ?? ''),
      message: l10n.deleteLabelBody,
      confirmLabel: CoreLocalizations.of(context).commonDelete,
      destructive: true,
    );
    if (!ok || !mounted) return;
    await ref.read(focusRepositoryProvider).removeLabel(label.id);
    final onTimer = ref.read(timerProvider).labelId == label.id;
    if (onTimer) ref.read(timerProvider.notifier).setLabel(null);
    ref.track('label_deleted');
    if (mounted) setState(() => _deleted = (label: label, onTimer: onTimer));
  }

  /// Brings the label back, on the timer too if it was there.
  Future<void> _undo() async {
    final deleted = _deleted;
    if (deleted == null) return;
    setState(() => _deleted = null);
    await ref.read(focusRepositoryProvider).saveLabel(deleted.label);
    if (deleted.onTimer && ref.read(timerProvider).labelId == null) {
      ref.read(timerProvider.notifier).setLabel(deleted.label.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final custom = ref.watch(customLabelsProvider);
    final premium = ref.watch(premiumUnlockedProvider);
    final free = ref.watch(freeCustomLabelsProvider);

    Widget row(FocusLabel label, [Widget? trailing]) => Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.xxs),
      child: Row(
        children: [
          IconBubble(
            emoji: label.emoji,
            color: theme.colorScheme.primary,
            size: 40,
          ),
          const Gap(Space.md),
          Expanded(
            child: Text(
              labelName(l10n, label),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyLarge,
            ),
          ),
          ?trailing,
        ],
      ),
    );

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.lg),
          children: [
            Text(
              l10n.manageLabels,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            SectionHeader(l10n.yourLabels),
            if (custom.isEmpty && _deleted == null)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.sm),
                child: Text(
                  l10n.noCustomLabels,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            for (final label in custom)
              row(
                label,
                IconButton(
                  tooltip: CoreLocalizations.of(context).commonDelete,
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () => _delete(label),
                ),
              ),
            if (_deleted case final deleted?)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: Space.xs),
                child: UndoRow(
                  key: ValueKey(deleted.label.id),
                  message: l10n.labelDeleted,
                  onUndo: _undo,
                ),
              ),
            if (!premium)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.xs),
                child: Text(
                  l10n.freeLabelsLeft((free - custom.length).clamp(0, free)),
                  style: theme.textTheme.bodySmall,
                ),
              ),
            OutlinedButton.icon(
              onPressed: () => createCustomLabel(context, ref),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.newLabelTitle),
            ),
            SectionHeader(l10n.builtInLabels),
            for (final label in kBuiltInLabels) row(label),
          ],
        ),
      ),
    );
  }
}
