import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/timer.dart';
import '../l10n/gen/app_localizations.dart';
import '../services/focus_alerts.dart';
import '../state/providers.dart';
import 'widgets.dart';

/// Tabs, the banner, and the reactions to the timer wherever you are:
/// a note at the top when a phase ends (a toast at the bottom covered the
/// timer's buttons), confetti when the daily goal is reached, an
/// interstitial (if the ad policy allows) when a break begins.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  final _confetti = ConfettiController();

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  void _onUpdate(TimerUpdate update) {
    if (update.isEmpty || !mounted) return;
    final l10n = AppLocalizations.of(context);
    final live = update.ended.any((e) => e.live);
    if (update.goalReached) {
      _confetti.burst();
      Haptics.success();
      showConfirmation(context, l10n.goalReachedToast);
      // The happy moment: the only place that asks for a store rating.
      if (live) {
        final review = ref.read(reviewServiceProvider);
        unawaited(
          Future<void>.delayed(const Duration(milliseconds: 1500)).then(
            (_) => review.maybeRequestReview(trigger: 'daily_goal'),
          ),
        );
      }
    } else if (live) {
      final last = update.ended.last;
      final state = update.state;
      if (last.completed && last.phase == Phase.focus) {
        Haptics.success();
        showConfirmation(
          context,
          state.isRunning && state.phase.isBreak
              ? l10n.focusDoneBreakToast(state.planned.inMinutes)
              : l10n.focusDoneToast,
        );
      } else if (last.completed) {
        Haptics.medium();
        showConfirmation(
          context,
          state.isRunning ? l10n.backToFocusToast : l10n.breakOverToast,
        );
      }
    }
    // A break that begins after a full focus session is a natural pause:
    // an interstitial may show (never while focusing, never for premium).
    if (update.breakStartedLive) {
      unawaited(ref.read(adsServiceProvider).onAction('break_start'));
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(timerTickerProvider);
    ref.watch(focusAlertSyncProvider);
    ref.listen(timerEventsProvider, (_, next) {
      if (next != null) _onUpdate(next);
    });
    final l10n = AppLocalizations.of(context);
    final shell = widget.shell;
    return Scaffold(
      body: ConfettiOverlay(controller: _confetti, child: shell),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BannerAdSlot(placement: 'home'),
          // Tab labels grow with the text size only so far: past that
          // "Statistik" broke over two lines and out of the bar.
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.1,
            child: NavigationBar(
              selectedIndex: shell.currentIndex,
              onDestinationSelected: (i) {
                Haptics.selection();
                shell.goBranch(i, initialLocation: i == shell.currentIndex);
              },
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.timer_outlined),
                  selectedIcon: const Icon(Icons.timer_rounded),
                  label: l10n.navTimer,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.history_rounded),
                  selectedIcon: const Icon(Icons.history_toggle_off_rounded),
                  label: l10n.navHistory,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.insights_outlined),
                  selectedIcon: const Icon(Icons.insights_rounded),
                  label: l10n.navStats,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.settings_outlined),
                  selectedIcon: const Icon(Icons.settings_rounded),
                  label: l10n.navSettings,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
