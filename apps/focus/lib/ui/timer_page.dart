import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/timer.dart';
import '../l10n/gen/app_localizations.dart';
import '../services/notification_access.dart';
import '../state/providers.dart';
import 'dial.dart';
import 'format.dart';
import 'labels.dart';
import 'widgets.dart';

/// The timer: the dial, what you're working on, start / pause / skip /
/// stop, and today's progress toward the goal. Phases that ended while the
/// app was closed are summed up at the top.
class TimerPage extends ConsumerStatefulWidget {
  const TimerPage({super.key});

  @override
  ConsumerState<TimerPage> createState() => _TimerPageState();
}

class _TimerPageState extends ConsumerState<TimerPage> {
  late final ValueNotifier<DateTime> _clock;
  Timer? _ticker;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _clock = ValueNotifier(ref.read(clockProvider)());
    // The countdown redraws every second while a phase runs (cheaply: only
    // the dial listens), else once a minute.
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final now = ref.read(clockProvider)();
      if (ref.read(timerProvider).isRunning ||
          now.minute != _clock.value.minute) {
        _clock.value = now;
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _clock.dispose();
    super.dispose();
  }

  TimerNotifier get _timer => ref.read(timerProvider.notifier);

  void _tick() => _clock.value = ref.read(clockProvider)();

  Future<void> _start() async {
    if (_busy) return;
    setState(() => _busy = true);
    Haptics.medium();
    await _timer.start();
    // The first session with alerts on is when notifications are worth
    // asking for (if onboarding was skipped or the phone never asked).
    if (ref.read(profileProvider).alerts) unawaited(askForAlertsOnce(ref));
    if (!mounted) return;
    _tick();
    setState(() => _busy = false);
  }

  void _pause() {
    Haptics.light();
    _timer.pause();
    _tick();
  }

  void _resume() {
    Haptics.light();
    _timer.resume();
    _tick();
  }

  /// Skip / stop: confirms first when it would end a focus session early
  /// (the time so far is kept).
  Future<void> _end({required bool stop}) async {
    final l10n = AppLocalizations.of(context);
    final s = ref.read(timerProvider);
    final now = ref.read(clockProvider)();
    final focused = s.elapsed(now);
    if (s.isFocusActive && !s.isDue(now)) {
      final keeps = focused.inSeconds >= kMinLoggedSeconds;
      final ok = await showConfirmDialog(
        context,
        title: stop ? l10n.stopTitle : l10n.skipTitle,
        message: keeps
            ? l10n.endEarlyBody(formatDuration(l10n, focused))
            : l10n.endEarlyNothingBody,
        confirmLabel: stop ? l10n.stop : l10n.skip,
        destructive: stop,
      );
      if (!ok || !mounted) return;
    }
    Haptics.light();
    final update = stop ? await _timer.stop() : await _timer.skip();
    ref.track(stop ? 'phase_stopped' : 'phase_skipped', {
      'phase': s.phase.name,
    });
    if (!mounted) return;
    _tick();
    final logged = update.logged.where((x) => !x.completed).firstOrNull;
    if (logged != null) {
      showConfirmation(
        context,
        l10n.savedPartial(formatDuration(l10n, logged.duration)),
      );
    }
  }

  Future<void> _pickLabel() async {
    final choice = await showAppSheet<LabelChoice>(
      context,
      builder: (_) =>
          LabelPickerSheet(selected: ref.read(timerProvider).labelId),
    );
    if (choice == null || !mounted) return;
    _timer.setLabel(choice.labelId);
  }

