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
import 'labels.dart';
import 'widgets.dart';

/// Result of [SessionSheet].
sealed class SessionEdit {
  const SessionEdit();
}

final class SessionSaved extends SessionEdit {
  const SessionSaved(this.session);
  final FocusSession session;
}

final class SessionDeleted extends SessionEdit {
  const SessionDeleted();
}

/// Analytics props: never the label or the times themselves.
Map<String, Object?> sessionProps(FocusSession s) => {
  'minutes': s.duration.inMinutes,
  'has_label': s.hasLabel,
};

/// Edits a logged session (label, start, length) or deletes it with undo.
Future<void> editSession(
  BuildContext context,
  WidgetRef ref,
  FocusSession session,
) async {
  final result = await showAppSheet<SessionEdit>(
    context,
    builder: (_) => SessionSheet(session: session),
  );
  if (result == null || !context.mounted) return;
  switch (result) {
    case SessionSaved(session: final edited):
      if (edited == session) return;
      ref.track('session_edited', sessionProps(edited));
      await ref.read(focusRepositoryProvider).save(edited);
      if (context.mounted) {
        showConfirmation(context, AppLocalizations.of(context).sessionUpdated);
      }
    case SessionDeleted():
      await deleteSessionWithUndo(context, ref, session);
  }
}

/// Adds a session by hand (focused away from the phone).
Future<FocusSession?> addSession(BuildContext context, WidgetRef ref) async {
  final result = await showAppSheet<SessionEdit>(
    context,
    builder: (_) => const SessionSheet(),
  );
  if (result is! SessionSaved || !context.mounted) return null;
  final session = result.session;
  await ref.read(focusRepositoryProvider).save(session);
  ref.track('session_logged', {...sessionProps(session), 'manual': true});
  Haptics.success();
  if (context.mounted) {
    showConfirmation(context, AppLocalizations.of(context).sessionAdded);
  }
  return session;
}

Future<void> deleteSessionWithUndo(
  BuildContext context,
  WidgetRef ref,
  FocusSession session,
) async {
  final l10n = AppLocalizations.of(context);
  final repo = ref.read(focusRepositoryProvider);
  ref.track('session_deleted');
  await repo.remove(session.id);
  Haptics.light();
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(l10n.sessionDeleted),
        action: SnackBarAction(
          label: l10n.undo,
          onPressed: () => repo.save(session),
        ),
      ),
    );
}

String problemText(AppLocalizations l10n, SessionProblem p) => switch (p) {
  SessionProblem.future => l10n.errorFuture,
  SessionProblem.tooShort => l10n.errorTooShort(kMinSessionMinutes),
  SessionProblem.tooLong => l10n.errorTooLong(kMaxSessionMinutes ~/ 60),
  SessionProblem.overlap => l10n.errorOverlap,
};

/// Lengths offered with one tap.
const _quickLengths = [15, 25, 50, 90];

/// Adds a session (starting an hour ago, the usual focus length) or edits
/// [session].
class SessionSheet extends ConsumerStatefulWidget {
  const SessionSheet({super.key, this.session});

  final FocusSession? session;

  @override
  ConsumerState<SessionSheet> createState() => _SessionSheetState();
}

class _SessionSheetState extends ConsumerState<SessionSheet> {
  late final String _id = widget.session?.id ?? const Uuid().v4();
  late DateTime _day;
  late int _startMinutes;
  late int _minutes;
  /// A new session starts with the timer's label; an edited one keeps its
  /// own (also "no label").
  late String? _labelId = widget.session == null
      ? ref.read(timerProvider).labelId
      : widget.session!.labelId;

  /// The times were changed (else the session keeps its exact times,
  /// pauses and seconds).
  bool _retimed = false;

  /// The start was picked by hand. Until then a new session keeps its end
  /// ("just finished") when its length changes.
  bool _startTouched = false;

  /// Rebuilds the time wheel when the start moves without it.
  int _wheel = 0;

  @override
  void initState() {
    super.initState();
    final s = widget.session;
    if (s != null) {
      _day = Dates.dateOnly(s.start);
      _startMinutes = s.start.hour * 60 + s.start.minute;
      _minutes = (s.seconds / 60).round().clamp(
        kMinSessionMinutes,
        kMaxSessionMinutes,
      );
    } else {
      final now = DateTime.now();
      _minutes = ref.read(timerSettingsProvider).focus.inMinutes;
      // Ends a few minutes ago, on a 5-minute mark.
      final start = now.subtract(Duration(minutes: _minutes + 5));
      _day = Dates.dateOnly(start);
      _startMinutes = (start.hour * 60 + start.minute) ~/ 5 * 5;
      _retimed = true;
    }
  }

  DateTime get _start => DateTime(
    _day.year,
    _day.month,
    _day.day,
    _startMinutes ~/ 60,
    _startMinutes % 60,
  );

  FocusSession get _candidate {
    final s = widget.session;
    if (s == null) {
      return FocusSession.manual(
        id: _id,
        start: _start,
        minutes: _minutes,
        labelId: _labelId,
      );
    }
    final timed = _retimed ? s.retimed(start: _start, minutes: _minutes) : s;
    return timed.copyWith(labelId: () => _labelId);
  }

