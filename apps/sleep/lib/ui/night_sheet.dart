import 'package:app_core/app_core.dart';
import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'format.dart';
import 'moon.dart';
import 'widgets.dart';

/// Result of [NightSheet] and [BedtimeSheet].
sealed class NightEdit {
  const NightEdit();
}

final class NightSaved extends NightEdit {
  const NightSaved(this.night);
  final Night night;
}

final class NightDeleted extends NightEdit {
  const NightDeleted();
}

/// Analytics props: never the times, the tags or the note themselves.
Map<String, Object?> nightProps(Night n) => {
  'has_note': n.hasNote,
  'tag_count': n.tags.length,
};

/// Edits a finished night (times, quality, tags, note) or deletes it with
/// undo.
Future<void> editNight(BuildContext context, WidgetRef ref, Night night) async {
  final result = await showEditorSheet<NightEdit>(
    context,
    builder: (_) => NightSheet(night: night),
  );
  if (result == null || !context.mounted) return;
  switch (result) {
    case NightSaved(night: final edited):
      if (edited == night) return;
      ref.track('night_edited', nightProps(edited));
      await ref.read(sleepRepositoryProvider).save(edited);
      if (context.mounted) {
        showConfirmation(context, AppLocalizations.of(context).nightUpdated);
      }
    case NightDeleted():
      await deleteNightWithUndo(context, ref, night);
  }
}

/// Logs a night that ended on [wakeDay] (catching up on a missed one).
/// Returns the saved night.
Future<Night?> logNight(
  BuildContext context,
  WidgetRef ref, {
  required DateTime wakeDay,
}) async {
  final result = await showEditorSheet<NightEdit>(
    context,
    builder: (_) => NightSheet(wakeDay: wakeDay),
  );
  if (result is! NightSaved || !context.mounted) return null;
  final night = result.night;
  await ref.read(sleepRepositoryProvider).save(night);
  ref.track('night_logged', {...nightProps(night), 'manual': true});
  Haptics.success();
  if (context.mounted) {
    showConfirmation(context, AppLocalizations.of(context).nightSaved);
  }
  return night;
}

Future<void> deleteNightWithUndo(
  BuildContext context,
  WidgetRef ref,
  Night night,
) async {
  final l10n = AppLocalizations.of(context);
  final repo = ref.read(sleepRepositoryProvider);
  ref.track('night_deleted', {'open': night.isOpen});
  await repo.remove(night.id);
  Haptics.light();
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(night.isOpen ? l10n.nightDiscarded : l10n.nightDeleted),
        action: SnackBarAction(
          label: l10n.undo,
          onPressed: () => repo.save(night),
        ),
      ),
    );
}

String problemText(AppLocalizations l10n, NightProblem p) => switch (p) {
  NightProblem.future => l10n.errorFuture,
  NightProblem.tooShort => l10n.errorTooShort(kMinNightMinutes),
  NightProblem.tooLong => l10n.errorTooLong(kMaxNightHours),
  NightProblem.overlap => l10n.errorOverlap,
};

enum _Field { bed, wake }

/// Logs a new night ending on [wakeDay] (wheels start at the usual times)
/// or edits [night].
class NightSheet extends ConsumerStatefulWidget {
  const NightSheet({super.key, this.night, this.wakeDay, this.title})
    : assert(night != null || wakeDay != null);

  final Night? night;
  final DateTime? wakeDay;

  /// Overrides the title (e.g. a forgotten "Woke up").
  final String? title;

  @override
  ConsumerState<NightSheet> createState() => _NightSheetState();
}

class _NightSheetState extends ConsumerState<NightSheet> {
  late final String _id = widget.night?.id ?? const Uuid().v4();
  late DateTime _wakeDay;
  late int _bed;
  late int _wake;
  late int? _quality = widget.night?.quality;
  late List<String> _tags = [...?widget.night?.tags];
  late final _note = TextEditingController(text: widget.night?.note ?? '');
  _Field _field = _Field.bed;
  int _pulse = 0;

  /// The night's real bedtime when the wheels haven't moved it (keeps
  /// seconds and odd DST minutes intact on save).
  DateTime? _keptBed;
  DateTime? _keptWake;

  @override
  void initState() {
    super.initState();
    final night = widget.night;
    if (night != null) {
      final wake = night.wake ?? DateTime.now();
      _wakeDay = Dates.dateOnly(wake);
      _bed = minutesOfDay(night.bedtime);
      _wake = minutesOfDay(wake);
      _keptBed = night.bedtime;
      _keptWake = night.wake;
    } else {
      final usual = ref.read(usualTimesProvider);
      _wakeDay = Dates.dateOnly(widget.wakeDay!);
      _bed = usual.bed;
      _wake = usual.wake;
      _field = _Field.bed;
    }
    _initial = _candidate;
    // Typing can make the sheet dirty: rebuild so back asks first.
    _note.addListener(_noteChanged);
  }

