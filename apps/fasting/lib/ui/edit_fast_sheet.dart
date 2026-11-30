import 'package:app_core/app_core.dart';
import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'format.dart';

/// Result of [EditFastSheet].
sealed class FastEdit {
  const FastEdit();
}

final class FastEditSaved extends FastEdit {
  const FastEditSaved(this.fast);
  final Fast fast;
}

final class FastEditDeleted extends FastEdit {
  const FastEditDeleted();
}

/// Edits a fast (start time of a running fast; start and end of a past
/// one) or deletes it, with undo.
Future<void> editFast(BuildContext context, WidgetRef ref, Fast fast) async {
  final result = await showAppSheet<FastEdit>(
    context,
    builder: (_) => EditFastSheet(fast: fast),
  );
  if (result == null || !context.mounted) return;
  final l10n = AppLocalizations.of(context);
  final repo = ref.read(fastingRepositoryProvider);
  switch (result) {
    case FastEditSaved(fast: final edited):
      ref.track('fast_edited', {
        'running': edited.isRunning,
        'completed': edited.completed,
      });
      await repo.save(edited);
      // Moving a running fast's start past its goal: the timer screen
      // celebrates instead of a plain confirmation.
      final crossedGoal =
          edited.isRunning && edited.reachedGoal() && !fast.reachedGoal();
      if (context.mounted && !crossedGoal) {
        showToast(context, l10n.fastUpdated);
      }
    case FastEditDeleted():
      ref.track('fast_deleted', {'running': fast.isRunning});
      await repo.remove(fast.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.fastDeleted),
            action: SnackBarAction(
              label: l10n.undo,
              onPressed: () => repo.save(fast),
            ),
          ),
        );
  }
}

enum _Field { start, end }

class EditFastSheet extends ConsumerStatefulWidget {
  const EditFastSheet({super.key, required this.fast});

  final Fast fast;

  @override
  ConsumerState<EditFastSheet> createState() => _EditFastSheetState();
}

class _EditFastSheetState extends ConsumerState<EditFastSheet> {
  late DateTime _start = widget.fast.start;
  late DateTime? _end = widget.fast.end;
  _Field _field = _Field.start;

  /// Upper bound for the pickers, fixed while the sheet is open.
  final DateTime _openedAt = DateTime.now();

  bool get _running => widget.fast.isRunning;

  Fast get _edited => Fast(
    id: widget.fast.id,
    start: _start,
    end: _end,
    targetMinutes: widget.fast.targetMinutes,
    plan: widget.fast.plan,
  );

  String? _error(AppLocalizations l10n) {
    final now = DateTime.now();
    if (_start.isAfter(now) || (_end?.isAfter(now) ?? false)) {
      return l10n.errorFuture;
    }
    if (_end != null && !_end!.isAfter(_start)) return l10n.errorEndBeforeStart;
    final all = ref.read(fastsProvider).value ?? const <Fast>[];
    if (overlapsOther(_edited, all, now)) return l10n.errorOverlap;
    return null;
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final ok = await showConfirmDialog(
      context,
      title: _running ? l10n.discardFast : l10n.deleteFastTitle,
      message: _running ? l10n.discardFastBody : l10n.deleteFastBody,
      confirmLabel: CoreLocalizations.of(context).commonDelete,
      destructive: true,
    );
    if (ok && mounted) Navigator.of(context).pop(const FastEditDeleted());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final core = CoreLocalizations.of(context);
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    final error = _error(l10n);
    final edited = _edited;
    final elapsed = edited.elapsed(DateTime.now());
    final reached = edited.reachedGoal(DateTime.now());
    final editingEnd = _field == _Field.end && _end != null;
    final value = editingEnd ? _end! : _start;
    // A running fast can be moved back up to a week; history is open.
    final minDate = _running
        ? [
            _openedAt.subtract(const Duration(days: 7)),
            widget.fast.start,
          ].reduce((a, b) => a.isBefore(b) ? a : b)
        : DateTime(2020);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _running ? l10n.editStartTitle : l10n.editFastTitle,
              style: theme.textTheme.titleLarge,
            ),
            const Gap(Space.md),
            if (!_running) ...[
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<_Field>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: _Field.start,
                      label: Text(
                        '${l10n.start} · ${formatWhen(context, _start, _end!)}',
                      ),
                    ),
                    ButtonSegment(
                      value: _Field.end,
                      label: Text(
                        '${l10n.end} · ${formatTime(context, _end!)}',
                      ),
                    ),
                  ],
                  selected: {_field},
                  onSelectionChanged: (v) => setState(() => _field = v.first),
                ),
              ),
              const Gap(Space.sm),
            ],
            SizedBox(
              height: 190,
              child: cupertino.CupertinoTheme(
                data: cupertino.CupertinoThemeData(
                  brightness: theme.brightness,
                  textTheme: cupertino.CupertinoTextThemeData(
                    dateTimePickerTextStyle: theme.textTheme.titleMedium,
                  ),
                ),
                child: cupertino.CupertinoDatePicker(
                  key: ValueKey(_field),
                  initialDateTime: value,
                  minimumDate: minDate,
                  maximumDate: _openedAt,
                  use24hFormat: use24h(context),
                  onDateTimeChanged: (v) {
                    Haptics.selection();
                    setState(() {
                      if (editingEnd) {
                        _end = v;
                      } else {
                        _start = v;
                      }
                    });
                  },
                ),
              ),
            ),
            const Gap(Space.sm),
            AnimatedSwitcher(
              duration: Motion.fast,
              child: error != null
                  ? Text(
                      error,
                      key: ValueKey(error),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    )
                  : Row(
                      key: const ValueKey('summary'),
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          reached
                              ? Icons.check_circle_rounded
                              : Icons.timelapse_rounded,
                          size: 18,
                          color: reached
                              ? brand.success
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                        const Gap(Space.xs),
                        Flexible(
                          child: Text(
                            l10n.durationOfGoal(
                              formatDuration(l10n, elapsed),
                              formatDuration(l10n, edited.target),
                            ),
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                      ],
                    ),
            ),
            const Gap(Space.md),
            GradientButton(
              label: core.commonSave,
              icon: Icons.check_rounded,
              onPressed: error != null
                  ? null
                  : () => Navigator.of(context).pop(FastEditSaved(edited)),
            ),
            const Gap(Space.xs),
            TextButton.icon(
              onPressed: _delete,
              style: TextButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
              ),
              icon: const Icon(Icons.delete_outline_rounded),
              label: Text(_running ? l10n.discardFast : l10n.deleteFast),
            ),
          ],
        ),
      ),
    );
  }
}
