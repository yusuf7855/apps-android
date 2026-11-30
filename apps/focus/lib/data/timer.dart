import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';

import 'models.dart';

/// The three kinds of phase in the Pomodoro rhythm.
enum Phase {
  focus,
  shortBreak,
  longBreak;

  bool get isBreak => this != focus;
}

/// A phase ending this recently was seen happen (the app was open); older
/// ends happened while you were away.
const kLiveWindow = Duration(seconds: 5);

/// What the timer engine needs from the profile: lengths (custom ones only
/// with premium) and the auto-start options.
@immutable
class TimerSettings {
  const TimerSettings({
    this.focus = const Duration(minutes: kDefaultFocusMinutes),
    this.shortBreak = const Duration(minutes: kDefaultShortBreakMinutes),
    this.longBreak = const Duration(minutes: kDefaultLongBreakMinutes),
    this.longBreakEvery = kLongBreakEvery,
    this.autoStartBreaks = true,
    this.autoStartFocus = false,
  });

  factory TimerSettings.of(FocusProfile p, {required bool customDurations}) =>
      TimerSettings(
        focus: Duration(
          minutes: customDurations ? p.focusMinutes : kDefaultFocusMinutes,
        ),
        shortBreak: Duration(
          minutes: customDurations
              ? p.shortBreakMinutes
              : kDefaultShortBreakMinutes,
        ),
        longBreak: Duration(
          minutes: customDurations
              ? p.longBreakMinutes
              : kDefaultLongBreakMinutes,
        ),
        autoStartBreaks: p.autoStartBreaks,
        autoStartFocus: p.autoStartFocus,
      );

  final Duration focus;
  final Duration shortBreak;
  final Duration longBreak;
  final int longBreakEvery;
  final bool autoStartBreaks;
  final bool autoStartFocus;

  Duration lengthOf(Phase phase) => switch (phase) {
    Phase.focus => focus,
    Phase.shortBreak => shortBreak,
    Phase.longBreak => longBreak,
  };

  @override
  bool operator ==(Object other) =>
      other is TimerSettings &&
      other.focus == focus &&
      other.shortBreak == shortBreak &&
      other.longBreak == longBreak &&
      other.longBreakEvery == longBreakEvery &&
      other.autoStartBreaks == autoStartBreaks &&
      other.autoStartFocus == autoStartFocus;

  @override
  int get hashCode => Object.hash(
    focus,
    shortBreak,
    longBreak,
    longBreakEvery,
    autoStartBreaks,
    autoStartFocus,
  );
}

/// The timer, as stored (device-local, survives the app being killed).
///
/// Only absolute instants are kept — when the phase started, its planned
/// length, when it was paused and how long earlier pauses lasted — never a
/// tick count, so the remaining time is right after the app was in the
/// background, killed or the phone restarted:
///
///     endsAt = startedAt + paused + planned
///
/// Idle: [startedAt] is null and [phase] is the phase that comes next.
@immutable
class TimerState {
  const TimerState({
    this.phase = Phase.focus,
    this.startedAt,
    this.planned = Duration.zero,
    this.pausedAt,
    this.paused = Duration.zero,
    this.cycle = 0,
    this.cycleDay,
    this.labelId,
  });

  final Phase phase;

  /// When the running or paused phase started; null when idle.
  final DateTime? startedAt;

  /// The phase's length, fixed when it started.
  final Duration planned;

  /// Set while paused.
  final DateTime? pausedAt;

  /// Pause time before [pausedAt] (earlier pauses).
  final Duration paused;

  /// Completed focus sessions since the last long break (on [cycleDay]).
  final int cycle;

  /// The day key [cycle] belongs to: a new day starts a new set.
  final String? cycleDay;

  /// Label for focus sessions (stays selected for the next ones).
  final String? labelId;

  bool get isIdle => startedAt == null;
  bool get isPaused => startedAt != null && pausedAt != null;
  bool get isRunning => startedAt != null && pausedAt == null;
  bool get isFocusActive => !isIdle && phase == Phase.focus;

  /// When the running phase ends; null while idle or paused.
  DateTime? get endsAt => isRunning ? startedAt!.add(paused + planned) : null;

  /// Time spent in the phase (pauses excluded), 0 … [planned].
  Duration elapsed(DateTime now) {
    final start = startedAt;
    if (start == null) return Duration.zero;
    final d = (pausedAt ?? now).difference(start) - paused;
    if (d.isNegative) return Duration.zero;
    return d > planned ? planned : d;
  }

  Duration remaining(DateTime now) => planned - elapsed(now);

  /// Share of the phase still to go, 1 → 0.
  double remainingFraction(DateTime now) => planned.inMilliseconds == 0
      ? 1
      : remaining(now).inMilliseconds / planned.inMilliseconds;

  /// Whether the running phase has reached its end at [now].
  bool isDue(DateTime now) {
    final end = endsAt;
    return end != null && !now.isBefore(end);
  }

  /// The completed focus sessions in the current set, as of [day] (a new
  /// day starts from zero).
  int cycleOn(DateTime day) => cycleDay == Dates.dayKey(day) ? cycle : 0;

