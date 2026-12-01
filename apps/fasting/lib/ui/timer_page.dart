import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../services/notification_access.dart';
import '../state/providers.dart';
import 'edit_fast_sheet.dart';
import 'format.dart';
import 'plan_sheet.dart';
import 'stages.dart';
import 'widgets.dart';

class TimerPage extends ConsumerStatefulWidget {
  const TimerPage({super.key});

  @override
  ConsumerState<TimerPage> createState() => _TimerPageState();
}

class _TimerPageState extends ConsumerState<TimerPage> {
  final _confetti = ConfettiController();
  final _clock = ValueNotifier<DateTime>(DateTime.now());
  Timer? _ticker;
  bool _busy = false;

  /// Id of the running fast last seen *before* its goal; reaching the goal
  /// while the screen is open celebrates once (not when reopening the app
  /// after the goal already passed).
  String? _armedFor;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _clock.dispose();
    _confetti.dispose();
    super.dispose();
  }

  void _tick() {
    if (!mounted) return;
    final now = DateTime.now();
    _clock.value = now;
    final fast = ref.read(runningFastProvider);
    if (fast == null) {
      _armedFor = null;
    } else if (!fast.reachedGoal(now)) {
      _armedFor = fast.id;
    } else if (_armedFor == fast.id) {
      _armedFor = null;
      _celebrateGoal(fast);
    }
  }

  void _celebrateGoal(Fast fast) {
    final l10n = AppLocalizations.of(context);
    final review = ref.read(reviewServiceProvider);
    _confetti.burst();
    Haptics.success();
    showToast(
      context,
      l10n.goalReachedToast(formatDuration(l10n, fast.target)),
    );
    ref.track('fast_goal_reached', {'plan': fast.plan});
    // The happy moment: the only place that asks for a store rating.
    unawaited(
      Future<void>.delayed(const Duration(milliseconds: 1800))
          .then((_) => review.maybeRequestReview(trigger: 'fast_goal')),
    );
  }

  Future<void> _start() async {
    if (_busy) return;
    setState(() => _busy = true);
    final l10n = AppLocalizations.of(context);
    final plan = ref.read(activePlanProvider);
    final profile = ref.read(currentProfileProvider);
    final notifications = ref.read(notificationServiceProvider);
    final repo = ref.read(fastingRepositoryProvider);
    ref.track('fast_start', {'plan': plan.id});
    final fast = await repo.start(plan);
    _armedFor = fast.id;
    Haptics.medium();
    // The goal alert needs notifications: ask now, and if they stay off,
    // say so instead of promising an alert that cannot come.
    var alerts = true;
    if (profile.notifyComplete || profile.notifyHalfway) {
      alerts =
          await notifications.areEnabled() ||
          await notifications.requestPermission();
      unawaited(ref.read(notificationsAllowedProvider.notifier).refresh());
    }
    if (!mounted) return;
    setState(() => _busy = false);
    final goal = formatWhen(context, fast.targetEnd, DateTime.now());
    showToast(
      context,
      alerts ? l10n.fastStartedToast(goal) : l10n.fastStartedNoAlerts(goal),
    );
  }

  Future<void> _end(Fast fast) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    final elapsed = fast.elapsed(now);
    final completed = fast.reachedGoal(now);
    if (!completed) {
      final ok = await showConfirmDialog(
        context,
        title: l10n.endEarlyTitle,
        message: l10n.endEarlyBody(
          formatDuration(l10n, elapsed),
          formatDuration(l10n, fast.target),
        ),
        confirmLabel: l10n.endFast,
      );
      if (!ok || !mounted) return;
    }
    setState(() => _busy = true);
    final repo = ref.read(fastingRepositoryProvider);
    final ads = ref.read(adsServiceProvider);
    final review = ref.read(reviewServiceProvider);
    ref.track('fast_end', {
      'completed': completed,
      'hours': (elapsed.inMinutes / 6).round() / 10,
    });
    await repo.end(fast, at: now);
    if (!mounted) return;
    setState(() => _busy = false);
    final duration = formatDuration(l10n, elapsed);
    if (completed) {
      _confetti.burst();
      Haptics.success();
      showToast(context, l10n.fastCompleteToast(duration));
      // Let the confetti play; then either the rating prompt (happy
      // moment) or, if that is not shown, the natural-break interstitial.
      unawaited(
        Future<void>.delayed(const Duration(milliseconds: 2600)).then((
          _,
        ) async {
          final asked = await review.maybeRequestReview(trigger: 'fast_end');
          if (!asked) await ads.onAction('fast_end');
        }),
      );
    } else {
      Haptics.light();
      showToast(context, l10n.fastEndedToast(duration));
      await ads.onAction('fast_end');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final running = ref.watch(runningFastProvider);
    final last = ref.watch(lastFastProvider);
    final plan = ref.watch(activePlanProvider);
    final streak = ref.watch(streakProvider);
    final today = ref.watch(todayProvider);
    final title = running != null
        ? l10n.titleFasting
        : last != null
        ? l10n.titleEating
        : l10n.titleReady;

    return ConfettiOverlay(
      controller: _confetti,
      child: AppPage(
        overline: DateFormat.MMMMEEEEd(locale).format(today),
        title: title,
        actions: [PlanChip(plan: plan, onTap: () => pickPlan(context, ref))],
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: Space.page),
            sliver: SliverList.list(
              children: [
                const Gap(Space.md),
                ValueListenableBuilder<DateTime>(
                  valueListenable: _clock,
                  builder: (context, now, _) => AnimatedSwitcher(
                    duration: Motion.slow,
                    switchInCurve: Motion.standard,
                    child: running != null
                        ? _FastingHero(
                            key: const ValueKey('fasting'),
                            fast: running,
                            now: now,
                            onEditStart: () => editFast(context, ref, running),
                          )
                        : _EatingHero(
                            key: const ValueKey('eating'),
                            last: last,
                            plan: plan,
                            streak: streak,
                            now: now,
                            onPlan: () => pickPlan(context, ref),
                          ),
                  ),
                ).animate().fadeIn(duration: Motion.slow).scaleXY(begin: 0.96),
                const Gap(Space.lg),
                ValueListenableBuilder<DateTime>(
                  valueListenable: _clock,
                  builder: (context, now, _) =>
                      _MainButton(
                            running: running,
                            reached: running?.reachedGoal(now) ?? false,
                            busy: _busy,
                            onStart: _start,
                            onEnd: () => _end(running!),
                          )
                          .animate()
                          .fadeIn(delay: 120.ms, duration: Motion.slow)
                          .slideY(begin: 0.2),
                ),
                if (running != null)
                  Center(
                    child: TextButton.icon(
                      onPressed: () => editFast(context, ref, running),
                      icon: const Icon(Icons.edit_calendar_rounded, size: 18),
                      label: Text(l10n.editStart),
                    ),
                  ),
                SectionHeader(l10n.stagesTitle),
                ValueListenableBuilder<DateTime>(
                  valueListenable: _clock,
                  builder: (context, now, _) =>
                      StagesTimeline(elapsed: running?.elapsed(now)),
                ),
                const Gap(Space.sm),
                const DisclaimerCard(),
                if (running == null && last == null) ...[
                  const Gap(Space.md),
                  Text(
                    planSummary(l10n, plan),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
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

class _MainButton extends StatelessWidget {
  const _MainButton({
    required this.running,
    required this.reached,
    required this.busy,
    required this.onStart,
    required this.onEnd,
  });

  final Fast? running;
  final bool reached;
  final bool busy;
  final VoidCallback onStart;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (running == null) {
      return GradientButton(
        label: l10n.startFast,
        icon: Icons.play_arrow_rounded,
        loading: busy,
        onPressed: onStart,
      );
    }
    if (reached) {
      return GradientButton(
        label: l10n.endFast,
        icon: Icons.check_rounded,
        loading: busy,
        onPressed: onEnd,
      );
    }
    // Before the goal, ending is the quieter action.
    return SizedBox(
      height: 58,
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: busy ? null : onEnd,
        style: OutlinedButton.styleFrom(
          shape: const StadiumBorder(),
          textStyle: Theme.of(context).textTheme.titleMedium,
        ),
        icon: const Icon(Icons.stop_rounded),
        label: Text(l10n.endFast),
      ),
    );
  }
}

class _FastingHero extends StatelessWidget {
  const _FastingHero({
    super.key,
    required this.fast,
    required this.now,
    required this.onEditStart,
  });

  final Fast fast;
  final DateTime now;
  final VoidCallback onEditStart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final elapsed = fast.elapsed(now);
    final progress = fast.progress(now);
    final reached = progress >= 1;
    final remaining = fast.target - elapsed;
    return Column(
      children: [
        HeroRing(
          progress: progress,
          colors: BrandTheme.of(context).gradient,
          breathing: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.elapsed,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              ClockText(formatClock(elapsed)),
              AnimatedSwitcher(
                duration: Motion.normal,
                child: Text(
                  reached
                      ? l10n.goalReached
                      : l10n.percentOfGoal(formatPercent(context, progress)),
                  key: ValueKey(reached),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              const Gap(Space.xs),
              StagePill(stage: FastingStage.at(elapsed)),
            ],
          ),
        ),
        const Gap(Space.lg),
        Row(
          children: [
            Expanded(
              child: InfoTile(
                label: l10n.started,
                value: formatWhen(context, fast.start, now),
                icon: Icons.edit_rounded,
                onTap: onEditStart,
              ),
            ),
            const Gap(Space.xs),
            Expanded(
              child: InfoTile(
                label: l10n.goal,
                value: formatWhen(context, fast.targetEnd, now),
              ),
            ),
            const Gap(Space.xs),
            Expanded(
              child: InfoTile(
                label: reached ? l10n.extra : l10n.left,
                value: reached
                    ? '+${formatDuration(l10n, -remaining)}'
                    : formatDuration(l10n, remaining),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _EatingHero extends StatelessWidget {
  const _EatingHero({
    super.key,
    required this.last,
    required this.plan,
    required this.streak,
    required this.now,
    required this.onPlan,
  });

  final Fast? last;
  final FastingPlan plan;
  final int streak;
  final DateTime now;
  final VoidCallback onPlan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final next = nextFastStart(last, plan);
    final window = plan.eatingWindow;
    final label = theme.textTheme.labelLarge?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final accent = theme.textTheme.labelLarge?.copyWith(
      color: theme.colorScheme.primary,
    );

    var progress = 0.0;
    final List<Widget> center;
    if (next == null || window == null) {
      // First launch, or a 24 h+ plan without a daily rhythm.
      center = [
        Text(l10n.yourPlan, style: label),
        ClockText(plan.label),
        Text(
          last == null ? planSummary(l10n, plan) : l10n.readyWhenYouAre,
          textAlign: TextAlign.center,
          style: accent,
        ),
      ];
    } else if (now.isBefore(next)) {
      progress = now.difference(last!.end!).inSeconds / window.inSeconds;
      center = [
        Text(l10n.eatingWindow, style: label),
        ClockText(formatClock(next.difference(now))),
        Text(
          l10n.nextFastAt(formatWhen(context, next, now)),
          textAlign: TextAlign.center,
          style: accent,
        ),
      ];
    } else {
      progress = 1;
      center = [
        Text(l10n.eatingWindow, style: label),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            l10n.timeToFast,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Text(l10n.readyWhenYouAre, textAlign: TextAlign.center, style: accent),
      ];
    }

    return Column(
      children: [
        HeroRing(
          progress: progress,
          colors: kEatingGradient,
          child: Column(mainAxisSize: MainAxisSize.min, children: center),
        ),
        const Gap(Space.lg),
        Row(
          children: [
            Expanded(
              child: InfoTile(
                label: l10n.plan,
                value: plan.label,
                icon: Icons.swap_horiz_rounded,
                onTap: onPlan,
              ),
            ),
            const Gap(Space.xs),
            Expanded(
              child: InfoTile(
                label: l10n.eating,
                value: window == null ? '–' : l10n.hoursShort(window.inHours),
              ),
            ),
            const Gap(Space.xs),
            Expanded(
              child: InfoTile(
                label: l10n.streak,
                value: '🔥 ${l10n.days(streak)}',
              ),
            ),
          ],
        ),
      ],
    );
  }
}