  SessionProblem? get _problem {
    final timer = ref.read(timerProvider);
    return validateSession(
      _candidate,
      ref.read(allSessionsProvider),
      DateTime.now(),
      runningSince: timer.isFocusActive ? timer.startedAt : null,
    );
  }

  void _moveDay(int delta) {
    Haptics.selection();
    setState(() {
      _day = Dates.addDays(_day, delta);
      _retimed = true;
      _startTouched = true;
    });
  }

  void _setMinutes(int minutes) {
    final next = minutes.clamp(kMinSessionMinutes, kMaxSessionMinutes);
    if (next == _minutes) return;
    Haptics.selection();
    setState(() {
      if (widget.session == null && !_startTouched) {
        final start = _start
            .add(Duration(minutes: _minutes))
            .subtract(Duration(minutes: next));
        _day = Dates.dateOnly(start);
        _startMinutes = start.hour * 60 + start.minute;
        _wheel++;
      }
      _minutes = next;
      _retimed = true;
    });
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final ok = await showConfirmDialog(
      context,
      title: l10n.deleteSessionTitle,
      message: l10n.deleteSessionBody,
      confirmLabel: CoreLocalizations.of(context).commonDelete,
      destructive: true,
    );
    if (ok && mounted) Navigator.of(context).pop(const SessionDeleted());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final core = CoreLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = localeTag(context);
    final today = ref.watch(todayProvider);
    ref.watch(allSessionsProvider);
    final problem = _problem;
    final editing = widget.session != null;
    final end = _start.add(Duration(minutes: _minutes));

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              editing ? l10n.editSessionTitle : l10n.newSessionTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            if (!editing) ...[
              const Gap(Space.xxs),
              Text(
                l10n.newSessionHint,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const Gap(Space.xs),
            Row(
              children: [
                IconButton(
                  tooltip: l10n.previousDay,
                  onPressed: () => _moveDay(-1),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: Text(
                    DateFormat.MMMMEEEEd(locale).format(_day),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                IconButton(
                  tooltip: l10n.nextDay,
                  onPressed: _day.isBefore(today) ? () => _moveDay(1) : null,
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            Text(
              l10n.startedAt,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(
              height: 130,
              child: cupertino.CupertinoTheme(
                data: cupertino.CupertinoThemeData(
                  brightness: theme.brightness,
                  textTheme: cupertino.CupertinoTextThemeData(
                    dateTimePickerTextStyle: theme.textTheme.titleLarge,
                  ),
                ),
                child: cupertino.CupertinoDatePicker(
                  key: ValueKey(_wheel),
                  mode: cupertino.CupertinoDatePickerMode.time,
                  initialDateTime: DateTime(
                    2000,
                    1,
                    1,
                    _startMinutes ~/ 60,
                    _startMinutes % 60,
                  ),
                  use24hFormat: use24h(context),
                  onDateTimeChanged: (v) {
                    Haptics.selection();
                    setState(() {
                      _startMinutes = v.hour * 60 + v.minute;
                      _retimed = true;
                      _startTouched = true;
                    });
                  },
                ),
              ),
            ),
            const Gap(Space.sm),
            Text(
              l10n.lengthLabel,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Row(
              children: [
                CircleIconButton(
                  icon: Icons.remove_rounded,
                  tooltip: l10n.less,
                  onPressed: _minutes > kMinSessionMinutes
                      ? () => _setMinutes(_minutes - 5 < 1 ? 1 : _minutes - 5)
                      : null,
                ),
                Expanded(
                  child: Column(
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          formatDuration(l10n, Duration(minutes: _minutes)),
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        '${formatTime(context, _start)} – '
                        '${formatTime(context, end)}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                CircleIconButton(
                  icon: Icons.add_rounded,
                  tooltip: l10n.more,
                  onPressed: _minutes < kMaxSessionMinutes
                      ? () => _setMinutes(_minutes == 1 ? 5 : _minutes + 5)
                      : null,
                ),
              ],
            ),
            const Gap(Space.xs),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: Space.xs,
              runSpacing: Space.xs,
              children: [
                for (final m in _quickLengths)
                  ChoiceChip(
                    label: Text(l10n.minutesShort(m)),
                    selected: _minutes == m,
                    onSelected: (_) => _setMinutes(m),
                  ),
              ],
            ),
            const Gap(Space.xs),
            AnimatedSwitcher(
              duration: Motion.fast,
              child: problem == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      key: ValueKey(problem),
                      padding: const EdgeInsets.only(top: Space.xs),
                      child: Text(
                        problemText(l10n, problem),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ),
            ),
            SectionHeader(l10n.whatAreYouWorkingOn),
            LabelWrap(
              selected: _labelId,
              onSelect: (id) => setState(() => _labelId = id),
              onAdd: () async {
                final id = await createCustomLabel(context, ref);
                if (id != null && mounted) setState(() => _labelId = id);
              },
            ),
            const Gap(Space.lg),
            GradientButton(
              label: core.commonSave,
              icon: Icons.check_rounded,
              onPressed: problem != null
                  ? null
                  : () => Navigator.of(context).pop(SessionSaved(_candidate)),
            ),
            if (editing) ...[
              const Gap(Space.xs),
              TextButton.icon(
                onPressed: _delete,
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
                icon: const Icon(Icons.delete_outline_rounded),
                label: Text(l10n.deleteSession),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