  TimerState copyWith({
    Phase? phase,
    DateTime? Function()? startedAt,
    Duration? planned,
    DateTime? Function()? pausedAt,
    Duration? paused,
    int? cycle,
    String? Function()? cycleDay,
    String? Function()? labelId,
  }) => TimerState(
    phase: phase ?? this.phase,
    startedAt: startedAt == null ? this.startedAt : startedAt(),
    planned: planned ?? this.planned,
    pausedAt: pausedAt == null ? this.pausedAt : pausedAt(),
    paused: paused ?? this.paused,
    cycle: cycle ?? this.cycle,
    cycleDay: cycleDay == null ? this.cycleDay : cycleDay(),
    labelId: labelId == null ? this.labelId : labelId(),
  );

  /// Idle, ready for [next] (keeps the set and the label).
  TimerState idle(Phase next) => TimerState(
    phase: next,
    cycle: cycle,
    cycleDay: cycleDay,
    labelId: labelId,
  );

  Map<String, Object?> toMap() => {
    'phase': phase.name,
    'startedAt': startedAt?.millisecondsSinceEpoch,
    'planned': planned.inMilliseconds,
    'pausedAt': pausedAt?.millisecondsSinceEpoch,
    'paused': paused.inMilliseconds,
    'cycle': cycle,
    'cycleDay': cycleDay,
    'label': labelId,
  };

