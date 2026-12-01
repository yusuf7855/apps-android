import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'day_sheet.dart';
import 'entries.dart';
import 'mood_face.dart';
import 'mood_picker.dart';
import 'mood_style.dart';
import 'tags.dart';
import 'widgets.dart';

/// Today: one tap on a face saves a check-in; activities and a note can
/// follow in the panel that opens below (saved as you go).
class TodayPage extends ConsumerStatefulWidget {
  const TodayPage({super.key});

  @override
  ConsumerState<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends ConsumerState<TodayPage> {
  final _confetti = ConfettiController();
  final _note = TextEditingController();
  Timer? _noteDebounce;

  /// The check-in being detailed (already saved).
  MoodEntry? _draft;

  /// Streak milestone the current check-in reached (review prompt on Done).
  int? _milestone;
  int _taps = 0;

  // Kept for dispose(), where ref can no longer be used.
  late final MoodRepository _repo;
  late final AnalyticsService _analytics;

  @override
  void initState() {
    super.initState();
    _repo = ref.read(moodRepositoryProvider);
    _analytics = ref.read(analyticsProvider);
  }

  @override
  void dispose() {
    // Leaving mid-check-in keeps what was entered.
    final draft = _draft;
    if (draft != null) {
      final done = draft.copyWith(note: _note.text.trim());
      unawaited(_repo.save(done));
      unawaited(_analytics.log('mood_logged', _props(done)));
    }
    _noteDebounce?.cancel();
    _note.dispose();
    _confetti.dispose();
    super.dispose();
  }

  /// Analytics never see the mood, the tags or the note itself.
  static Map<String, Object?> _props(MoodEntry e) => {
    'has_note': e.hasNote,
    'tag_count': e.tags.length,
  };

  Future<void> _onMood(Mood mood) async {
    Haptics.medium();
    setState(() => _taps++);
    final draft = _draft;
    if (draft != null) {
      // Changing your mind while the panel is open edits the same check-in.
      _update(draft.copyWith(mood: mood.value));
      return;
    }
    final firstToday = ref.read(todayEntriesProvider).isEmpty;
    final before = ref.read(allEntriesProvider);
    final entry = MoodEntry(
      id: const Uuid().v4(),
      at: DateTime.now(),
      mood: mood.value,
    );
    final streak = checkInStreak([...before, entry], ref.read(todayProvider));
    final milestone = milestoneReached(firstToday: firstToday, streak: streak);
    // The panel opens at once; the write follows (storage can be slow,
    // e.g. IndexedDB on the web).
    _note.clear();
    setState(() {
      _draft = entry;
      _milestone = milestone;
    });
    if (milestone != null) _celebrate(milestone, entry);
    await _repo.save(entry);
  }

  void _celebrate(int days, MoodEntry entry) {
    final l10n = AppLocalizations.of(context);
    ref.track('streak_milestone', {'days': days});
    if (entry.mood >= Mood.okay.value) {
      _confetti.burst();
      Haptics.success();
      showConfirmation(context, l10n.milestoneToast(days));
    } else {
      // No party on a hard day; still acknowledge showing up.
      showConfirmation(context, l10n.milestoneGentle(days));
    }
  }

  void _update(MoodEntry entry) {
    setState(() => _draft = entry);
    unawaited(_repo.save(entry));
  }

  void _toggleTag(String id) {
    final d = _draft;
    if (d == null) return;
    _update(
      d.copyWith(
        tags: d.tags.contains(id)
            ? [
                for (final t in d.tags)
                  if (t != id) t,
              ]
            : [...d.tags, id],
      ),
    );
  }

  Future<void> _addTag() async {
    final id = await createCustomTag(context, ref);
    if (id != null && mounted && _draft != null) _toggleTag(id);
  }

  void _onNote(String text) {
    _noteDebounce?.cancel();
    _noteDebounce = Timer(const Duration(milliseconds: 600), () {
      final d = _draft;
      if (d != null && mounted) _update(d.copyWith(note: text.trim()));
    });
  }

  /// Closes the panel and saves; returns the finished check-in.
  Future<MoodEntry?> _finish() async {
    final draft = _draft;
    if (draft == null) return null;
    _noteDebounce?.cancel();
    final done = draft.copyWith(note: _note.text.trim());
    final milestone = _milestone;
    final review = ref.read(reviewServiceProvider);
    FocusScope.of(context).unfocus();
    setState(() {
      _draft = null;
      _milestone = null;
    });
    await _repo.save(done);
    unawaited(_analytics.log('mood_logged', _props(done)));
    Haptics.success();
    if (isHappyMoment(mood: done.mood, milestone: milestone)) {
      // A good moment: the only place that asks for a store rating.
      unawaited(
        Future<void>.delayed(const Duration(milliseconds: 1200)).then(
          (_) => review.maybeRequestReview(
            trigger: milestone != null ? 'streak_milestone' : 'great_day',
          ),
        ),
      );
    }
    return done;
  }

  Future<void> _openEntry(MoodEntry entry) async {
    // The check-in still being detailed is finished first (and its latest
    // note handed over: the list may not have caught up yet).
    final current = entry.id == _draft?.id ? await _finish() : entry;
    if (!mounted || current == null) return;
    await editEntry(context, ref, current);
  }

  String _reaction(AppLocalizations l10n, Mood mood) => switch (mood) {
    Mood.great => l10n.reactionGreat,
    Mood.good => l10n.reactionGood,
    Mood.okay => l10n.reactionOkay,
    Mood.bad || Mood.awful => l10n.reactionLow,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = localeTag(context);
    final today = ref.watch(todayProvider);
    final days = ref.watch(daysProvider);
    final todayEntries = ref.watch(todayEntriesProvider);
    final streak = ref.watch(streakProvider);
    final draft = _draft;
    final todayMood = days[Dates.dayKey(today)];

    // The check-in being detailed was deleted elsewhere: close the panel.
    ref.listen(allEntriesProvider, (previous, next) {
      final d = _draft;
      bool has(List<MoodEntry>? list) =>
          list?.any((e) => e.id == d?.id) ?? false;
      if (d != null && has(previous) && !has(next)) {
        setState(() => _draft = null);
      }
    });

    return ConfettiOverlay(
      controller: _confetti,
      child: AppPage(
        overline: DateFormat.MMMMEEEEd(locale).format(today),
        title: greeting(l10n, DateTime.now()),
        actions: [
          StreakChip(streak: streak, onTap: () => context.go('/insights')),
        ],
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: Space.page),
            sliver: SliverList.list(
              children: [
                const Gap(Space.sm),
                AppCard(
                  padding: const EdgeInsets.fromLTRB(
                    Space.sm,
                    Space.lg,
                    Space.sm,
                    Space.sm,
                  ),
                  child: Column(
                    children: [
                      AnimatedMoodFace(
                            mood: draft?.mood.toDouble() ?? 3,
                            size: 124,
                            bounceKey: _taps,
                          )
                          .animate(onPlay: (c) => c.repeat(reverse: true))
                          .moveY(
                            begin: -3,
                            end: 3,
                            duration: 2200.ms,
                            curve: Curves.easeInOut,
                          ),
                      const Gap(Space.sm),
                      AnimatedSwitcher(
                        duration: Motion.normal,
                        child: Text(
                          draft == null
                              ? l10n.howAreYou
                              : moodLabel(l10n, draft.level),
                          key: ValueKey(draft?.mood),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall,
                        ),
                      ),
                      const Gap(Space.xxs),
                      AnimatedSwitcher(
                        duration: Motion.normal,
                        child: Text(
                          draft == null
                              ? l10n.tapToCheckIn
                              : '${_reaction(l10n, draft.level)}\n'
                                    '${l10n.savedAt(formatTime(context, draft.at))}',
                          key: ValueKey('${draft?.id}-${draft?.mood}'),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const Gap(Space.md),
                      MoodPicker(
                        selected: draft?.mood,
                        onSelected: _onMood,
                        pulseKey: _taps,
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: Motion.slow).scaleXY(begin: 0.97),
                AnimatedSize(
                  duration: Motion.slow,
                  curve: Motion.standard,
                  alignment: Alignment.topCenter,
                  child: draft == null
                      ? const SizedBox(width: double.infinity)
                      : Padding(
                          padding: const EdgeInsets.only(top: Space.md),
                          child: _DetailsPanel(
                            entry: draft,
                            note: _note,
                            onToggleTag: _toggleTag,
                            onAddTag: _addTag,
                            onNote: _onNote,
                            onDone: _finish,
                          ),
                        ),
                ),
                SectionHeader(l10n.thisWeek),
                WeekStrip(
                  days: days,
                  today: today,
                  onDay: (d) => openDay(context, d),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Space.xxs,
                    Space.xl,
                    Space.xxs,
                    Space.sm,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.todayTitle,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      if (todayMood != null) ...[
                        MoodFace(
                          mood: todayMood.average,
                          size: 22,
                          shadow: false,
                        ),
                        const Gap(Space.xxs),
                        Text(
                          l10n.averageValue(
                            formatAverage(context, todayMood.average),
                          ),
                          style: theme.textTheme.labelLarge,
                        ),
                      ],
                    ],
                  ),
                ),
                if (todayEntries.isEmpty)
                  Text(
                    l10n.noEntriesToday,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                for (final (i, e) in todayEntries.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Space.xs),
                    child: EntryTile(
                      key: ValueKey(e.id),
                      entry: e.id == draft?.id ? draft! : e,
                      onTap: () => _openEntry(e),
                    ).animate().fadeIn(delay: Motion.stagger * i),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailsPanel extends StatelessWidget {
  const _DetailsPanel({
    required this.entry,
    required this.note,
    required this.onToggleTag,
    required this.onAddTag,
    required this.onNote,
    required this.onDone,
  });

  final MoodEntry entry;
  final TextEditingController note;
  final ValueChanged<String> onToggleTag;
  final VoidCallback onAddTag;
  final ValueChanged<String> onNote;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.whatsUp, style: theme.textTheme.titleMedium),
          const Gap(Space.sm),
          TagWrap(selected: entry.tags, onToggle: onToggleTag, onAdd: onAddTag),
          const Gap(Space.md),
          TextField(
            controller: note,
            minLines: 1,
            maxLines: 4,
            maxLength: kMaxNoteLength,
            textCapitalization: TextCapitalization.sentences,
            onChanged: onNote,
            decoration: InputDecoration(
              hintText: l10n.noteHint,
              counterText: '',
              prefixIcon: const Icon(Icons.edit_note_rounded),
            ),
          ),
          const Gap(Space.xs),
          Row(
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 14,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const Gap(Space.xxs),
              Expanded(
                child: Text(l10n.notePrivate, style: theme.textTheme.bodySmall),
              ),
            ],
          ),
          const Gap(Space.md),
          GradientButton(
            label: l10n.done,
            icon: Icons.check_rounded,
            onPressed: onDone,
          ),
        ],
      ),
    ).animate().fadeIn(duration: Motion.normal).slideY(begin: -0.04);
  }
}
