import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/timer.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';

enum AlertKind { focusDone, breakDone }

/// Fixed ids: there is never more than one of each pending.
const kFocusDoneId = 520001;
const kBreakDoneId = 520002;

int alertId(AlertKind kind) => switch (kind) {
  AlertKind.focusDone => kFocusDoneId,
  AlertKind.breakDone => kBreakDoneId,
};

@immutable
class PlannedAlert {
  const PlannedAlert(this.kind, this.at, {this.breakPhase, this.breakStarts});

  final AlertKind kind;
  final DateTime at;

  /// For [AlertKind.focusDone]: the break that comes next and whether it
  /// starts by itself.
  final Phase? breakPhase;
  final bool? breakStarts;

  @override
  bool operator ==(Object other) =>
      other is PlannedAlert &&
      other.kind == kind &&
      other.at == at &&
      other.breakPhase == breakPhase &&
      other.breakStarts == breakStarts;

  @override
  int get hashCode => Object.hash(kind, at, breakPhase, breakStarts);

  @override
  String toString() => 'PlannedAlert(${kind.name}, $at, $breakPhase)';
}

/// What should be pending right now (pure, unit tested):
/// * a running focus session → "focus done" at its end, and — when breaks
///   start by themselves — "break over" when that break will end;
/// * a running break → "break over" at its end;
/// * paused, idle or alerts off → nothing.
///
/// Recomputed on every start, pause, resume, skip and stop, so a pause
/// cancels the alert and a resume schedules it for the new end.
List<PlannedAlert> planAlerts({
  required TimerState state,
  required TimerSettings settings,
  required DateTime now,
  bool enabled = true,
}) {
  final end = state.endsAt;
  if (!enabled || end == null || !end.isAfter(now)) return const [];
  if (state.phase.isBreak) return [PlannedAlert(AlertKind.breakDone, end)];
  final next = breakAfter(
    state.cycleOn(state.startedAt!) + 1,
    settings.longBreakEvery,
  );
  return [
    PlannedAlert(
      AlertKind.focusDone,
      end,
      breakPhase: next,
      breakStarts: settings.autoStartBreaks,
    ),
    if (settings.autoStartBreaks)
      PlannedAlert(AlertKind.breakDone, end.add(settings.lengthOf(next))),
  ];
}

/// Keeps the scheduled alerts in sync with the timer, the settings, the
/// language and restores. Runs right after every change (one at a time), so
/// a pause cancels the alert before the app can be closed.
final focusAlertSyncProvider = Provider<void>((ref) {
  var running = false;
  var again = false;
  Future<void> run() async {
    if (running) {
      again = true;
      return;
    }
    running = true;
    try {
      do {
        again = false;
        await _sync(ref);
      } while (again && ref.mounted);
    } finally {
      running = false;
    }
  }

  void schedule() => unawaited(run());
  ref.listen(timerProvider, (_, _) => schedule());
  ref.listen(timerSettingsProvider, (_, _) => schedule());
  ref.listen(profileProvider.select((p) => p.alerts), (_, _) => schedule());
  ref.listen(
    profileProvider.select((p) => p.dailyGoal),
    (_, _) => schedule(),
  );
  ref.listen(
    settingsProvider.select((s) => s.localeCode),
    (_, _) => schedule(),
  );
  ref.listen(dataRestoredProvider, (_, _) => schedule());
  schedule();
});

Future<void> _sync(Ref ref) async {
  if (!ref.mounted) return;
  final notifications = ref.read(notificationServiceProvider);
  final state = ref.read(timerProvider);
  final settings = ref.read(timerSettingsProvider);
  final profile = ref.read(profileProvider);
  final plan = planAlerts(
    state: state,
    settings: settings,
    now: ref.read(clockProvider)(),
    enabled: profile.alerts,
  );
  final code =
      ref.read(settingsProvider).localeCode ??
      WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  final l10n = lookupAppLocalizations(
    AppLocalizations.supportedLocales.firstWhere(
      (l) => l.languageCode == code,
      orElse: () => const Locale('en'),
    ),
  );
  // Sessions done today once this one finishes.
  final done = (ref.read(todayFocusProvider)?.completed ?? 0) + 1;
  for (final kind in AlertKind.values) {
    await notifications.cancel(alertId(kind));
  }
  for (final a in plan) {
    final (title, body) = switch (a.kind) {
      AlertKind.focusDone => (
        done == profile.dailyGoal
            ? l10n.alertGoalTitle
            : l10n.alertFocusDoneTitle,
        _focusBody(l10n, a, settings, done, profile.dailyGoal),
      ),
      AlertKind.breakDone => (l10n.alertBreakDoneTitle, l10n.alertBreakDoneBody),
    };
    await notifications.scheduleOnce(
      id: alertId(a.kind),
      at: a.at,
      title: title,
      body: body,
    );
  }
}

String _focusBody(
  AppLocalizations l10n,
  PlannedAlert a,
  TimerSettings settings,
  int done,
  int goal,
) {
  final phase = a.breakPhase ?? Phase.shortBreak;
  final minutes = settings.lengthOf(phase).inMinutes;
  final progress = done > goal
      ? l10n.alertSessionsToday(done)
      : l10n.alertProgress(done, goal);
  final next = phase == Phase.longBreak
      ? (a.breakStarts == true
            ? l10n.alertLongBreakStarted(minutes)
            : l10n.alertLongBreakNext(minutes))
      : (a.breakStarts == true
            ? l10n.alertBreakStarted(minutes)
            : l10n.alertBreakNext(minutes));
  return '$progress $next';
}
