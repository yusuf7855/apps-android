import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'entries.dart';
import 'mood_face.dart';
import 'mood_style.dart';
import 'widgets.dart';

/// Opens one day: its check-ins (tap to edit) and a button to add one.
Future<void> openDay(BuildContext context, DateTime day) =>
    showAppSheet<void>(context, builder: (_) => DaySheet(day: day));

class DaySheet extends ConsumerStatefulWidget {
  const DaySheet({super.key, required this.day});

  final DateTime day;

  @override
  ConsumerState<DaySheet> createState() => _DaySheetState();
}

class _DaySheetState extends ConsumerState<DaySheet> {
  /// The check-in just deleted, offered back right here: a toast would
  /// show on the screen under this sheet.
  MoodEntry? _deleted;

  Future<void> _undo() async {
    final entry = _deleted;
    if (entry == null) return;
    setState(() => _deleted = null);
    await ref.read(moodRepositoryProvider).save(entry);
  }

  @override
  Widget build(BuildContext context) {
    final day = widget.day;
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final dayMood = ref.watch(daysProvider)[Dates.dayKey(day)];
    final entries = dayMood?.entries ?? const [];
    final future = Dates.dateOnly(day).isAfter(ref.watch(todayProvider));
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.lg),
          children: [
            Row(
              children: [
                if (dayMood != null) ...[
                  MoodFace(mood: dayMood.average, size: 48),
                  const Gap(Space.sm),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat.MMMMEEEEd(localeTag(context)).format(day),
                        style: theme.textTheme.titleLarge,
                      ),
                      Text(
                        dayMood == null
                            ? l10n.dayEmpty
                            : '${moodLabel(l10n, dayMood.mood)} · '
                                  '${l10n.averageValue(formatAverage(context, dayMood.average))} · '
                                  '${l10n.checkIns(entries.length)}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Gap(Space.md),
            if (_deleted case final deleted?)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.xs),
                child: UndoRow(
                  key: ValueKey(deleted.id),
                  message: l10n.entryDeleted,
                  onUndo: _undo,
                ),
              ),
            for (final (i, e) in entries.reversed.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.xs),
                child: EntryTile(
                  key: ValueKey(e.id),
                  entry: e,
                  onTap: () => editEntry(
                    context,
                    ref,
                    e,
                    onDeleted: (gone) => setState(() => _deleted = gone),
                  ),
                ).animate().fadeIn(delay: Motion.stagger * i),
              ),
            if (!future) ...[
              const Gap(Space.xs),
              OutlinedButton.icon(
                onPressed: () => addEntryOn(context, ref, day),
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.addForDay),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
