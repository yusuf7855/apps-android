import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/dhikr.dart';
import '../data/profile.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'format.dart';
import 'widgets.dart';

/// Title and a line of explanation at the top of a sheet.
class SheetHeader extends StatelessWidget {
  const SheetHeader({super.key, required this.title, this.body});

  final String title;
  final String? body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        if (body != null) ...[
          const Gap(Space.xxs),
          Text(
            body!,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

/// Chips for a number with a few usual values and "custom" (a field).
/// [onChanged] gets null while the custom field holds no valid number.
class NumberChoice extends StatefulWidget {
  const NumberChoice({
    super.key,
    required this.initial,
    required this.choices,
    required this.onChanged,
    required this.max,
    this.endlessLabel,
    this.endlessBody,
  });

  final int initial;

  /// Usual values; 0 is "endless" (shown with [endlessLabel]).
  final List<int> choices;
  final ValueChanged<int?> onChanged;
  final int max;
  final String? endlessLabel;
  final String? endlessBody;

  @override
  State<NumberChoice> createState() => _NumberChoiceState();
}

class _NumberChoiceState extends State<NumberChoice> {
  late bool _custom = !widget.choices.contains(widget.initial);
  late int? _value = widget.initial;
  late final _field = TextEditingController(
    text: _custom ? '${widget.initial}' : '',
  )..addListener(_cursorAtEnd);
  late final _focus = FocusNode()..addListener(_selectAllOnFocus);

  @override
  void dispose() {
    _field.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Focusing the field selects the number, so typing replaces it.
  void _selectAllOnFocus() {
    if (!_focus.hasFocus) return;
    _field.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _field.text.length,
    );
  }

  /// A tap never leaves the cursor before or inside the number (centred,
  /// a tap left of it put the cursor first: typing then went in front and
  /// backspace did nothing): it goes to the end.
  void _cursorAtEnd() {
    final selection = _field.selection;
    final end = _field.text.length;
    if (selection.isValid &&
        selection.isCollapsed &&
        selection.baseOffset != end) {
      _field.selection = TextSelection.collapsed(offset: end);
    }
  }

  /// Why the typed number can't be used (null while empty or fine).
  String? _error(AppLocalizations l10n) {
    final n = int.tryParse(_field.text);
    if (n == null) return null;
    if (n < 1) return l10n.numberTooLow;
    if (n > widget.max) {
      return l10n.numberTooHigh(formatCount(context, widget.max));
    }
    return null;
  }

  void _pick(int v) {
    setState(() {
      _custom = false;
      _value = v;
    });
    widget.onChanged(v);
  }

  void _typed(String text) {
    final n = int.tryParse(text);
    final valid = n != null && n >= 1 && n <= widget.max;
    setState(() => _value = valid ? n : null);
    widget.onChanged(valid ? n : null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: Space.xs,
          runSpacing: Space.xs,
          children: [
            for (final v in widget.choices)
              ChoiceChip(
                label: Text(
                  v == kEndless
                      ? '∞  ${widget.endlessLabel ?? ''}'.trim()
                      : formatCount(context, v),
                ),
                selected: !_custom && _value == v,
                onSelected: (_) => _pick(v),
              ),
            ChoiceChip(
              label: Text(l10n.customTarget),
              selected: _custom,
              onSelected: (_) {
                setState(() => _custom = true);
                _typed(_field.text);
              },
            ),
          ],
        ),
        if (_custom) ...[
          const Gap(Space.md),
          TextField(
            controller: _field,
            focusNode: _focus,
            autofocus: true,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter('${widget.max}'.length),
            ],
            style: theme.textTheme.headlineSmall,
            decoration: InputDecoration(
              hintText: l10n.customTargetHint,
              // Says why Save is off ("0" is no target).
              errorText: _error(l10n),
              errorMaxLines: 2,
            ),
            onChanged: _typed,
          ),
        ],
        if (!_custom && _value == kEndless && widget.endlessBody != null) ...[
          const Gap(Space.sm),
          Text(
            widget.endlessBody!,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}

/// Picks a target: 33, 99, 100, none or any number up to 9999.
class TargetSheet extends StatefulWidget {
  const TargetSheet({super.key, required this.initial});

  final int initial;

  @override
  State<TargetSheet> createState() => _TargetSheetState();
}

class _TargetSheetState extends State<TargetSheet> {
  late int? _value = widget.initial;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final core = CoreLocalizations.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetHeader(title: l10n.targetTitle, body: l10n.targetBody),
            const Gap(Space.lg),
            NumberChoice(
              initial: widget.initial,
              choices: kTargetChoices,
              max: kMaxTarget,
              endlessLabel: l10n.endless,
              endlessBody: l10n.endlessBody,
              onChanged: (v) => setState(() => _value = v),
            ),
            const Gap(Space.lg),
            GradientButton(
              label: core.commonSave,
              icon: Icons.check_rounded,
              onPressed: _value == null
                  ? null
                  : () => Navigator.of(context).pop(_value),
            ),
          ],
        ),
      ),
    );
  }
}

