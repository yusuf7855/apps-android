import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'mood_face.dart';
import 'mood_picker.dart';
import 'mood_style.dart';
import 'tags.dart';
import 'widgets.dart';

/// One check-in in a list: face, mood, time, activities and note.
class EntryTile extends ConsumerWidget {
  const EntryTile({
    super.key,
    required this.entry,
    this.onTap,
    this.showDate = false,
  });

  final MoodEntry entry;
  final VoidCallback? onTap;

  /// Prefix the time with the date (lists that span several days).
  final bool showDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final byId = ref.watch(tagsByIdProvider);
    final tags = [
      for (final id in entry.tags)
        if (byId[id] != null) byId[id]!,
    ];
    final time = formatTime(context, entry.at);
    final when = showDate
        ? '${DateFormat.MMMEd(localeTag(context)).format(entry.at)} · $time'
        : time;
    final mood = moodLabel(l10n, entry.level);
    return AppCard(
      onTap: onTap,
      semanticLabel: '$mood, $when',
      padding: const EdgeInsets.symmetric(
        horizontal: Space.md,
        vertical: Space.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MoodFace(mood: entry.mood.toDouble(), size: 44, shadow: false),
          const Gap(Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      mood,
                      maxLines: 1,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Color.lerp(
                          moodColor(entry.level),
                          theme.colorScheme.onSurface,
                          0.45,
                        ),
                      ),
                    ),
                    const Gap(Space.xs),
                    // The time (and date) gives way first on narrow screens.
                    Expanded(
                      child: Text(
                        when,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                if (tags.isNotEmpty) ...[
                  const Gap(2),
                  Text(
                    tags
                        .map((t) => '${t.emoji} ${tagLabel(l10n, t)}')
                        .join('  '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
                if (entry.hasNote) ...[
                  const Gap(Space.xxs),
                  Text(
                    entry.note.trim(),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Result of [EntrySheet].
sealed class EntryEdit {
  const EntryEdit();
}

final class EntrySaved extends EntryEdit {
  const EntrySaved(this.entry);
  final MoodEntry entry;
}

final class EntryDeleted extends EntryEdit {
  const EntryDeleted();
}

/// Edits a check-in (mood, time, activities, note) or deletes it with undo.
/// From inside another sheet, [onDeleted] shows the undo there instead (a
/// toast would be hidden under that sheet).
Future<void> editEntry(
  BuildContext context,
  WidgetRef ref,
  MoodEntry entry, {
  ValueChanged<MoodEntry>? onDeleted,
}) async {
  final result = await showEditorSheet<EntryEdit>(
    context,
    builder: (_) => EntrySheet(entry: entry, day: entry.at),
  );
  if (result == null || !context.mounted) return;
  final l10n = AppLocalizations.of(context);
  final repo = ref.read(moodRepositoryProvider);
  switch (result) {
    case EntrySaved(entry: final edited):
      if (edited == entry) return;
      ref.track('entry_edited', {
        'has_note': edited.hasNote,
        'tag_count': edited.tags.length,
      });
      await repo.save(edited);
      if (context.mounted) showConfirmation(context, l10n.entryUpdated);
    case EntryDeleted() when onDeleted != null:
      await _remove(ref, entry);
      onDeleted(entry);
    case EntryDeleted():
      await deleteEntryWithUndo(context, ref, entry);
  }
}

Future<void> _remove(WidgetRef ref, MoodEntry entry) async {
  ref.track('entry_deleted');
  await ref.read(moodRepositoryProvider).remove(entry.id);
  Haptics.light();
}

Future<void> deleteEntryWithUndo(
  BuildContext context,
  WidgetRef ref,
  MoodEntry entry,
) async {
  final l10n = AppLocalizations.of(context);
  final repo = ref.read(moodRepositoryProvider);
  await _remove(ref, entry);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(l10n.entryDeleted),
        action: SnackBarAction(
          label: l10n.undo,
          onPressed: () => repo.save(entry),
        ),
      ),
    );
}

/// Adds a check-in to [day] (catching up on a missed day, or a second one
/// today).
Future<void> addEntryOn(
  BuildContext context,
  WidgetRef ref,
  DateTime day,
) async {
  final result = await showEditorSheet<EntryEdit>(
    context,
    builder: (_) => EntrySheet(day: day),
  );
  if (result is! EntrySaved || !context.mounted) return;
  final entry = result.entry;
  await ref.read(moodRepositoryProvider).save(entry);
  ref.track('mood_logged', {
    'has_note': entry.hasNote,
    'tag_count': entry.tags.length,
    'past_day': !Dates.isSameDay(entry.at, DateTime.now()),
  });
  Haptics.success();
  if (context.mounted) {
    showConfirmation(context, AppLocalizations.of(context).entrySaved);
  }
}

class EntrySheet extends ConsumerStatefulWidget {
  const EntrySheet({super.key, this.entry, required this.day});

  /// Null for a new check-in on [day].
  final MoodEntry? entry;
  final DateTime day;

  @override
  ConsumerState<EntrySheet> createState() => _EntrySheetState();
}

class _EntrySheetState extends ConsumerState<EntrySheet> {
  late int? _mood = widget.entry?.mood;
  late List<String> _tags = [...?widget.entry?.tags];
  late final _note = TextEditingController(text: widget.entry?.note ?? '');
  late DateTime _at = widget.entry?.at ?? _defaultTime();
  int _pulse = 0;

  /// Whether closing now would lose something: anything picked or typed
  /// for a new check-in, any change to one being edited.
  bool get _dirty {
    final e = widget.entry;
    final note = _note.text.trim();
    if (e == null) return _mood != null || _tags.isNotEmpty || note.isNotEmpty;
    return _mood != e.mood ||
        !listEquals(_tags, e.tags) ||
        note != e.note.trim() ||
        _at != e.at;
  }

  @override
  void initState() {
    super.initState();
    // Typing can make the sheet dirty: rebuild so back asks first.
    _note.addListener(_noteChanged);
  }

  bool _wasDirty = false;

  void _noteChanged() {
    if (_dirty != _wasDirty) setState(() {});
  }

  /// Back or a tap outside with something unsaved: asks first.
  Future<void> _confirmLeave() async {
    final discard = await confirmDiscard(context, isNew: widget.entry == null);
    if (discard && mounted) Navigator.of(context).pop();
  }

  DateTime _defaultTime() {
    final now = DateTime.now();
    final d = widget.day;
    if (Dates.isSameDay(d, now)) {
      return DateTime(now.year, now.month, now.day, now.hour, now.minute);
    }
    return DateTime(d.year, d.month, d.day, 20);
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  bool get _future => _at.isAfter(DateTime.now());

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_at),
    );
    if (picked == null) return;
    setState(() {
      _at = DateTime(_at.year, _at.month, _at.day, picked.hour, picked.minute);
    });
  }

  void _save() {
    final mood = _mood;
    if (mood == null || _future) return;
    final note = _note.text.trim();
    final entry =
        widget.entry?.copyWith(at: _at, mood: mood, tags: _tags, note: note) ??
        MoodEntry(
          id: const Uuid().v4(),
          at: _at,
          mood: mood,
          tags: _tags,
          note: note,
        );
    Navigator.of(context).pop(EntrySaved(entry));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final core = CoreLocalizations.of(context);
    final theme = Theme.of(context);
    final date = DateFormat.yMMMMEEEEd(localeTag(context)).format(_at);
    final dirty = _wasDirty = _dirty;
    return PopScope<EntryEdit>(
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
                widget.entry == null ? l10n.newEntryTitle : l10n.editEntryTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              Text(
                date,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const Gap(Space.md),
              MoodPicker(
                selected: _mood,
                faceSize: 46,
                pulseKey: _pulse,
                onSelected: (m) {
                  Haptics.medium();
                  setState(() {
                    _mood = m.value;
                    _pulse++;
                  });
                },
              ),
              const Gap(Space.sm),
              Center(
                child: ActionChip(
                  avatar: const Icon(Icons.schedule_rounded, size: 18),
                  label: Text('${l10n.time} · ${formatTime(context, _at)}'),
                  onPressed: _pickTime,
                ),
              ),
              if (_future)
                Padding(
                  padding: const EdgeInsets.only(top: Space.xs),
                  child: Text(
                    l10n.errorFuture,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              SectionHeader(l10n.tagsTitle),
              TagWrap(
                selected: _tags,
                onToggle: (id) => setState(() {
                  _tags = _tags.contains(id)
                      ? [
                          for (final t in _tags)
                            if (t != id) t,
                        ]
                      : [..._tags, id];
                }),
                onAdd: () async {
                  final id = await createCustomTag(context, ref);
                  if (id != null && mounted) {
                    setState(() => _tags = [..._tags, id]);
                  }
                },
              ),
              const Gap(Space.md),
              TextField(
                controller: _note,
                minLines: 2,
                maxLines: 5,
                maxLength: kMaxNoteLength,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(hintText: l10n.noteHint),
              ),
              const Gap(Space.sm),
              GradientButton(
                label: core.commonSave,
                icon: Icons.check_rounded,
                onPressed: _mood == null || _future ? null : _save,
              ),
              if (widget.entry != null) ...[
                const Gap(Space.xs),
                TextButton.icon(
                  onPressed: () =>
                      Navigator.of(context).pop(const EntryDeleted()),
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                  ),
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: Text(l10n.deleteEntry),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
