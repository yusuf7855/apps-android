import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:focus_app/data/models.dart';
import 'package:focus_app/data/timer.dart';

const _settings = TimerSettings(); // 25 / 5 / 15, breaks start by themselves
const _manual = TimerSettings(autoStartBreaks: false);
const _flow = TimerSettings(autoStartFocus: true);

/// The zone the tests run in: DST checks with concrete wall-clock numbers
/// only make sense in a zone with clock changes. Run them with
///   TZ=Europe/Berlin flutter test test/timer_test.dart
///   TZ=America/New_York flutter test test/timer_test.dart
final _winterZone = DateTime(2026, 1, 15).timeZoneName;
final _inEurope = _winterZone == 'CET';
final _inUs = _winterZone == 'EST';

Duration _min(int m) => Duration(minutes: m);

/// Runs [s] to the end of its phase and ten seconds past it (seen live).
TimerStep _finishLive(TimerState s, [TimerSettings settings = _settings]) =>
    advance(s, settings, s.endsAt!.add(const Duration(seconds: 2)));

void main() {
  group('phases', () {
    test('a long break after every fourth focus session', () {
      var now = DateTime(2026, 11, 30, 9);
      var s = startPhase(const TimerState(), _settings, now);
      final phases = <Phase>[s.phase];
      final ended = <PhaseEnd>[];
      for (var i = 0; i < 11; i++) {
        now = s.endsAt!.add(const Duration(seconds: 2));
        final step = advance(s, _settings, now);
        ended.addAll(step.ended);
        s = step.state;
        // Focus sessions don't start by themselves (by default).
        if (s.isIdle) s = startPhase(s, _settings, now);
        phases.add(s.phase);
      }
      expect(phases, [
        Phase.focus, Phase.shortBreak, //
        Phase.focus, Phase.shortBreak,
        Phase.focus, Phase.shortBreak,
        Phase.focus, Phase.longBreak,
        Phase.focus, Phase.shortBreak,
        Phase.focus, Phase.shortBreak,
      ]);
      expect(ended.every((e) => e.completed && e.live), isTrue);
      expect(s.cycle, 2);
    });

    test('the set counts completed sessions only, and resets each day', () {
      final t0 = DateTime(2026, 11, 30, 9);
      var s = startPhase(const TimerState(), _manual, t0);
      expect(s.cycle, 0);
      s = _finishLive(s, _manual).state;
      expect((s.phase, s.isIdle, s.cycle), (Phase.shortBreak, true, 1));
      // Skip the break, then stop a focus session half way: still 1.
      s = skipPhase(s, _manual, t0.add(_min(26))).state;
      expect((s.phase, s.isIdle), (Phase.focus, true));
      s = startPhase(s, _manual, t0.add(_min(27)));
      final stopped = stopPhase(s, _manual, t0.add(_min(40)));
      expect(stopped.state.cycle, 1);
      expect(stopped.state.isIdle, isTrue);
      expect(stopped.ended.single.reason, EndReason.stopped);
      // The next morning a new set begins.
      final tomorrow = startPhase(
        stopped.state,
        _manual,
        DateTime(2026, 12, 1, 8),
      );
      expect(tomorrow.cycle, 0);
      expect(tomorrow.cycleDay, '20261201');
    });

    test('labels stay with the timer and go into the session', () {
      final t0 = DateTime(2026, 11, 30, 9);
      var s = startPhase(
        const TimerState(labelId: 'writing'),
        _settings,
        t0,
      );
      final step = _finishLive(s);
      final session = step.ended.single.toSession('x')!;
      expect(session.labelId, 'writing');
      expect(session.completed, isTrue);
      expect(session.duration, _min(25));
      expect(session.start, t0);
      expect(session.end, t0.add(_min(25)));
      s = step.state;
      expect(s.labelId, 'writing');
      // Breaks carry no label.
      expect(_finishLive(s).ended.single.labelId, isNull);
    });
  });

  group('pause and resume with absolute times', () {
    test('the end moves by the pause', () {
      final t0 = DateTime(2026, 11, 30, 10);
      var s = startPhase(const TimerState(), _settings, t0);
      expect(s.endsAt, DateTime(2026, 11, 30, 10, 25));
      s = pausePhase(s, t0.add(_min(10)));
      expect(s.isPaused, isTrue);
      expect(s.endsAt, isNull);
      // Time stands still while paused, however long.
      expect(s.remaining(t0.add(_min(11))), _min(15));
      expect(s.remaining(t0.add(const Duration(hours: 5))), _min(15));
      expect(s.isDue(t0.add(const Duration(hours: 5))), isFalse);
      s = resumePhase(s, t0.add(_min(15)));
      expect(s.paused, _min(5));
      expect(s.endsAt, DateTime(2026, 11, 30, 10, 30));
      expect(s.remaining(t0.add(_min(20))), _min(10));
      // A second pause adds up.
      s = pausePhase(s, t0.add(_min(20)));
      s = resumePhase(s, t0.add(_min(22)));
      expect(s.paused, _min(7));
      expect(s.endsAt, DateTime(2026, 11, 30, 10, 32));
      final step = advance(s, _settings, DateTime(2026, 11, 30, 10, 32, 1));
      final focus = step.ended.single;
      expect(focus.focused, _min(25));
      expect(focus.end, DateTime(2026, 11, 30, 10, 32));
      // The session spans the pauses but counts the focus only.
      final session = focus.toSession('a')!;
      expect(session.end.difference(session.start), _min(32));
      expect(session.duration, _min(25));
    });

    test('remaining time never goes below zero or above the length', () {
      final t0 = DateTime(2026, 11, 30, 10);
      final s = startPhase(const TimerState(), _settings, t0);
      expect(s.remaining(t0.subtract(_min(3))), _min(25)); // clock moved back
      expect(s.remaining(t0.add(const Duration(hours: 3))), Duration.zero);
      expect(s.remainingFraction(t0.add(_min(5))), closeTo(0.8, 1e-9));
    });

    test('pausing an idle timer or resuming a running one changes nothing', () {
      const idle = TimerState();
      final t0 = DateTime(2026, 11, 30, 10);
      expect(pausePhase(idle, t0), idle);
      final running = startPhase(idle, _settings, t0);
      expect(resumePhase(running, t0.add(_min(3))), running);
      expect(startPhase(running, _settings, t0.add(_min(4))), running);
    });
  });

  group('while the app was away', () {
    final t0 = DateTime(2026, 11, 30, 14);

    test('a focus session finishes at its planned end, not on return', () {
      final s = startPhase(const TimerState(), _manual, t0);
      final back = t0.add(const Duration(hours: 3));
      final step = advance(s, _manual, back);
      final focus = step.ended.single;
      expect(focus.end, t0.add(_min(25)));
      expect(focus.live, isFalse);
      expect(focus.completed, isTrue);
      expect(step.state.isIdle, isTrue);
      expect(step.state.phase, Phase.shortBreak);
    });

    test('the break runs on by itself, a new focus session does not', () {
      final s = startPhase(const TimerState(), _flow, t0);
      // Back during the break: it started when the focus session ended.
      final during = advance(s, _flow, t0.add(_min(27)));
      expect(during.ended.single.phase, Phase.focus);
      expect(during.state.phase, Phase.shortBreak);
      expect(during.state.startedAt, t0.add(_min(25)));
      expect(during.state.remaining(t0.add(_min(27))), _min(3));
      // Back an hour later: focus and break done, the next focus waits.
      final later = advance(s, _flow, t0.add(const Duration(hours: 1)));
      expect(later.ended.map((e) => (e.phase, e.end)), [
        (Phase.focus, t0.add(_min(25))),
        (Phase.shortBreak, t0.add(_min(30))),
      ]);
      expect(later.ended.every((e) => !e.live), isTrue);
      expect(later.state.isIdle, isTrue);
      expect(later.state.phase, Phase.focus);
      // Watching live, the next focus starts exactly when the break ends.
      final live = advance(
        during.state,
        _flow,
        t0.add(const Duration(minutes: 30, seconds: 1)),
      );
      expect(live.ended.single.live, isTrue);
      expect(live.state.isRunning, isTrue);
      expect(live.state.phase, Phase.focus);
      expect(live.state.startedAt, t0.add(_min(30)));
    });

    test('a paused timer is still paused days later', () {
      var s = startPhase(const TimerState(), _settings, t0);
      s = pausePhase(s, t0.add(_min(12)));
      final step = advance(s, _settings, t0.add(const Duration(days: 2)));
      expect(step.ended, isEmpty);
      expect(step.state, s);
      expect(s.remaining(t0.add(const Duration(days: 2))), _min(13));
    });

    test('the stored state survives a restart', () {
      var s = startPhase(const TimerState(labelId: 'code'), _settings, t0);
      s = pausePhase(s, t0.add(_min(4)));
      s = resumePhase(s, t0.add(_min(6)));
      final restored = TimerState.fromMap(
        Map<String, Object?>.from(jsonDecode(jsonEncode(s.toMap())) as Map),
      );
      expect(restored, s);
      expect(restored.endsAt, t0.add(_min(27)));
      expect(TimerState.fromMap(null), const TimerState());
      // A broken record goes idle instead of running forever.
      final broken = TimerState.fromMap({'phase': 'focus', 'startedAt': 5});
      expect(broken.isIdle, isTrue);
    });
  });

  group('skip and stop', () {
    final t0 = DateTime(2026, 11, 30, 9);

    test('skipping a focus session keeps what you did and starts a break', () {
      final s = startPhase(const TimerState(labelId: 'study'), _settings, t0);
      final step = skipPhase(s, _settings, t0.add(_min(18)));
      final ended = step.ended.single;
      expect(ended.reason, EndReason.skipped);
      expect(ended.focused, _min(18));
      final session = ended.toSession('s')!;
      expect(session.completed, isFalse);
      expect(session.duration, _min(18));
      expect(step.state.phase, Phase.shortBreak);
      expect(step.state.startedAt, t0.add(_min(18)));
      expect(step.state.cycle, 0);
    });

    test('skipping a paused session ends it when it was paused', () {
      var s = startPhase(const TimerState(), _settings, t0);
      s = pausePhase(s, t0.add(_min(10)));
      final step = skipPhase(s, _settings, t0.add(_min(40)));
      expect(step.ended.single.end, t0.add(_min(10)));
      expect(step.ended.single.focused, _min(10));
      // The break starts now, not back when the pause began.
      expect(step.state.startedAt, t0.add(_min(40)));
    });

    test('less than a minute is not worth logging', () {
      final s = startPhase(const TimerState(), _settings, t0);
      final step = stopPhase(s, _settings, t0.add(const Duration(seconds: 50)));
      expect(step.ended.single.toSession('x'), isNull);
      expect(step.state.isIdle, isTrue);
      expect(step.state.phase, Phase.focus);
    });

    test('skipping a break goes to focus; idle skips just move on', () {
      var s = startPhase(const TimerState(), _manual, t0);
      s = _finishLive(s, _manual).state; // idle short break
      s = skipPhase(s, _manual, t0.add(_min(26))).state;
      expect((s.isIdle, s.phase), (true, Phase.focus));
      s = skipPhase(s, _manual, t0.add(_min(26))).state;
      expect((s.isIdle, s.phase), (true, Phase.shortBreak));
      // Running break skipped with auto-start focus: focus starts now.
      var b = startPhase(const TimerState(phase: Phase.shortBreak), _flow, t0);
      b = skipPhase(b, _flow, t0.add(_min(2))).state;
      expect((b.isRunning, b.phase, b.startedAt), (
        true,
        Phase.focus,
        t0.add(_min(2)),
      ));
    });

    test('stopping a long break ends the set', () {
      var s = TimerState(cycle: 4, cycleDay: '20261130');
      s = s.idle(Phase.longBreak);
      s = startPhase(s, _settings, t0);
      final stopped = stopPhase(s, _settings, t0.add(_min(3)));
      expect(stopped.state.cycle, 0);
      expect(stopped.state.phase, Phase.focus);
      expect(stopped.ended.single.toSession('x'), isNull); // breaks aren't logged
    });

    test('skip or stop after the end completes the phase instead', () {
      final s = startPhase(const TimerState(), _settings, t0);
      final late = stopPhase(s, _settings, t0.add(_min(26)));
      expect(late.ended.single.completed, isTrue);
      expect(late.state.phase, Phase.shortBreak);
      expect(late.state.isRunning, isTrue);
    });
  });

  group('midnight and daylight saving', () {
    test('a session past midnight counts for the day it started', () {
      final s = startPhase(
        const TimerState(),
        _settings,
        DateTime(2026, 11, 30, 23, 50),
      );
      final step = _finishLive(s);
      final session = step.ended.single.toSession('m')!;
      expect(session.end, DateTime(2026, 12, 1, 0, 15));
      expect(session.dayKey, '20261130');
      expect(session.duration, _min(25));
      // The break after it belongs to the new day: a new set.
      expect(step.state.cycleDay, '20261201');
    });

    test('durations are real time across any clock change (any zone)', () {
      for (final start in [
        DateTime(2026, 3, 29, 1, 50), // EU spring forward
        DateTime(2026, 10, 25, 2, 50), // EU fall back
        DateTime(2026, 3, 8, 1, 50), // US spring forward
        DateTime(2026, 11, 1, 1, 50), // US fall back
      ]) {
        final s = startPhase(const TimerState(), _settings, start);
        expect(s.endsAt!.difference(start), _min(25), reason: '$start');
        final step = _finishLive(s);
        expect(step.ended.first.focused, _min(25));
        expect(step.state.startedAt, s.endsAt);
        expect(step.state.endsAt!.difference(s.endsAt!), _min(5));
      }
    });

    test(
      'Europe: 01:50 + 25 min is 03:15 when the clocks spring forward',
      skip: _inEurope ? null : 'run with TZ=Europe/Berlin',
      () {
        final s = startPhase(
          const TimerState(),
          _settings,
          DateTime(2026, 3, 29, 1, 50),
        );
        expect((s.endsAt!.hour, s.endsAt!.minute), (3, 15));
        final session = _finishLive(s).ended.single.toSession('d')!;
        expect(session.duration, _min(25));
        expect(session.dayKey, '20260329');
      },
    );

    test(
      'US: 01:50 + 25 min is 03:15 when the clocks spring forward',
      skip: _inUs ? null : 'run with TZ=America/New_York',
      () {
        final s = startPhase(
          const TimerState(),
          _settings,
          DateTime(2026, 3, 8, 1, 50),
        );
        expect((s.endsAt!.hour, s.endsAt!.minute), (3, 15));
        // Falling back: 01:50 + 25 min is 01:15 again (the second time).
        final back = startPhase(
          const TimerState(),
          _settings,
          DateTime(2026, 11, 1, 0, 50).add(const Duration(hours: 1)),
        );
        expect(back.startedAt!.hour, 1);
        expect(back.endsAt!.difference(back.startedAt!), _min(25));
        expect((back.endsAt!.hour, back.endsAt!.minute), (1, 15));
      },
    );
  });

  test('settings: custom lengths only when allowed', () {
    const profile = FocusProfile(
      focusMinutes: 50,
      shortBreakMinutes: 10,
      longBreakMinutes: 20,
      autoStartBreaks: false,
      autoStartFocus: true,
    );
    final free = TimerSettings.of(profile, customDurations: false);
    expect((free.focus, free.shortBreak, free.longBreak), (
      _min(25),
      _min(5),
      _min(15),
    ));
    expect((free.autoStartBreaks, free.autoStartFocus), (false, true));
    final premium = TimerSettings.of(profile, customDurations: true);
    expect((premium.focus, premium.shortBreak, premium.longBreak), (
      _min(50),
      _min(10),
      _min(20),
    ));
    // A running phase keeps the length it started with.
    final t0 = DateTime(2026, 11, 30, 9);
    final s = startPhase(const TimerState(), free, t0);
    expect(advance(s, premium, t0.add(_min(30))).ended.single.focused, _min(25));
  });
}
