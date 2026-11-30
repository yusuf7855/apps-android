import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focus_app/data/models.dart';
import 'package:focus_app/data/timer.dart';
import 'package:focus_app/services/focus_alerts.dart';
import 'package:focus_app/state/providers.dart';

import 'support.dart';

Duration _min(int m) => Duration(minutes: m);

const _auto = TimerSettings();
const _manual = TimerSettings(autoStartBreaks: false);

void main() {
  group('planned alerts', () {
    final t0 = DateTime(2026, 11, 30, 9);

    test('a running focus session: done, then the break it starts', () {
      final s = startPhase(const TimerState(), _auto, t0);
      final plan = planAlerts(state: s, settings: _auto, now: t0);
      expect(plan, [
        PlannedAlert(
          AlertKind.focusDone,
          t0.add(_min(25)),
          breakPhase: Phase.shortBreak,
          breakStarts: true,
        ),
        PlannedAlert(AlertKind.breakDone, t0.add(_min(30))),
      ]);
      expect(plan.length, lessThanOrEqualTo(NotificationService.maxPending));
    });

    test('breaks that wait for you: only "focus done"', () {
      final s = startPhase(const TimerState(), _manual, t0);
      expect(planAlerts(state: s, settings: _manual, now: t0), [
        PlannedAlert(
          AlertKind.focusDone,
          t0.add(_min(25)),
          breakPhase: Phase.shortBreak,
          breakStarts: false,
        ),
      ]);
    });

    test('the fourth session announces the long break', () {
      final s = startPhase(
        TimerState(cycle: 3, cycleDay: Dates.dayKey(t0)),
        _auto,
        t0,
      );
      final plan = planAlerts(state: s, settings: _auto, now: t0);
      expect(plan.first.breakPhase, Phase.longBreak);
      expect(plan.last, PlannedAlert(AlertKind.breakDone, t0.add(_min(40))));
    });

    test('a running break: "break over" at its end', () {
      final s = startPhase(const TimerState(phase: Phase.longBreak), _auto, t0);
      expect(planAlerts(state: s, settings: _auto, now: t0), [
        PlannedAlert(AlertKind.breakDone, t0.add(_min(15))),
      ]);
    });

    test('paused, idle, past due or alerts off: nothing', () {
      final running = startPhase(const TimerState(), _auto, t0);
      final paused = pausePhase(running, t0.add(_min(5)));
      expect(planAlerts(state: paused, settings: _auto, now: t0), isEmpty);
      expect(
        planAlerts(state: const TimerState(), settings: _auto, now: t0),
        isEmpty,
      );
      expect(
        planAlerts(state: running, settings: _auto, now: t0.add(_min(26))),
        isEmpty,
      );
      expect(
        planAlerts(state: running, settings: _auto, now: t0, enabled: false),
        isEmpty,
      );
    });

    test('pause and resume move the alerts by the pause', () {
      var s = startPhase(const TimerState(), _auto, t0);
      s = pausePhase(s, t0.add(_min(10)));
      s = resumePhase(s, t0.add(_min(17)));
      final plan = planAlerts(state: s, settings: _auto, now: t0.add(_min(17)));
      expect(plan.map((a) => a.at), [t0.add(_min(32)), t0.add(_min(37))]);
    });

    test('real minutes across clock changes', () {
      for (final start in [
        DateTime(2026, 3, 29, 1, 50),
        DateTime(2026, 10, 25, 2, 50),
        DateTime(2026, 3, 8, 1, 50),
        DateTime(2026, 11, 1, 1, 50),
      ]) {
        final s = startPhase(const TimerState(), _auto, start);
        final plan = planAlerts(state: s, settings: _auto, now: start);
        expect(plan.first.at.difference(start), _min(25), reason: '$start');
        expect(plan.last.at.difference(start), _min(30), reason: '$start');
      }
    });
  });

  testWidgets('alerts follow start, pause, resume, skip and stop', (
    tester,
  ) async {
    final clock = FakeClock.noon();
    final alerts = RecordingNotifications();
    final services = await createServices(tester, notifications: alerts);
    final container = await launchApp(tester, services, clock: clock);
    final t0 = clock.now;
    expect(alerts.scheduled, isEmpty);

    await tap(tester, find.text('Start focus'));
    expect(alerts.scheduled, {
      kFocusDoneId: t0.add(_min(25)),
      kBreakDoneId: t0.add(_min(30)),
    });
    expect(alerts.titles[kFocusDoneId], 'Focus session done ✓');
    expect(
      alerts.bodies[kFocusDoneId],
      '1 of 4 today. Your 5-minute break has started.',
    );
    expect(alerts.titles[kBreakDoneId], "Break's over");

    clock.advance(_min(5));
    await tap(tester, find.text('Pause'));
    expect(alerts.scheduled, isEmpty);

    clock.advance(_min(4));
    await tap(tester, find.text('Resume'));
    expect(alerts.scheduled, {
      kFocusDoneId: t0.add(_min(29)),
      kBreakDoneId: t0.add(_min(34)),
    });

    // Skip to the break (confirmed): only "break over", from now.
    clock.advance(_min(6));
    await tap(tester, find.byTooltip('Skip'));
    await tap(tester, find.text('Skip'), 12);
    final skippedAt = clock.now;
    expect(alerts.scheduled, {kBreakDoneId: skippedAt.add(_min(5))});

    await tap(tester, find.byTooltip('Stop'));
    expect(alerts.scheduled, isEmpty);

    // Alerts switched off: nothing is scheduled.
    final repo = container.read(focusRepositoryProvider);
    await tester.runAsync(
      () => repo.saveProfile(const FocusProfile(alerts: false)),
    );
    await pumpFrames(tester, 4);
    await tap(tester, find.text('Start focus'));
    expect(container.read(timerProvider).isRunning, isTrue);
    expect(alerts.scheduled, isEmpty);

    // Back on: the running session gets its alerts.
    await tester.runAsync(() => repo.saveProfile(const FocusProfile()));
    await pumpFrames(tester, 4);
    expect(alerts.scheduled.keys, {kFocusDoneId, kBreakDoneId});

    await unmount(tester);
  });
}
