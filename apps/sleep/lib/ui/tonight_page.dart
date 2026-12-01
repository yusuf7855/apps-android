import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'format.dart';
import 'moon.dart';
import 'night_sheet.dart';
import 'widgets.dart';

/// Tonight: "Going to bed" starts a night, "Woke up" finishes it and opens
/// a panel for quality, tags and a note (saved as you go). Below: last
/// night and the week.
class TonightPage extends ConsumerStatefulWidget {
  const TonightPage({super.key});

  @override
  ConsumerState<TonightPage> createState() => _TonightPageState();
}

class _TonightPageState extends ConsumerState<TonightPage> {
  final _confetti = ConfettiController();
  final _note = TextEditingController();
  final _clock = ValueNotifier<DateTime>(DateTime.now());
  Timer? _ticker;
  Timer? _noteDebounce;
  bool _busy = false;
  int _pulse = 0;

  /// The night just finished, being detailed (already saved).
  Night? _draft;

  /// Goal-streak milestone the night reached (review prompt on Done).
  int? _milestone;

  // Kept for dispose(), where ref can no longer be used.
  late final SleepRepository _repo;
  late final AnalyticsService _analytics;

  @override
  void initState() {
    super.initState();
    _repo = ref.read(sleepRepositoryProvider);
    _analytics = ref.read(analyticsProvider);
    // Every second while asleep (the running clock), else every minute.
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final now = DateTime.now();
      if (ref.read(openNightProvider) != null ||
          now.minute != _clock.value.minute) {
        _clock.value = now;
      }
    });
  }

  @override
  void dispose() {
    // Leaving mid-panel keeps what was entered.
    final draft = _draft;
    if (draft != null) {
      final done = draft.copyWith(note: _note.text.trim());
      unawaited(_repo.save(done));
      unawaited(_analytics.log('night_logged', nightProps(done)));
    }
    _ticker?.cancel();
    _noteDebounce?.cancel();
    _note.dispose();
    _clock.dispose();
    _confetti.dispose();
    super.dispose();
  }

  Future<void> _goToBed() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    // A panel still open belongs to the previous night: finish it first.
    if (_draft != null) await _finish();
    setState(() => _busy = true);
    ref.track('bedtime_start');
    await _repo.goToBed();
    Haptics.medium();
    if (!mounted) return;
    _clock.value = DateTime.now();
    setState(() => _busy = false);
    showConfirmation(context, l10n.sleepWellToast);
  }

  Future<void> _wakeUp(Night open) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    final elapsed = open.duration(now);
    if (elapsed > const Duration(hours: kStaleNightHours)) {
      await _fixForgotten(open);
      return;
    }
    if (elapsed.inMinutes < kMinNightMinutes) {
      final discard = await showConfirmDialog(
        context,
        title: l10n.tooShortTitle,
        message: l10n.tooShortBody(kMinNightMinutes),
        confirmLabel: l10n.discardNight,
        destructive: true,
      );
      if (discard && mounted) await deleteNightWithUndo(context, ref, open);
      return;
    }
    await _finishNight(open.copyWith(wake: now));
  }

  /// "Woke up" long after the fact: ask when (the usual time the morning
  /// after going to bed).
  Future<void> _fixForgotten(Night open) async {
    final l10n = AppLocalizations.of(context);
    final suggested = suggestedWake(
      open.bedtime,
      usualWakeMinutes: ref.read(usualTimesProvider).wake,
      goalMinutes: ref.read(profileProvider).goalMinutes,
    );
    final result = await showEditorSheet<NightEdit>(
      context,
      builder: (_) => NightSheet(
        night: open.copyWith(wake: suggested),
        title: l10n.forgotWakeTitle,
      ),
    );
    if (!mounted || result == null) return;
    switch (result) {
      case NightSaved(:final night):
        await _repo.save(night);
        ref.track('night_logged', {...nightProps(night), 'manual': true});
        Haptics.success();
        if (mounted) showConfirmation(context, l10n.nightSaved);
      case NightDeleted():
        await deleteNightWithUndo(context, ref, open);
    }
  }

  /// Saves a finished night and opens the details panel; celebrates a
  /// goal-streak milestone.
  Future<void> _finishNight(Night done) async {
    final today = ref.read(todayProvider);
    final goal = ref.read(profileProvider).goalMinutes;
    final past = ref.read(pastNightsProvider);
    final before = goalStreak(groupByDay(past), today, goal);
    final after = goalStreak(groupByDay([...past, done]), today, goal);
    final milestone = goalMilestone(before: before, after: after);
    _note.clear();
    setState(() {
      _draft = done;
      _milestone = milestone;
      _busy = true;
    });
    await _repo.save(done);
    if (!mounted) return;
    setState(() => _busy = false);
    if (milestone != null) {
      _celebrate(milestone);
    } else {
      Haptics.success();
    }
  }

  void _celebrate(int nights) {
    final l10n = AppLocalizations.of(context);
    ref.track('goal_streak', {'nights': nights});
    _confetti.burst();
    Haptics.success();
    showConfirmation(context, l10n.goalStreakToast(nights));
  }

  void _update(Night night) {
    setState(() => _draft = night);
    unawaited(_repo.save(night));
  }

  void _onNote(String text) {
    _noteDebounce?.cancel();
    _noteDebounce = Timer(const Duration(milliseconds: 600), () {
      final d = _draft;
      if (d != null && mounted) _update(d.copyWith(note: text.trim()));
    });
  }

  /// Closes the panel and saves; returns the finished night.
  Future<Night?> _finish() async {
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
    unawaited(_analytics.log('night_logged', nightProps(done)));
    Haptics.success();
    // A good streak on a night that felt fine: the only place that asks
    // for a store rating.
    if (milestone != null && (done.quality ?? 4) >= SleepQuality.good.value) {
      unawaited(
        Future<void>.delayed(const Duration(milliseconds: 1200))
            .then((_) => review.maybeRequestReview(trigger: 'goal_streak')),
      );
    }
    return done;
  }

  Future<void> _editBedtime(Night open) async {
    final result = await showAppSheet<NightEdit>(
      context,
      builder: (_) => BedtimeSheet(night: open),
    );
    if (!mounted || result == null) return;
    switch (result) {
      case NightSaved(:final night):
        ref.track('bedtime_edited');
        await _repo.save(night);
        _clock.value = DateTime.now();
      case NightDeleted():
        await deleteNightWithUndo(context, ref, open);
    }
  }

  Future<void> _openNight(Night night) async {
    // The night still being detailed is finished first (and its latest
    // note handed over).
    final current = night.id == _draft?.id ? await _finish() : night;
    if (!mounted || current == null) return;
    await editNight(context, ref, current);
  }

  Future<void> _logLastNight() async {
    final night = await logNight(
      context,
      ref,
      wakeDay: ref.read(todayProvider),
    );
    if (night == null || !mounted) return;
    final today = ref.read(todayProvider);
    final goal = ref.read(profileProvider).goalMinutes;
    final others = [
      for (final n in ref.read(pastNightsProvider))
        if (n.id != night.id) n,
    ];
    final milestone = goalMilestone(
      before: goalStreak(groupByDay(others), today, goal),
      after: goalStreak(groupByDay([...others, night]), today, goal),
    );
    if (milestone != null) _celebrate(milestone);
  }

  Future<void> _openDay(DateTime day) async {
    final sleepDay = ref.read(daysProvider)[Dates.dayKey(day)];
    if (sleepDay != null) {
      await _openNight(sleepDay.main);
    } else if (!day.isAfter(ref.read(todayProvider))) {
      await logNight(context, ref, wakeDay: day);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = localeTag(context);
    final today = ref.watch(todayProvider);
    final open = ref.watch(openNightProvider);
    final last = ref.watch(lastNightProvider);
    final profile = ref.watch(profileProvider);
    final streak = ref.watch(loggedStreakProvider);
    final days = ref.watch(daysProvider);
    final draft = _draft;
    final now = DateTime.now();

    // The night being detailed was deleted elsewhere: close the panel.
    ref.listen(allNightsProvider, (previous, next) {
      final d = _draft;
      bool has(List<Night>? list) => list?.any((n) => n.id == d?.id) ?? false;
      if (d != null && has(previous) && !has(next)) {
        setState(() => _draft = null);
      }
    });

    final Widget hero;
    if (open != null) {
      hero = ValueListenableBuilder<DateTime>(
        key: const ValueKey('asleep'),
        valueListenable: _clock,
        builder: (context, now, _) => _AsleepHero(
          night: open,
          now: now,
          goal: profile.goal,
          busy: _busy,
          onWakeUp: () => _wakeUp(open),
          onEditBedtime: () => _editBedtime(open),
        ),
      );
    } else if (draft != null) {
      hero = _MorningPanel(
        key: const ValueKey('panel'),
        night: draft,
        goal: profile.goal,
        note: _note,
        pulseKey: _pulse,
        onQuality: (q) {
          Haptics.medium();
          setState(() => _pulse++);
          _update(draft.copyWith(quality: q.value));
        },
        onToggleTag: (id) =>
            _update(draft.copyWith(tags: toggleTag(draft.tags, id))),
        onNote: _onNote,
        onDone: _finish,
      );
    } else {
      hero = ValueListenableBuilder<DateTime>(
        key: const ValueKey('awake'),
        valueListenable: _clock,
        builder: (context, now, _) => _AwakeHero(
          profile: profile,
          now: now,
          busy: _busy,
          onGoToBed: _goToBed,
          onLogPast: () => logNight(
            context,
            ref,
            wakeDay: missedNightDay(
              now,
              loggedToday: last != null,
              loggedDays: ref.read(daysProvider).keys.toSet(),
            ),
          ),
        ),
      );
    }

    final showCatchUp =
        open == null &&
        draft == null &&
        last == null &&
        now.hour >= 5 &&
        now.hour < 18;

    return ConfettiOverlay(
      controller: _confetti,
      child: AppPage(
        overline: DateFormat.MMMMEEEEd(locale).format(today),
        title: open != null ? l10n.titleAsleep : greeting(l10n, now),
        actions: [
          StreakChip(streak: streak, onTap: () => context.go('/insights')),
        ],
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: Space.page),
            sliver: SliverList.list(
              children: [
                const Gap(Space.sm),
                AnimatedSwitcher(
                  duration: Motion.slow,
                  switchInCurve: Motion.standard,
                  child: hero,
                ).animate().fadeIn(duration: Motion.slow).scaleXY(begin: 0.97),
                if (showCatchUp) ...[
                  const Gap(Space.md),
                  _CatchUpCard(onLog: _logLastNight),
                ],
                if (last != null && draft == null) ...[
                  SectionHeader(l10n.lastNight),
                  NightTile(
                    key: ValueKey(last.id),
                    night: last,
                    goalMinutes: profile.goalMinutes,
                    onTap: () => _openNight(last),
                  ).animate().fadeIn(duration: Motion.slow),
                ],
                SectionHeader(l10n.thisWeek),
                WeekStrip(
                  days: days,
                  today: today,
                  goalMinutes: profile.goalMinutes,
                  onDay: _openDay,
                ),
                const Gap(Space.xs),
                Text(
                  l10n.goalLine(formatDuration(l10n, profile.goal)),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Awake: tonight's target bedtime under a night sky, and the big button.
class _AwakeHero extends StatelessWidget {
  const _AwakeHero({
    required this.profile,
    required this.now,
    required this.busy,
    required this.onGoToBed,
    required this.onLogPast,
  });

  final SleepProfile profile;
  final DateTime now;
  final bool busy;
  final VoidCallback onGoToBed;
  final VoidCallback onLogPast;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final bedtime = upcomingBedtime(now, profile.bedtimeMinutes);
    final until = bedtime.difference(now);
    final status = until.isNegative
        ? l10n.pastBedtime
        : until.inMinutes < 1
        ? l10n.bedtimeNow
        // The duration never breaks ("… 12 sa 23" / "dk" at large text).
        : l10n.bedtimeIn(
            formatDuration(l10n, until).replaceAll(' ', '\u00A0'),
          );
    const white = Colors.white;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NightSky(
          child: Padding(
            padding: const EdgeInsets.all(Space.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Text stays clear of the moon in the top right corner.
                Padding(
                  padding: const EdgeInsets.only(right: 76),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.targetBedtime,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: white.withValues(alpha: 0.75),
                        ),
                      ),
                      ClockText(
                        formatClock(context, profile.bedtimeMinutes),
                        style: theme.textTheme.displayMedium?.copyWith(
                          color: white,
                        ),
                      ),
                      const Gap(Space.xxs),
                      Text(
                        status,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: white,
                        ),
                      ),
                    ],
                  ),
                ),
                const Gap(Space.md),
                Wrap(
                  spacing: Space.xs,
                  runSpacing: Space.xs,
                  children: [
                    _SkyPill(
                      icon: Icons.wb_sunny_rounded,
                      text: formatClock(context, profile.wakeMinutes),
                    ),
                    _SkyPill(
                      icon: Icons.flag_rounded,
                      text: formatDuration(l10n, profile.goal),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const Gap(Space.md),
        GradientButton(
          label: l10n.goingToBed,
          icon: Icons.bedtime_rounded,
          loading: busy,
          onPressed: onGoToBed,
        ),
        Center(
          child: TextButton.icon(
            onPressed: onLogPast,
            icon: const Icon(Icons.edit_calendar_rounded, size: 18),
            label: Text(l10n.logPastNight),
          ),
        ),
      ],
    );
  }
}

class _SkyPill extends StatelessWidget {
  const _SkyPill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.sm,
        vertical: Space.xxs,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const Gap(Space.xxs),
          Text(
            text,
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }
}

/// Asleep: time since going to bed on a ring that fills toward the goal.
class _AsleepHero extends StatelessWidget {
  const _AsleepHero({
    required this.night,
    required this.now,
    required this.goal,
    required this.busy,
    required this.onWakeUp,
    required this.onEditBedtime,
  });

  final Night night;
  final DateTime now;
  final Duration goal;
  final bool busy;
  final VoidCallback onWakeUp;
  final VoidCallback onEditBedtime;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final elapsed = night.duration(now);
    final progress = goal.inSeconds == 0
        ? 1.0
        : elapsed.inSeconds / goal.inSeconds;
    final goalAt = night.bedtime.add(goal);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Gap(Space.sm),
        HeroRing(
          progress: progress,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🌙', style: TextStyle(fontSize: 26)),
              Text(
                l10n.asleepSince(formatTime(context, night.bedtime)),
                textAlign: TextAlign.center,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              ClockText(formatElapsed(elapsed)),
              Text(
                progress >= 1
                    ? l10n.goalReached
                    : l10n.percentOfGoal(formatPercent(context, progress)),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
        const Gap(Space.lg),
        Row(
          children: [
            Expanded(
              child: InfoTile(
                label: l10n.wentToBed,
                value: formatTime(context, night.bedtime),
                icon: Icons.edit_rounded,
                onTap: onEditBedtime,
              ),
            ),
            const Gap(Space.xs),
            Expanded(
              child: InfoTile(
                label: l10n.goalWakeUp,
                value: formatTime(context, goalAt),
              ),
            ),
          ],
        ),
        const Gap(Space.md),
        GradientButton(
          label: l10n.wokeUp,
          icon: Icons.wb_sunny_rounded,
          loading: busy,
          colors: const [Color(0xFFF59E0B), Color(0xFFF472B6)],
          onPressed: onWakeUp,
        ),
      ],
    );
  }
}

/// Right after waking up: how long you slept against the goal, then
/// quality, tags and a note.
class _MorningPanel extends StatelessWidget {
  const _MorningPanel({
    super.key,
    required this.night,
    required this.goal,
    required this.note,
    required this.pulseKey,
    required this.onQuality,
    required this.onToggleTag,
    required this.onNote,
    required this.onDone,
  });

  final Night night;
  final Duration goal;
  final TextEditingController note;
  final Object pulseKey;
  final ValueChanged<SleepQuality> onQuality;
  final ValueChanged<String> onToggleTag;
  final ValueChanged<String> onNote;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final slept = night.duration();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.goodMorning,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          ClockText(
            formatDuration(l10n, slept),
            style: theme.textTheme.displaySmall,
          ),
          Text(
            '${formatTime(context, night.bedtime)} → '
            '${formatTime(context, night.wake!)}',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const Gap(Space.xs),
          Center(
            child: GoalPill(slept: slept, goal: goal),
          ),
          SectionHeader(l10n.howDidYouSleep),
          QualityPicker(
            selected: night.quality,
            onSelected: onQuality,
            pulseKey: pulseKey,
          ),
          SectionHeader(l10n.tagsQuestion),
          TagWrap(selected: night.tags, onToggle: onToggleTag),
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
    ).animate().fadeIn(duration: Motion.normal).slideY(begin: -0.03);
  }
}

/// Morning without a log: one tap to add last night.
class _CatchUpCard extends StatelessWidget {
  const _CatchUpCard({required this.onLog});

  final VoidCallback onLog;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AppCard(
      onTap: onLog,
      semanticLabel: l10n.logLastNight,
      child: Row(
        children: [
          IconBubble(
            icon: Icons.edit_calendar_rounded,
            color: theme.colorScheme.primary,
            size: 44,
          ),
          const Gap(Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.logLastNight, style: theme.textTheme.titleMedium),
                Text(l10n.logLastNightBody, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
