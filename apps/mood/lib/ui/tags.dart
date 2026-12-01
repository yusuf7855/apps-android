import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'mood_style.dart';
import 'widgets.dart';

/// A pill with an activity's emoji and name.
class TagChip extends StatelessWidget {
  const TagChip({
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
                      for (final c in brand.gradient) c.withValues(alpha: 0.2),
                    ],
                  )
                : null,
            color: selected ? null : scheme.surfaceContainer,
            border: Border.all(
              color: selected
                  ? scheme.primary.withValues(alpha: 0.7)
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

/// All visible activities as toggleable chips, plus "New" when [onAdd] is
/// set. Tags already on the entry stay visible even if hidden since.
class TagWrap extends ConsumerWidget {
  const TagWrap({
    super.key,
    required this.selected,
    required this.onToggle,
    this.onAdd,
  });

  final List<String> selected;
  final ValueChanged<String> onToggle;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final visible = ref.watch(visibleTagsProvider);
    final byId = ref.watch(tagsByIdProvider);
    final shown = [
      ...visible,
      for (final id in selected)
        if (byId[id] != null && !visible.any((t) => t.id == id)) byId[id]!,
    ];
    return Wrap(
      spacing: Space.xs,
      runSpacing: Space.xs,
      children: [
        for (final (i, tag) in shown.indexed)
          TagChip(
            key: ValueKey(tag.id),
            emoji: tag.emoji,
            label: tagLabel(l10n, tag),
            selected: selected.contains(tag.id),
            onTap: () {
              Haptics.selection();
              onToggle(tag.id);
            },
          ).animate().fadeIn(delay: (12 * i.clamp(0, 20)).ms),
        if (onAdd != null)
          TagChip(
            key: const ValueKey('add'),
            emoji: '',
            icon: Icons.add_rounded,
            label: l10n.newTag,
            selected: false,
            onTap: onAdd!,
          ),
      ],
    );
  }
}

/// Opens the "new activity" sheet (or the paywall once the free custom
/// tags are used up). Returns the new tag's id.
Future<String?> createCustomTag(BuildContext context, WidgetRef ref) async {
  if (!ref.read(canAddCustomTagProvider)) {
    await context.push('/paywall?source=tags');
    return null;
  }
  final result = await showAppSheet<(String, String)>(
    context,
    builder: (_) => const NewTagSheet(),
  );
  if (result == null || !context.mounted) return null;
  final tag = await ref
      .read(moodRepositoryProvider)
      .addTag(result.$1, result.$2);
  // Only that a tag was made: never its name (it is diary content).
  ref.track('tag_created');
  Haptics.success();
  if (context.mounted) {
    showConfirmation(context, AppLocalizations.of(context).tagCreated(tag.name!));
  }
  return tag.id;
}

class NewTagSheet extends StatefulWidget {
  const NewTagSheet({super.key});

  @override
  State<NewTagSheet> createState() => _NewTagSheetState();
}

class _NewTagSheetState extends State<NewTagSheet> {
  final _name = TextEditingController();
  String _emoji = kTagEmojis.first;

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
              l10n.newTagTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const Gap(Space.md),
            TextField(
              controller: _name,
              autofocus: true,
              maxLength: kMaxTagNameLength,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: l10n.tagNameHint,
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
                for (final e in kTagEmojis)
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
              label: l10n.createTag,
              icon: Icons.check_rounded,
              onPressed: _name.text.trim().isEmpty ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}

/// Settings → activities: hide built-in tags, delete own ones (with undo
/// right in the sheet), add new.
class ManageTagsSheet extends ConsumerStatefulWidget {
  const ManageTagsSheet({super.key});

  @override
  ConsumerState<ManageTagsSheet> createState() => _ManageTagsSheetState();
}

class _ManageTagsSheetState extends ConsumerState<ManageTagsSheet> {
  /// The activity just deleted, until undone or the sheet closes.
  MoodTag? _deleted;

  Future<void> _delete(MoodTag tag) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showConfirmDialog(
      context,
      title: l10n.deleteTagTitle(tag.name ?? ''),
      message: l10n.deleteTagBody,
      confirmLabel: CoreLocalizations.of(context).commonDelete,
      destructive: true,
    );
    if (!ok || !mounted) return;
    await ref.read(moodRepositoryProvider).removeTag(tag.id);
    ref.track('tag_deleted');
    if (mounted) setState(() => _deleted = tag);
  }

  Future<void> _undo() async {
    final tag = _deleted;
    if (tag == null) return;
    setState(() => _deleted = null);
    await ref.read(moodRepositoryProvider).saveTag(tag);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final profile = ref.watch(currentProfileProvider);
    final custom = ref.watch(customTagsProvider).value ?? const <MoodTag>[];
    final premium = ref.watch(premiumUnlockedProvider);
    final freeTags = ref.watch(freeTagsProvider);
    final hidden = profile.hiddenTags.toSet();
    final repo = ref.read(moodRepositoryProvider);

    Widget row(MoodTag tag, Widget trailing) => Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.xxs),
      child: Row(
        children: [
          IconBubble(
            emoji: tag.emoji,
            color: theme.colorScheme.primary,
            size: 40,
          ),
          const Gap(Space.md),
          Expanded(
            child: Text(
              tagLabel(l10n, tag),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyLarge,
            ),
          ),
          trailing,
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
              l10n.manageTags,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            SectionHeader(l10n.yourTags),
            if (custom.isEmpty && _deleted == null)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.sm),
                child: Text(
                  l10n.noCustomTags,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            for (final tag in custom)
              row(
                tag,
                IconButton(
                  tooltip: CoreLocalizations.of(context).commonDelete,
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () => _delete(tag),
                ),
              ),
            if (_deleted case final deleted?)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: Space.xs),
                child: UndoRow(
                  key: ValueKey(deleted.id),
                  message: l10n.tagDeleted,
                  onUndo: _undo,
                ),
              ),
            if (!premium)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.xs),
                child: Text(
                  l10n.freeTagsLeft(
                    (freeTags - custom.length).clamp(0, freeTags),
                  ),
                  style: theme.textTheme.bodySmall,
                ),
              ),
            OutlinedButton.icon(
              onPressed: () => createCustomTag(context, ref),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.newTagTitle),
            ),
            SectionHeader(l10n.builtInTags),
            for (final tag in kBuiltInTags)
              row(
                tag,
                Switch(
                  value: !hidden.contains(tag.id),
                  onChanged: (on) => repo.saveProfile(
                    profile.copyWith(
                      hiddenTags: on
                          ? [
                              for (final id in profile.hiddenTags)
                                if (id != tag.id) id,
                            ]
                          : [...profile.hiddenTags, tag.id],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