  void _selectPhase(Phase phase) {
    Haptics.selection();
    _timer.selectPhase(phase);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = localeTag(context);
    final state = ref.watch(timerProvider);
    final settings = ref.watch(timerSettingsProvider);
    final profile = ref.watch(profileProvider);
    final todayDay = ref.watch(todayFocusProvider);
    final streak = ref.watch(goalStreakProvider);
    final away = ref.watch(awayProvider);
    final today = ref.watch(todayProvider);

    final title = switch ((state.isIdle, state.isPaused, state.phase)) {
      (_, true, _) => l10n.titlePaused,
      (true, _, Phase.focus) => l10n.titleReady,
      (true, _, _) => l10n.titleBreakNext,
      (false, _, Phase.focus) => l10n.titleFocusing,
      (false, _, _) => l10n.titleOnBreak,
    };

    return AppPage(
      overline: DateFormat.MMMMEEEEd(locale).format(today),
      title: title,
      actions: [StreakChip(streak: streak, onTap: () => context.go('/stats'))],
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          sliver: SliverList.list(
            children: [
              if (away.isNotEmpty) ...[
                const Gap(Space.xs),
                _AwayCard(
                  ended: away,
                  onDismiss: () => ref.read(awayProvider.notifier).clear(),
                ),
              ],
              const Gap(Space.sm),
              _PhaseSwitcher(
                phase: state.phase,
                enabled: state.isIdle,
                onSelect: _selectPhase,
              ),
              const Gap(Space.lg),
              ValueListenableBuilder<DateTime>(
                valueListenable: _clock,
                builder: (context, now, _) => TimerDial(
                  state: state,
                  now: now,
                  settings: settings,
                ),
              ).animate().fadeIn(duration: Motion.slow).scaleXY(begin: 0.96),
              const Gap(Space.md),
              AnimatedSwitcher(
                duration: Motion.normal,
                child: state.phase == Phase.focus
                    ? Center(
                        key: const ValueKey('label'),
                        child: LabelButton(
                          labelId: state.labelId,
                          onTap: _pickLabel,
                        ),
                      )
                    : Text(
                        key: ValueKey(state.phase),
                        state.phase == Phase.longBreak
                            ? l10n.longBreakHint
                            : l10n.shortBreakHint,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
              ),
              const Gap(Space.lg),
              // Alerts on, notifications refused: the session still runs,
              // but nothing will ring at its end. Say so, with a way out.
              if (!state.isIdle &&
                  profile.alerts &&
                  ref.watch(notificationsAllowedProvider).value == false) ...[
                _SilentHint(
                  onAllow: () => allowNotificationsForAlerts(context, ref),
                ),
                const Gap(Space.md),
              ],
              _Controls(
                state: state,
                busy: _busy,
                onStart: _start,
                onPause: _pause,
                onResume: _resume,
                onSkip: () => _end(stop: false),
                onStop: () => _end(stop: true),
              ),
              SectionHeader(l10n.today),
              _TodayCard(
                done: todayDay?.completed ?? 0,
                goal: profile.dailyGoal,
                focused: todayDay?.focused ?? Duration.zero,
                onTap: () => context.go('/stats'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Focus · short break · long break: shows the phase, and picks the next
/// one while idle.
class _PhaseSwitcher extends StatelessWidget {
  const _PhaseSwitcher({
    required this.phase,
    required this.enabled,
    required this.onSelect,
  });

  final Phase phase;
  final bool enabled;
  final ValueChanged<Phase> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: Row(
        children: [
          for (final p in Phase.values)
            Expanded(
              child: Semantics(
                selected: p == phase,
                button: enabled,
                child: Pressable(
                  onTap: enabled && p != phase ? () => onSelect(p) : null,
                  semanticLabel: phaseName(l10n, p),
                  child: AnimatedContainer(
                    duration: Motion.normal,
                    curve: Motion.standard,
                    padding: const EdgeInsets.symmetric(
                      horizontal: Space.xxs,
                      vertical: Space.xs,
                    ),
                    decoration: BoxDecoration(
                      color: p == phase ? scheme.surfaceContainerLowest : null,
                      borderRadius: BorderRadius.circular(Radii.pill),
                      boxShadow: p == phase
                          ? [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    alignment: Alignment.center,
                    // Shrinks rather than "Kurze Pa…" (German, large text).
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        phaseName(l10n, p),
                        maxLines: 1,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: p == phase
                              ? scheme.onSurface
                              : scheme.onSurfaceVariant.withValues(
                                  alpha: enabled ? 1 : 0.6,
                                ),
                          fontWeight: p == phase
                              ? FontWeight.w800
                              : FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.state,
    required this.busy,
    required this.onStart,
    required this.onPause,
    required this.onResume,
    required this.onSkip,
    required this.onStop,
  });

  final TimerState state;
  final bool busy;
  final VoidCallback onStart;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onSkip;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = state.phase == Phase.focus ? null : phaseColors(state.phase);
    if (state.isIdle) {
      return Column(
        key: const ValueKey('idle'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GradientButton(
            label: state.phase == Phase.focus
                ? l10n.startFocus
                : l10n.startBreak,
            icon: Icons.play_arrow_rounded,
            loading: busy,
            colors: colors,
            onPressed: onStart,
          ),
          if (state.phase.isBreak)
            Center(
              child: TextButton.icon(
                onPressed: onSkip,
                icon: const Icon(Icons.skip_next_rounded, size: 20),
                label: Text(l10n.skipBreak),
              ),
            ),
        ],
      );
    }
    return Row(
      key: const ValueKey('active'),
      children: [
        CircleIconButton(
          icon: Icons.stop_rounded,
          tooltip: l10n.stop,
          size: 56,
          onPressed: onStop,
        ),
        const Gap(Space.md),
        Expanded(
          child: state.isPaused
              ? GradientButton(
                  label: l10n.resume,
                  icon: Icons.play_arrow_rounded,
                  colors: colors,
                  onPressed: onResume,
                )
              : GradientButton(
                  label: l10n.pause,
                  icon: Icons.pause_rounded,
                  colors: colors,
                  onPressed: onPause,
                ),
        ),
        const Gap(Space.md),
        CircleIconButton(
          icon: Icons.skip_next_rounded,
          tooltip: l10n.skip,
          size: 56,
          onPressed: onSkip,
        ),
      ],
    );
  }
}

/// Today against the goal: dots, sessions and focus time.
class _TodayCard extends StatelessWidget {
  const _TodayCard({
    required this.done,
    required this.goal,
    required this.focused,
    required this.onTap,
  });

  final int done;
  final int goal;
  final Duration focused;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    final reached = done >= goal;
    return AppCard(
      onTap: onTap,
      semanticLabel:
          '${l10n.today}: ${l10n.goalProgress(done, goal)}, '
          '${l10n.focusedTime(formatDuration(l10n, focused))}',
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.goalProgress(done, goal),
                  style: theme.textTheme.titleMedium,
                ),
                const Gap(Space.xs),
                GoalDots(done: done, goal: goal),
                const Gap(Space.xs),
                Text(
                  reached ? l10n.goalReachedLine : l10n.toGoal(goal - done),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: reached
                        ? brand.success
                        : theme.colorScheme.onSurfaceVariant,
                    fontWeight: reached ? FontWeight.w700 : null,
                  ),
                ),
              ],
            ),
          ),
          const Gap(Space.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatDuration(l10n, focused),
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(l10n.focused, style: theme.textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}

/// What happened while the app was closed.
class _AwayCard extends ConsumerWidget {
  const _AwayCard({required this.ended, required this.onDismiss});

  final List<PhaseEnd> ended;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final labels = ref.watch(labelsByIdProvider);
    String line(PhaseEnd e) {
      final at = formatTime(context, e.end);
      if (e.phase == Phase.focus) {
        final label = labels[e.labelId];
        final what = label == null ? '' : ' · ${labelName(l10n, label)}';
        return '✓ ${l10n.awayFocusDone(at, formatDuration(l10n, e.focused))}'
            '$what';
      }
      return '${phaseEmoji(e.phase)} ${l10n.awayBreakDone(phaseName(l10n, e.phase), at)}';
    }

    return AppCard(
      color: theme.colorScheme.primary.withValues(alpha: 0.08),
      padding: const EdgeInsets.fromLTRB(Space.md, Space.sm, Space.xs, Space.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.awayTitle, style: theme.textTheme.titleSmall),
                const Gap(Space.xxs),
                for (final e in ended.reversed.take(4).toList().reversed)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(line(e), style: theme.textTheme.bodyMedium),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: onDismiss,
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        ],
      ),
    ).animate().fadeIn(duration: Motion.normal).slideY(begin: -0.1);
  }
}

/// "Notifications are off, so no alert when time is up." · Allow
class _SilentHint extends StatelessWidget {
  const _SilentHint({required this.onAllow});

  final VoidCallback onAllow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppCard(
      color: scheme.errorContainer.withValues(alpha: 0.5),
      padding: const EdgeInsets.fromLTRB(
        Space.md,
        Space.xs,
        Space.xs,
        Space.xs,
      ),
      child: Row(
        children: [
          Icon(
            Icons.notifications_off_rounded,
            size: 20,
            color: scheme.onErrorContainer,
          ),
          const Gap(Space.sm),
          Expanded(
            child: Text(
              l10n.silentSessionHint,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onErrorContainer,
              ),
            ),
          ),
          TextButton(onPressed: onAllow, child: Text(l10n.allowNotifications)),
        ],
      ),
    ).animate().fadeIn(duration: Motion.normal);
  }
}