/// Changes the target of [dhikr] (a preset's is kept in the profile).
Future<void> editTarget(
  BuildContext context,
  WidgetRef ref,
  Dhikr dhikr,
) async {
  final current = ref.read(targetProvider(dhikr.id));
  final target = await showAppSheet<int>(
    context,
    builder: (_) => TargetSheet(initial: current),
  );
  if (target == null || target == current) return;
  final repo = ref.read(tesbihRepositoryProvider);
  if (dhikr.isCustom) {
    await repo.saveCustom(dhikr.copyWith(target: target));
  } else {
    await repo.saveProfile(
      ref.read(profileProvider).withTarget(dhikr.id, target),
    );
  }
  ref.track('target_set', {'target': target, 'custom': dhikr.isCustom});
}

/// The daily goal: a few usual values or any number.
Future<void> editDailyGoal(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final core = CoreLocalizations.of(context);
  final initial = ref.read(profileProvider).dailyGoal;
  final goal = await showAppSheet<int>(
    context,
    builder: (c) {
      int? value = initial;
      return StatefulBuilder(
        builder: (c, setState) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SheetHeader(title: l10n.dailyGoal, body: l10n.goalBody),
                const Gap(Space.lg),
                NumberChoice(
                  initial: initial,
                  choices: kGoalChoices,
                  max: kMaxDailyGoal,
                  onChanged: (v) => setState(() => value = v),
                ),
                const Gap(Space.lg),
                GradientButton(
                  label: core.commonSave,
                  icon: Icons.check_rounded,
                  onPressed: value == null
                      ? null
                      : () => Navigator.of(c).pop(value),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
  if (goal == null || goal == initial) return;
  await ref
      .read(tesbihRepositoryProvider)
      .saveProfile(ref.read(profileProvider).copyWith(dailyGoal: goal));
  ref.track('daily_goal_set', {'goal': goal});
}

/// Picks the dhikr to count (all presets and the user's own).
class DhikrPicker extends ConsumerWidget {
  const DhikrPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final all = ref.watch(allDhikrProvider);
    final active = ref.watch(counterProvider.select((s) => s.activeId));
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.xl,
                0,
                Space.xl,
                Space.sm,
              ),
              child: SheetHeader(title: l10n.chooseDhikr),
            ),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(
                  Space.md,
                  0,
                  Space.md,
                  Space.md,
                ),
                itemCount: all.length,
                separatorBuilder: (_, _) => const Gap(Space.xs),
                itemBuilder: (context, i) {
                  final d = all[i];
                  final on = d.id == active;
                  return Material(
                    color: on
                        ? theme.colorScheme.primary.withValues(alpha: 0.1)
                        : theme.colorScheme.surfaceContainer,
                    borderRadius: Radii.mdAll,
                    child: InkWell(
                      borderRadius: Radii.mdAll,
                      onTap: () {
                        Haptics.selection();
                        ref.read(counterProvider.notifier).select(d.id);
                        Navigator.of(context).pop();
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Space.md,
                          vertical: Space.sm,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                dhikrName(l10n, d),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall,
                              ),
                            ),
                            if (d.hasArabic) ...[
                              const Gap(Space.sm),
                              Flexible(
                                child: ArabicText(
                                  d.arabic!,
                                  size: 20,
                                  maxLines: 1,
                                  align: TextAlign.right,
                                ),
                              ),
                            ],
                            if (on) ...[
                              const Gap(Space.xs),
                              Icon(
                                Icons.check_circle_rounded,
                                color: theme.colorScheme.primary,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Adds a custom dhikr (the free ones, then the paywall) or edits one.
Future<void> openDhikrEditor(
  BuildContext context,
  WidgetRef ref, {
  Dhikr? dhikr,
}) async {
  if (dhikr == null && !ref.read(canAddCustomDhikrProvider)) {
    ref.track('custom_dhikr_limit');
    unawaited(context.push('/paywall?source=custom_dhikr'));
    return;
  }
  await showAppSheet<void>(context, builder: (_) => DhikrEditor(dhikr: dhikr));
}

class DhikrEditor extends ConsumerStatefulWidget {
  const DhikrEditor({super.key, this.dhikr});

  /// Null for a new one.
  final Dhikr? dhikr;

  @override
  ConsumerState<DhikrEditor> createState() => _DhikrEditorState();
}

class _DhikrEditorState extends ConsumerState<DhikrEditor> {
  late final _name = TextEditingController(text: widget.dhikr?.name ?? '');
  late final _arabic = TextEditingController(text: widget.dhikr?.arabic ?? '');
  late int? _target = widget.dhikr?.target ?? 33;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _arabic.dispose();
    super.dispose();
  }

  bool get _valid => _name.text.trim().isNotEmpty && _target != null;

  Future<void> _save() async {
    if (!_valid || _saving) return;
    setState(() => _saving = true);
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final repo = ref.read(tesbihRepositoryProvider);
    final arabic = _arabic.text.trim();
    final existing = widget.dhikr;
    if (existing == null) {
      final added = await repo.addCustom(
        name: _name.text,
        arabic: arabic,
        target: _target!,
      );
      ref.read(counterProvider.notifier).select(added.id);
      ref.track('custom_dhikr_created', {
        'has_arabic': added.hasArabic,
        'target': added.target,
      });
      messenger?.showSnackBar(
        SnackBar(content: Text(l10n.dhikrAdded(dhikrName(l10n, added)))),
      );
    } else {
      await repo.saveCustom(
        existing.copyWith(
          name: clip(_name.text.trim(), kMaxDhikrNameLength),
          arabic: () => arabic.isEmpty ? null : clip(arabic, kMaxArabicLength),
          target: _target,
        ),
      );
      ref.track('custom_dhikr_edited');
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final d = widget.dhikr!;
    final l10n = AppLocalizations.of(context);
    final core = CoreLocalizations.of(context);
    final ok = await showConfirmDialog(
      context,
      title: l10n.deleteDhikrTitle(dhikrName(l10n, d)),
      message: l10n.deleteDhikrBody,
      confirmLabel: core.commonDelete,
      destructive: true,
    );
    if (!ok || !mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final repo = ref.read(tesbihRepositoryProvider);
    final counter = ref.read(counterProvider.notifier);
    // What undo puts back: the dhikr, its count, and it being counted.
    final state = ref.read(counterProvider);
    final count = state.countOf(d.id);
    final active = state.activeId == d.id;
    await repo.removeCustom(d.id);
    counter.forget(d.id);
    ref.track('custom_dhikr_deleted');
    final analytics = ref.read(analyticsProvider);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.dhikrDeleted),
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () async {
              await repo.saveCustom(d);
              counter.bringBack(d.id, count: count, active: active);
              unawaited(analytics.log('custom_dhikr_restored'));
            },
          ),
        ),
      );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final core = CoreLocalizations.of(context);
    final theme = Theme.of(context);
    final editing = widget.dhikr != null;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetHeader(title: editing ? l10n.editDhikr : l10n.newDhikr),
            const Gap(Space.lg),
            TextField(
              controller: _name,
              autofocus: !editing,
              maxLength: kMaxDhikrNameLength,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.dhikrName,
                hintText: l10n.dhikrNameHint,
                counterText: '',
              ),
              onChanged: (_) => setState(() {}),
            ),
            const Gap(Space.sm),
            TextField(
              controller: _arabic,
              maxLength: kMaxArabicLength,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: theme.textTheme.titleLarge?.copyWith(
                letterSpacing: 0,
                height: 1.6,
              ),
              decoration: InputDecoration(
                labelText: l10n.dhikrArabic,
                hintText: l10n.dhikrArabicHint,
                hintTextDirection: Directionality.of(context),
                counterText: '',
              ),
            ),
            const Gap(Space.md),
            Text(
              l10n.targetTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall,
            ),
            const Gap(Space.xs),
            NumberChoice(
              initial: widget.dhikr?.target ?? 33,
              choices: kTargetChoices,
              max: kMaxTarget,
              endlessLabel: l10n.endless,
              onChanged: (v) => setState(() => _target = v),
            ),
            const Gap(Space.lg),
            GradientButton(
              label: core.commonSave,
              icon: Icons.check_rounded,
              loading: _saving,
              onPressed: _valid ? _save : null,
            ),
            if (editing) ...[
              const Gap(Space.xs),
              TextButton.icon(
                onPressed: _delete,
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
                icon: const Icon(Icons.delete_outline_rounded),
                label: Text(l10n.deleteDhikr),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