  /// The night as the sheet opened: anything different is unsaved.
  late final Night _initial;
  bool _wasDirty = false;

  bool get _dirty => _candidate != _initial;

  void _noteChanged() {
    if (_dirty != _wasDirty) setState(() {});
  }

  /// Back or a tap outside with something unsaved: asks first.
  Future<void> _confirmLeave() async {
    final isNew = widget.night == null;
    final discard = await confirmDiscard(context, isNew: isNew);
    if (discard && mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Night get _candidate {
    final t = nightTimes(
      wakeDay: _wakeDay,
      bedMinutes: _bed,
      wakeMinutes: _wake,
    );
    final kept = _keptBed;
    final keptWake = _keptWake;
    final keep =
        kept != null &&
        keptWake != null &&
        minutesOfDay(kept) == _bed &&
        minutesOfDay(keptWake) == _wake &&
        Dates.isSameDay(keptWake, _wakeDay) &&
        Dates.daysBetween(kept, keptWake) ==
            Dates.daysBetween(t.bedtime, t.wake);
    return Night(
      id: _id,
      bedtime: keep ? kept : t.bedtime,
      wake: keep ? keptWake : t.wake,
      quality: _quality,
      tags: _tags,
      note: _note.text.trim(),
    );
  }

  NightProblem? get _problem =>
      validateNight(_candidate, ref.read(allNightsProvider), DateTime.now());

  void _moveDay(int delta) {
    Haptics.selection();
    setState(() => _wakeDay = Dates.addDays(_wakeDay, delta));
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final ok = await showConfirmDialog(
      context,
      title: l10n.deleteNightTitle,
      message: l10n.deleteNightBody,
      confirmLabel: CoreLocalizations.of(context).commonDelete,
      destructive: true,
    );
    if (ok && mounted) Navigator.of(context).pop(const NightDeleted());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final core = CoreLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = localeTag(context);
    final today = ref.watch(todayProvider);
    final goal = ref.watch(profileProvider).goal;
    final candidate = _candidate;
    final problem = _problem;
    final editing = widget.night != null && !widget.night!.isOpen;
    final picked = _field == _Field.bed ? _bed : _wake;
    final canGoForward = _wakeDay.isBefore(today);
    final dirty = _wasDirty = _dirty;

    return PopScope<NightEdit>(
      canPop: !dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.title ??
                    (editing ? l10n.editNightTitle : l10n.newNightTitle),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              const Gap(Space.xs),
              Row(
                children: [
                  IconButton(
                    tooltip: l10n.previousDay,
                    onPressed: () => _moveDay(-1),
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          l10n.wokeUpOn,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          DateFormat.MMMMEEEEd(locale).format(_wakeDay),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleSmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.nextDay,
                    onPressed: canGoForward ? () => _moveDay(1) : null,
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
              const Gap(Space.xs),
              SegmentedButton<_Field>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: _Field.bed,
                    icon: const Icon(Icons.bedtime_rounded, size: 18),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '${l10n.bedtime} ${formatClock(context, _bed)}',
                      ),
                    ),
                  ),
                  ButtonSegment(
                    value: _Field.wake,
                    icon: const Icon(Icons.wb_sunny_rounded, size: 18),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '${l10n.wakeUp} ${formatClock(context, _wake)}',
                      ),
                    ),
                  ),
                ],
                selected: {_field},
                onSelectionChanged: (v) => setState(() => _field = v.first),
              ),
              SizedBox(
                height: 150,
                child: cupertino.CupertinoTheme(
                  data: cupertino.CupertinoThemeData(
                    brightness: theme.brightness,
                    textTheme: cupertino.CupertinoTextThemeData(
                      dateTimePickerTextStyle: theme.textTheme.titleLarge,
                    ),
                  ),
                  child: cupertino.CupertinoDatePicker(
                    key: ValueKey(_field),
                    mode: cupertino.CupertinoDatePickerMode.time,
                    initialDateTime: DateTime(
                      2000,
                      1,
                      1,
                      picked ~/ 60,
                      picked % 60,
                    ),
                    use24hFormat: use24h(context),
                    onDateTimeChanged: (v) {
                      Haptics.selection();
                      setState(() {
                        if (_field == _Field.bed) {
                          _bed = minutesOfDay(v);
                        } else {
                          _wake = minutesOfDay(v);
                        }
                      });
                    },
                  ),
                ),
              ),
              const Gap(Space.xs),
              AnimatedSwitcher(
                duration: Motion.fast,
                child: problem != null
                    ? Text(
                        problemText(l10n, problem),
                        key: ValueKey(problem),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      )
                    : Wrap(
                        key: const ValueKey('summary'),
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: Space.xs,
                        runSpacing: Space.xxs,
                        children: [
                          Text(
                            formatDuration(l10n, candidate.duration()),
                            style: theme.textTheme.titleMedium,
                          ),
                          GoalPill(slept: candidate.duration(), goal: goal),
                        ],
                      ),
              ),
              SectionHeader(l10n.howDidYouSleep),
              QualityPicker(
                selected: _quality,
                moonSize: 38,
                pulseKey: _pulse,
                onSelected: (q) {
                  Haptics.medium();
                  setState(() {
                    _quality = q.value;
                    _pulse++;
                  });
                },
              ),
              SectionHeader(l10n.tagsTitle),
              TagWrap(
                selected: _tags,
                onToggle: (id) => setState(() => _tags = toggleTag(_tags, id)),
              ),
              const Gap(Space.md),
              TextField(
                controller: _note,
                minLines: 1,
                maxLines: 4,
                maxLength: kMaxNoteLength,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: l10n.noteHint,
                  counterText: '',
                  prefixIcon: const Icon(Icons.edit_note_rounded),
                ),
              ),
              const Gap(Space.md),
              GradientButton(
                label: core.commonSave,
                icon: Icons.check_rounded,
                onPressed: problem != null
                    ? null
                    : () => Navigator.of(context).pop(NightSaved(_candidate)),
              ),
              if (editing) ...[
                const Gap(Space.xs),
                TextButton.icon(
                  onPressed: _delete,
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                  ),
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: Text(l10n.deleteNight),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Moves the bedtime of the night in progress (forgot to tap "Going to
/// bed") or discards it.
class BedtimeSheet extends ConsumerStatefulWidget {
  const BedtimeSheet({super.key, required this.night});

  final Night night;

  @override
  ConsumerState<BedtimeSheet> createState() => _BedtimeSheetState();
}

class _BedtimeSheetState extends ConsumerState<BedtimeSheet> {
  late DateTime _bed = widget.night.bedtime;
  final DateTime _openedAt = DateTime.now();

  NightProblem? get _problem => validateNight(
    widget.night.copyWith(bedtime: _bed),
    ref.read(allNightsProvider),
    DateTime.now(),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final core = CoreLocalizations.of(context);
    final theme = Theme.of(context);
    final problem = _problem;
    final earliest = _openedAt.subtract(const Duration(hours: 24));
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.editBedtimeTitle, style: theme.textTheme.titleLarge),
            const Gap(Space.md),
            SizedBox(
              height: 180,
              child: cupertino.CupertinoTheme(
                data: cupertino.CupertinoThemeData(
                  brightness: theme.brightness,
                  textTheme: cupertino.CupertinoTextThemeData(
                    dateTimePickerTextStyle: theme.textTheme.titleMedium,
                  ),
                ),
                child: cupertino.CupertinoDatePicker(
                  initialDateTime: _bed,
                  minimumDate: _bed.isBefore(earliest) ? _bed : earliest,
                  maximumDate: _openedAt,
                  use24hFormat: use24h(context),
                  onDateTimeChanged: (v) {
                    Haptics.selection();
                    setState(() => _bed = v);
                  },
                ),
              ),
            ),
            const Gap(Space.sm),
            if (problem != null)
              Text(
                problemText(l10n, problem),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              )
            else
              Text(
                l10n.asleepFor(
                  formatDuration(
                    l10n,
                    widget.night.copyWith(bedtime: _bed).duration(),
                  ),
                ),
                style: theme.textTheme.titleSmall,
              ),
            const Gap(Space.md),
            GradientButton(
              label: core.commonSave,
              icon: Icons.check_rounded,
              onPressed: problem != null
                  ? null
                  : () => Navigator.of(context)
                        .pop(NightSaved(widget.night.copyWith(bedtime: _bed))),
            ),
            const Gap(Space.xs),
            TextButton.icon(
              onPressed: () => Navigator.of(context).pop(const NightDeleted()),
              style: TextButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
              ),
              icon: const Icon(Icons.close_rounded),
              label: Text(l10n.discardNight),
            ),
          ],
        ),
      ),
    );
  }
}