  static TimerState fromMap(Map<String, Object?>? m) {
    if (m == null) return const TimerState();
    DateTime? time(Object? v) => v is num
        ? DateTime.fromMillisecondsSinceEpoch(v.toInt())
        : null;
    Duration span(Object? v) =>
        Duration(milliseconds: v is num && v > 0 ? v.toInt() : 0);
    final started = time(m['startedAt']);
    final planned = span(m['planned']);
    // A broken record (no length) is reset rather than kept running.
    final valid = started != null && planned > Duration.zero;
    return TimerState(
      phase: Phase.values.asNameMap()[m['phase']] ?? Phase.focus,
      startedAt: valid ? started : null,
      planned: valid ? planned : Duration.zero,
      pausedAt: valid ? time(m['pausedAt']) : null,
      paused: valid ? span(m['paused']) : Duration.zero,
      cycle: ((m['cycle'] as num?)?.toInt() ?? 0).clamp(0, 99),
      cycleDay: m['cycleDay'] as String?,
      labelId: m['label'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is TimerState &&
      other.phase == phase &&
      other.startedAt == startedAt &&
      other.planned == planned &&
      other.pausedAt == pausedAt &&
      other.paused == paused &&
      other.cycle == cycle &&
      other.cycleDay == cycleDay &&
      other.labelId == labelId;

  @override
  int get hashCode => Object.hash(
    phase,
    startedAt,
    planned,
    pausedAt,
    paused,
    cycle,
    cycleDay,
    labelId,
  );

  @override
  String toString() =>
      'TimerState(${phase.name}, started $startedAt, $planned, '
      'paused at $pausedAt (+$paused), cycle $cycle@$cycleDay, $labelId)';
}

/// How a phase ended.
enum EndReason { completed, skipped, stopped }

/// A phase that ended: what the app logs and tells you about.
@immutable
class PhaseEnd {
  const PhaseEnd({
    required this.phase,
    required this.start,
    required this.end,
    required this.focused,
    required this.reason,
    this.labelId,
    this.live = true,
  });

  final Phase phase;
  final DateTime start;

  /// The planned end for a completed phase (also when the app was closed),
  /// else when you skipped or stopped it.
  final DateTime end;

  /// Time in the phase, pauses excluded.
  final Duration focused;
  final EndReason reason;
  final String? labelId;

  /// Seen happen (within [kLiveWindow]); false: while you were away.
  final bool live;

  bool get completed => reason == EndReason.completed;

  /// The focus session to log, if any: completed ones always, ones ended
  /// early once they reach [kMinLoggedSeconds].
  FocusSession? toSession(String id) {
    if (phase != Phase.focus) return null;
    if (!completed && focused.inSeconds < kMinLoggedSeconds) return null;
    return FocusSession(
      id: id,
      start: start,
      end: end,
      seconds: focused.inSeconds,
      labelId: labelId,
      completed: completed,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PhaseEnd &&
      other.phase == phase &&
      other.start == start &&
      other.end == end &&
      other.focused == focused &&
      other.reason == reason &&
      other.labelId == labelId &&
      other.live == live;

  @override
  int get hashCode =>
      Object.hash(phase, start, end, focused, reason, labelId, live);

  @override
  String toString() =>
      'PhaseEnd(${phase.name} ${reason.name}, $start → $end, $focused'
      '${live ? '' : ', away'})';
}

/// The result of a timer step: the new state and the phases that ended
/// (oldest first).
typedef TimerStep = ({TimerState state, List<PhaseEnd> ended});

/// The phase after a focus session: a long break once [cycle] completed
/// sessions reach [every], else a short one.
Phase breakAfter(int cycle, int every) =>
    cycle >= every ? Phase.longBreak : Phase.shortBreak;

/// Starts [s]'s phase at [now] (idle only). A focus session on a new day
/// starts a new set.
TimerState startPhase(TimerState s, TimerSettings settings, DateTime now) {
  if (!s.isIdle) return s;
  return _run(s, s.phase, settings, now);
}

TimerState _run(
  TimerState s,
  Phase phase,
  TimerSettings settings,
  DateTime at,
) {
  var cycle = s.cycleOn(at);
  if (phase == Phase.focus && cycle >= settings.longBreakEvery) cycle = 0;
  return TimerState(
    phase: phase,
    startedAt: at,
    planned: settings.lengthOf(phase),
    cycle: cycle,
    cycleDay: Dates.dayKey(at),
    labelId: s.labelId,
  );
}

TimerState pausePhase(TimerState s, DateTime now) =>
    s.isRunning ? s.copyWith(pausedAt: () => now) : s;

TimerState resumePhase(TimerState s, DateTime now) {
  final at = s.pausedAt;
  if (!s.isPaused || at == null) return s;
  final pause = now.difference(at);
  return s.copyWith(
    pausedAt: () => null,
    paused: s.paused + (pause.isNegative ? Duration.zero : pause),
  );
}

/// Ends the current phase at [end] and moves to the next one, starting it
/// at [nextAt] (default: [end]) when its auto-start applies. A focus
/// session only starts by itself when [present] (someone is there to
/// focus).
TimerStep _finish(
  TimerState s,
  TimerSettings settings,
  DateTime end,
  EndReason reason, {
  required bool live,
  required bool present,
  DateTime? nextAt,
}) {
  final finished = PhaseEnd(
    phase: s.phase,
    start: s.startedAt!,
    end: end,
    focused: s.elapsed(end),
    reason: reason,
    labelId: s.phase == Phase.focus ? s.labelId : null,
    live: live,
  );
  var cycle = s.cycleOn(s.startedAt!);
  final Phase next;
  if (s.phase == Phase.focus) {
    if (reason == EndReason.completed) cycle++;
    next = breakAfter(cycle, settings.longBreakEvery);
  } else {
    if (s.phase == Phase.longBreak) cycle = 0;
    next = Phase.focus;
  }
  final base = TimerState(
    phase: next,
    cycle: cycle,
    cycleDay: Dates.dayKey(s.startedAt!),
    labelId: s.labelId,
  );
  final auto = next.isBreak
      ? settings.autoStartBreaks
      : settings.autoStartFocus && present;
  return (
    state: auto ? _run(base, next, settings, nextAt ?? end) : base,
    ended: [finished],
  );
}

/// Brings the timer up to [now]: every phase that has run out is completed
/// at its planned end (also when that was long ago, while the app was
/// closed), and auto-started phases continue from there. A focus session
/// is only auto-started when its start moment is within [kLiveWindow] of
/// [now] (seen live), so nothing logs focus time while you are away and the
/// catch-up never runs more than a focus and a break.
TimerStep advance(TimerState s, TimerSettings settings, DateTime now) {
  var state = s;
  final ended = <PhaseEnd>[];
  while (state.isDue(now)) {
    final end = state.endsAt!;
    final live = now.difference(end) <= kLiveWindow;
    final step = _finish(
      state,
      settings,
      end,
      EndReason.completed,
      live: live,
      present: live,
    );
    ended.addAll(step.ended);
    state = step.state;
  }
  return (state: state, ended: ended);
}

/// "Skip": ends the running or paused phase now (a focus session ended
/// early is logged as such) and moves to the next one; idle, it just moves
/// on to the next phase.
TimerStep skipPhase(TimerState s, TimerSettings settings, DateTime now) {
  final caught = advance(s, settings, now);
  if (caught.ended.isNotEmpty) return caught;
  if (s.isIdle) {
    final next = s.phase == Phase.focus
        ? breakAfter(s.cycleOn(now), settings.longBreakEvery)
        : Phase.focus;
    final cycle = s.phase == Phase.longBreak ? 0 : s.cycle;
    return (state: s.idle(next).copyWith(cycle: cycle), ended: const []);
  }
  // A paused phase ended when it was paused; the next one starts now.
  return _finish(
    s,
    settings,
    s.pausedAt ?? now,
    EndReason.skipped,
    live: true,
    present: true,
    nextAt: now,
  );
}

/// "Stop": ends the running or paused phase now (a focus session ended
/// early is logged as such) and goes idle, ready for the next focus.
TimerStep stopPhase(TimerState s, TimerSettings settings, DateTime now) {
  final caught = advance(s, settings, now);
  if (caught.ended.isNotEmpty || s.isIdle) return caught;
  final step = _finish(
    s,
    settings,
    s.pausedAt ?? now,
    EndReason.stopped,
    live: true,
    present: true,
  );
  final after = step.state;
  final cycle = s.phase == Phase.longBreak ? 0 : after.cycle;
  return (
    state: after.idle(Phase.focus).copyWith(cycle: cycle),
    ended: step.ended,
  );
}
