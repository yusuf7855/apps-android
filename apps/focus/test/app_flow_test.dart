import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focus_app/data/models.dart';
import 'package:focus_app/data/timer.dart';
import 'package:focus_app/demo.dart';
import 'package:focus_app/state/providers.dart';
import 'package:focus_app/ui/widgets.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

Duration _min(int m) => Duration(minutes: m);

/// [count] completed sessions today from 08:00, half an hour apart.
List<FocusSession> _morning(int count, {String? label}) {
  final today = Dates.today();
  return [
    for (var i = 0; i < count; i++)
      FocusSession(
        id: 'm$i',
        start: DateTime(today.year, today.month, today.day, 8, 30 * i),
        end: DateTime(today.year, today.month, today.day, 8, 30 * i + 25),
        seconds: 25 * 60,
        labelId: label,
      ),
  ];
}

void main() {
  testWidgets('start → pause → resume → finish → break → history', (
    tester,
  ) async {
    final clock = FakeClock.noon();
    final services = await createServices(tester);
    final container = await launchApp(tester, services, clock: clock);

    expect(find.text('Ready to focus?'), findsOneWidget);
    expect(find.text('25:00'), findsOneWidget);
    expect(find.text('Session 1 of 4'), findsOneWidget);
    expect(await pending(tester, services), isEmpty);

    await tap(tester, find.text('Start focus'));
    final started = container.read(timerProvider);
    expect(started.isRunning, isTrue);
    expect(started.startedAt, clock.now);
    await scrollToTop(tester);
    expect(find.text('In the zone'), findsOneWidget);
    expect(find.text('Pause'), findsOneWidget);
    expect(
      [
        for (final e in await events(tester, services))
          if (e.$1 == 'focus_started') e.$2,
      ],
      [
        {'minutes': 25},
      ],
    );
    // "Focus done" and, since breaks start by themselves, "break over".
    expect(await pending(tester, services), hasLength(2));

    // Ten minutes in.
    clock.advance(_min(10));
    await pumpFrames(tester, 12);
    expect(find.text('15:00'), findsOneWidget);

    await tap(tester, find.text('Pause'));
    expect(container.read(timerProvider).isPaused, isTrue);
    expect(find.text('Paused'), findsWidgets);
    expect(await pending(tester, services), isEmpty);
    // Five minutes on pause: nothing moves.
    clock.advance(_min(5));
    await pumpFrames(tester, 12);
    expect(find.text('15:00'), findsOneWidget);

    await tap(tester, find.text('Resume'));
    final resumed = container.read(timerProvider);
    expect(resumed.endsAt, started.startedAt!.add(_min(30)));
    expect(await pending(tester, services), hasLength(2));

    // The session runs out while watching.
    clock.advance(_min(15) + const Duration(seconds: 1));
    await pumpFrames(tester, 14);
    final state = container.read(timerProvider);
    expect(state.phase, Phase.shortBreak);
    expect(state.isRunning, isTrue);
    expect(state.startedAt, started.startedAt!.add(_min(30)));
    expect(
      find.text('Session done ✓ Your 5-minute break has started.'),
      findsOneWidget,
    );
    await scrollToTop(tester);
    expect(find.text('Break time'), findsOneWidget);
    expect(find.text('1 of 4 done'), findsOneWidget);
    final session = container.read(allSessionsProvider).single;
    expect(session.completed, isTrue);
    expect(session.duration, _min(25));
    expect(session.end.difference(session.start), _min(30)); // the pause
    expect(
      [
        for (final e in await events(tester, services))
          if (e.$1 == 'focus_completed') e.$2,
      ],
      [
        {'minutes': 25, 'has_label': false},
      ],
    );
    expect(container.read(todayFocusProvider)!.completed, 1);
    expect(find.text('1 of 4 sessions'), findsOneWidget);

    // In the history…
    await tester.tap(find.text('History'));
    await pumpFrames(tester, 16);
    final tile = find.byType(SessionTile);
    expect(tile, findsOneWidget);
    expect(
      find.descendant(of: tile, matching: find.text('No label')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: tile, matching: find.text('25 min')),
      findsOneWidget,
    );

    // …and in the stats.
    await tester.tap(find.text('Stats'));
    await pumpFrames(tester, 20);
    expect(find.text('Focused today'), findsOneWidget);
    expect(find.text('1/4'), findsOneWidget);
    expect(
      (await events(tester, services)).where((e) => e.$1 == 'stats_open'),
      hasLength(1),
    );

    await unmount(tester);
  });

  testWidgets('skip and stop', (tester) async {
    final clock = FakeClock.noon();
    final services = await createServices(tester);
    final container = await launchApp(tester, services, clock: clock);

    // Pick a label first: it goes into the session.
    await tap(tester, find.text('Add a label'));
    expect(find.text('What are you working on?'), findsOneWidget);
    await tap(tester, find.text('Writing'), 12);
    expect(container.read(timerProvider).labelId, 'writing');

    await tap(tester, find.text('Start focus'));
    clock.advance(_min(12));
    await pumpFrames(tester, 4);
    // Skip asks first, since it ends the session early.
    await tap(tester, find.byTooltip('Skip'));
    expect(find.text('Skip to the break?'), findsOneWidget);
    expect(
      find.text('The 12 min you focused will be saved as stopped early.'),
      findsOneWidget,
    );
    await tap(tester, find.text('Skip'), 12);
    final partial = container.read(allSessionsProvider).single;
    expect(partial.completed, isFalse);
    expect(partial.duration, _min(12));
    expect(partial.labelId, 'writing');
    expect(find.text('Saved 12 min of focus'), findsOneWidget);
    var state = container.read(timerProvider);
    expect((state.phase, state.isRunning), (Phase.shortBreak, true));
    // A skipped session doesn't count toward the goal or the set.
    expect(container.read(todayFocusProvider)!.completed, 0);
    expect(state.cycle, 0);

    // Stopping a break needs no confirmation.
    clock.advance(_min(2));
    await tap(tester, find.byTooltip('Stop'));
    state = container.read(timerProvider);
    expect((state.phase, state.isIdle), (Phase.focus, true));
    expect(await pending(tester, services), isEmpty);
    expect(find.text('Start focus'), findsOneWidget);

    // Stopping half a minute in keeps nothing.
    await tap(tester, find.text('Start focus'));
    clock.advance(const Duration(seconds: 30));
    await tap(tester, find.byTooltip('Stop'));
    expect(
      find.text('Less than a minute in, so nothing will be saved.'),
      findsOneWidget,
    );
    await tap(tester, find.text('Stop'), 12);
    expect(container.read(allSessionsProvider), hasLength(1));
    expect(container.read(timerProvider).isIdle, isTrue);

    // Idle on a break: "Skip break" goes back to focus.
    await scrollToTop(tester);
    await tap(tester, find.text('Short break'));
    expect(container.read(timerProvider).phase, Phase.shortBreak);
    await tap(tester, find.text('Skip break'));
    expect(container.read(timerProvider).phase, Phase.focus);

    final names = (await events(tester, services)).map((e) => e.$1).toList();
    expect(names.where((n) => n == 'phase_skipped'), hasLength(2));
    expect(names.where((n) => n == 'phase_stopped'), hasLength(2));
    expect(names.where((n) => n == 'focus_completed'), isEmpty);

    // The history marks it.
    await tester.tap(find.text('History'));
    await pumpFrames(tester, 16);
    expect(find.text('Stopped early'), findsOneWidget);
    expect(find.text('Writing'), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('reaching the daily goal celebrates', (tester) async {
    final clock = FakeClock.noon();
    final services = await createServices(tester);
    await seedSessions(tester, services, _morning(3, label: 'code'));
    final container = await launchApp(tester, services, clock: clock);
    expect(find.text('3 of 4 sessions'), findsOneWidget);
    expect(find.text('1 more to reach your goal'), findsOneWidget);

    await tap(tester, find.text('Start focus'));
    clock.advance(_min(25) + const Duration(seconds: 1));
    await pumpFrames(tester, 14);
    expect(container.read(todayFocusProvider)!.completed, 4);
    expect(find.text('Daily goal reached! 🎉'), findsOneWidget);
    expect(find.text('Daily goal reached 🎉'), findsOneWidget); // today card
    final goal = (await events(
      tester,
      services,
    )).where((e) => e.$1 == 'goal_reached');
    expect(goal.single.$2, {'goal': 4});
    expect(container.read(goalStreakProvider), 1);

    await unmount(tester);
  });

  testWidgets('a session that ended while away is caught up on launch', (
    tester,
  ) async {
    final clock = FakeClock.noon();
    final services = await createServices(tester);
    // Started three hours ago, then the app was closed.
    final startedAt = clock.now.subtract(const Duration(hours: 3));
    await tester.runAsync(
      () => services.kv.set(
        TimerNotifier.kvKey,
        TimerState(
          startedAt: startedAt,
          planned: _min(25),
          labelId: 'reading',
        ).toMap(),
      ),
    );
    final container = await launchApp(tester, services, clock: clock);
    await pumpFrames(tester, 6);

    final session = container.read(allSessionsProvider).single;
    expect(session.start, startedAt);
    expect(session.end, startedAt.add(_min(25)));
    expect(session.labelId, 'reading');
    // The break ran on by itself; the next focus session waits for you.
    final state = container.read(timerProvider);
    expect((state.isIdle, state.phase), (true, Phase.focus));
    expect(find.text('While you were away'), findsOneWidget);
    expect(find.textContaining('Focus session done at'), findsOneWidget);
    expect(find.textContaining('Short break over at'), findsOneWidget);
    // No toast for what happened hours ago.
    expect(find.textContaining('Session done ✓'), findsNothing);
    final names = (await events(tester, services)).map((e) => e.$1).toList();
    expect(names, contains('focus_completed'));
    expect(names, isNot(contains('focus_started')));

    await tap(tester, find.byTooltip('Close'));
    expect(find.text('While you were away'), findsNothing);

    await unmount(tester);
  });

  testWidgets('edit a session, delete it and undo; add one by hand', (
    tester,
  ) async {
    final services = await createServices(tester);
    final end = DateTime.fromMillisecondsSinceEpoch(
      DateTime.now()
          .subtract(const Duration(hours: 1))
          .millisecondsSinceEpoch,
    );
    final original = FocusSession(
      id: 'a',
      start: end.subtract(_min(30)),
      end: end,
      seconds: 25 * 60,
      labelId: 'code',
    );
    await seedSessions(tester, services, [original]);
    final container = await launchApp(tester, services);

    await tester.tap(find.text('History'));
    await pumpFrames(tester, 16);
    await tap(tester, find.byType(SessionTile), 12);
    expect(find.text('Edit session'), findsOneWidget);
    await tap(tester, find.text('Reading').last);
    await tap(tester, find.text('Save'), 12);
    expect(find.text('Session updated'), findsOneWidget);
    final edited = container.read(allSessionsProvider).single;
    expect(edited.labelId, 'reading');
    // Untouched times keep the exact session (with its pause).
    expect((edited.start, edited.end, edited.seconds), (
      original.start,
      original.end,
      original.seconds,
    ));
    expect(
      (await events(tester, services)).firstWhere(
        (e) => e.$1 == 'session_edited',
      ).$2,
      {'minutes': 25, 'has_label': true},
    );

    // Delete (confirmed), then undo.
    await pumpFrames(tester, 40);
    await tap(tester, find.byType(SessionTile), 12);
    await tap(tester, find.text('Delete session'));
    expect(find.text('Delete this session?'), findsOneWidget);
    await tap(tester, find.text('Delete'), 12);
    expect(container.read(allSessionsProvider), isEmpty);
    expect(find.text('Session deleted'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await pumpFrames(tester, 10);
    expect(container.read(allSessionsProvider).single, edited);

    // Focused away from the phone: add it.
    await pumpFrames(tester, 40);
    await tap(tester, find.byTooltip('Add session'), 12);
    expect(find.text('Focused away from your phone? Log it here.'),
        findsOneWidget);
    await tap(tester, find.text('50 min'));
    await tap(tester, find.text('Save'), 12);
    final added = container
        .read(allSessionsProvider)
        .firstWhere((s) => s.id != 'a');
    expect((added.manual, added.completed), (true, true));
    expect(added.duration, _min(50));
    expect(added.end.isBefore(DateTime.now()), isTrue);
    expect(find.text('Session added'), findsOneWidget);
    expect(find.byType(SessionTile), findsNWidgets(2));
    expect(
      (await events(tester, services)).firstWhere(
        (e) => e.$1 == 'session_logged',
      ).$2,
      {'minutes': 50, 'has_label': false, 'manual': true},
    );

    await unmount(tester);
  });

  testWidgets('premium gates lead to the paywall', (tester) async {
    final services = await createServices(tester);
    await tester.runAsync(() async {
      final repo = FocusRepository(services.db);
      await repo.addLabel('🎓', 'Thesis');
      await repo.addLabel('🎸', 'Guitar');
    });
    await seedSessions(tester, services, _morning(2));
    final container = await launchApp(tester, services);
    expect(container.read(canAddCustomLabelProvider), isFalse);

    Future<void> expectPaywall() async {
      expect(find.text('Unlock Premium'), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await pumpFrames(tester, 20);
    }

    // A third custom label.
    await tap(tester, find.text('Add a label'));
    await tap(tester, find.text('New'), 20);
    await expectPaywall();
    await tester.tapAt(const Offset(200, 40)); // close the label sheet
    await pumpFrames(tester, 12);

    // Custom durations.
    await tester.tap(find.text('Settings'));
    await pumpFrames(tester, 16);
    await tap(tester, find.text('Session lengths'), 20);
    await expectPaywall();

    // 30/90-day stats and best hours.
    await tester.tap(find.text('Stats'));
    await pumpFrames(tester, 16);
    for (final range in ['30 days', '90 days']) {
      await tap(tester, find.text(range), 20);
      await expectPaywall();
    }
    await reveal(tester, find.text('Find your best hours'));
    expect(find.text('Find your best hours'), findsOneWidget);
    await tap(tester, find.text('Unlock'), 20);
    await expectPaywall();

    // Premium: everything opens.
    await tester.runAsync(() => services.purchases.debugSetPremium(true));
    await pumpFrames(tester, 4);
    expect(container.read(canAddCustomLabelProvider), isTrue);
    expect(find.text('Find your best hours'), findsNothing);
    await scrollToTop(tester);
    await tap(tester, find.text('90 days'), 12);
    expect(find.text('Unlock Premium'), findsNothing);

    await tester.tap(find.text('Settings'));
    await pumpFrames(tester, 16);
    await tap(tester, find.text('Session lengths'), 12);
    await tap(tester, find.byTooltip('More: Focus'));
    await tap(tester, find.text('Save'), 12);
    expect(container.read(profileProvider).focusMinutes, 30);
    expect(container.read(timerSettingsProvider).focus, _min(30));
    await tester.tap(find.text('Timer').last);
    await pumpFrames(tester, 12);
    expect(find.text('30:00'), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('demo data on a small phone, large text, German: no overflow', (
    tester,
  ) async {
    final services = await createServices(tester);
    await tester.runAsync(() async {
      await seedFocusDemo(services);
      await services.kv.set('settings_locale', 'de');
    });
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final container = await launchApp(tester, services);
    tester.view.physicalSize = const Size(1080, 1920); // 360 × 640
    await pumpFrames(tester, 6);
    // Eight weeks of sessions and a focus session running right now.
    expect(container.read(daysProvider).length, greaterThan(45));
    expect(container.read(timerProvider).isRunning, isTrue);
    expect(container.read(goalStreakProvider), greaterThanOrEqualTo(14));

    final scrollable = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );
    Future<void> scrollThrough() async {
      for (var i = 0; i < 8; i++) {
        await tester.drag(scrollable.first, const Offset(0, -500));
        await pumpFrames(tester, 3);
      }
    }

    Future<void> scrollBack() async {
      await tester.drag(scrollable.first, const Offset(0, 6000));
      await pumpFrames(tester, 6);
    }

    await scrollThrough();
    await scrollBack();
    // Paused, then the label sheet.
    await tap(tester, find.text('Pausieren'));
    expect(find.text('Fortsetzen'), findsOneWidget);
    // From the top: shortly after midnight (the demo's earlier sessions
    // fall on yesterday) the page sat lower after pausing and the label
    // ended up just above the screen, so the tap missed.
    await scrollToTop(tester);
    await tap(tester, find.text('Thesis').first, 12);
    expect(find.text('Woran arbeitest du?'), findsOneWidget);
    await tester.tapAt(const Offset(180, 20)); // outside: close
    await pumpFrames(tester, 12);

    for (final tab in ['Verlauf', 'Statistik', 'Optionen']) {
      await tester.tap(find.text(tab).last);
      await pumpFrames(tester, 16);
      await scrollThrough();
      await scrollBack();
    }
    // The edit sheet.
    await tester.tap(find.text('Verlauf').last);
    await pumpFrames(tester, 12);
    await tap(tester, find.byType(SessionTile).first, 12);
    expect(find.text('Sitzung bearbeiten'), findsOneWidget);
    await scrollThrough();
    // A sheet taller than this small screen leaves no barrier to tap:
    // close it the way the back gesture does.
    await tester.binding.handlePopRoute();
    await pumpFrames(tester, 12);

    // Premium stats over 90 days, and the durations sheet.
    await tester.runAsync(() => services.purchases.debugSetPremium(true));
    await tester.tap(find.text('Statistik').last);
    await pumpFrames(tester, 12);
    await tap(tester, find.text('90 Tage'));
    await scrollThrough();
    await scrollBack();
    await tester.tap(find.text('Optionen').last);
    await pumpFrames(tester, 12);
    await tap(tester, find.text('Sitzungslängen'), 12);
    await scrollThrough();

    await unmount(tester);
  });
}
