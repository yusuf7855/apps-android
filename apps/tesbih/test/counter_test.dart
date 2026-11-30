import 'package:flutter_test/flutter_test.dart';
import 'package:tesbih_app/data/counter.dart';
import 'package:tesbih_app/data/dhikr.dart';

void main() {
  group('Progress', () {
    test('a fresh count is round 1, empty', () {
      const p = Progress(0, 33);
      expect(p.position, 0);
      expect(p.round, 1);
      expect(p.completedRounds, 0);
      expect(p.fraction, 0);
      expect(p.targetReached, isFalse);
    });

    test('mid-round', () {
      const p = Progress(21, 33);
      expect(p.position, 21);
      expect(p.round, 1);
      expect(p.fraction, closeTo(21 / 33, 1e-9));
    });

    test('a full round stays full until the next tap', () {
      const full = Progress(33, 33);
      expect(full.position, 33);
      expect(full.round, 1);
      expect(full.fraction, 1);
      expect(full.completedRounds, 1);
      expect(full.targetReached, isTrue);

      const next = Progress(34, 33);
      expect(next.position, 1);
      expect(next.round, 2);
      expect(next.completedRounds, 1);

      const third = Progress(99, 33);
      expect(third.position, 33);
      expect(third.round, 3);
      expect(third.completedRounds, 3);
    });

    test('no target: 33-bead rounds, never "reached"', () {
      const p = Progress(40, kEndless);
      expect(p.endless, isTrue);
      expect(p.roundSize, kEndlessRound);
      expect(p.position, 7);
      expect(p.round, 2);
      expect(p.targetReached, isFalse);
    });

    test('custom targets', () {
      const p = Progress(250, 100);
      expect(p.position, 50);
      expect(p.round, 3);
      expect(const Progress(7, 7).fraction, 1);
    });
  });

  group('tap outcomes', () {
    test('the first full round reaches the target, later ones are rounds', () {
      expect(outcomeOf(1, 33), TapOutcome.counted);
      expect(outcomeOf(32, 33), TapOutcome.counted);
      expect(outcomeOf(33, 33), TapOutcome.target);
      expect(outcomeOf(34, 33), TapOutcome.counted);
      expect(outcomeOf(66, 33), TapOutcome.round);
      expect(outcomeOf(99, 33), TapOutcome.round);
    });

    test('99 and 100', () {
      expect(outcomeOf(33, 99), TapOutcome.counted);
      expect(outcomeOf(99, 99), TapOutcome.target);
      expect(outcomeOf(99, 100), TapOutcome.counted);
      expect(outcomeOf(100, 100), TapOutcome.target);
      expect(outcomeOf(200, 100), TapOutcome.round);
    });

    test('no target: a round every 33, never the target', () {
      expect(outcomeOf(33, kEndless), TapOutcome.round);
      expect(outcomeOf(66, kEndless), TapOutcome.round);
      expect(outcomeOf(65, kEndless), TapOutcome.counted);
      expect(outcomeOf(0, kEndless), TapOutcome.counted);
    });

    test('every tap of a long run is classified once', () {
      var targets = 0;
      var rounds = 0;
      for (var c = 1; c <= 330; c++) {
        switch (outcomeOf(c, 33)) {
          case TapOutcome.target:
            targets++;
          case TapOutcome.round:
            rounds++;
          case TapOutcome.counted:
            break;
        }
      }
      expect(targets, 1);
      expect(rounds, 9);
    });
  });

  group('CounterState', () {
    test('tap, undo and reset the active dhikr', () {
      var s = const CounterState();
      expect(s.activeId, kSubhanallah);
      for (var i = 0; i < 21; i++) {
        s = s.tapped();
      }
      expect(s.count, 21);
      s = s.undone();
      expect(s.count, 20);
      s = s.reset();
      expect(s.count, 0);
      expect(s.counts, isEmpty);
      // Undo at zero does nothing.
      expect(s.undone(), s);
    });

    test('each dhikr keeps its own count', () {
      var s = const CounterState().tapped().tapped();
      s = s.select(kAlhamdulillah).tapped();
      expect(s.count, 1);
      expect(s.countOf(kSubhanallah), 2);
      s = s.select(kSubhanallah);
      expect(s.count, 2);
      expect(s.counts, {kSubhanallah: 2, kAlhamdulillah: 1});
    });

    test('very fast tapping never loses a count', () {
      var s = const CounterState();
      for (var i = 0; i < 10000; i++) {
        s = s.tapped();
      }
      expect(s.count, 10000);
      expect(Progress(s.count, 33).completedRounds, 303);
    });

    test('a deleted custom dhikr is forgotten', () {
      final s = const CounterState(
        activeId: 'c-1',
        counts: {'c-1': 5, kSubhanallah: 3},
      ).forget('c-1');
      expect(s.activeId, kSubhanallah);
      expect(s.counts, {kSubhanallah: 3});
    });

    test('survives a round trip through its map, and junk', () {
      const s = CounterState(activeId: 'c-x', counts: {'c-x': 7, 'azim': 40});
      expect(CounterState.fromMap(s.toMap()), s);
      expect(CounterState.fromMap(null), const CounterState());
      expect(
        CounterState.fromMap({
          'active': 'azim',
          'counts': {'azim': 3, 'bad': 'x', 'neg': -2, 'zero': 0},
        }),
        const CounterState(activeId: 'azim', counts: {'azim': 3}),
      );
    });
  });

  group('guided tesbihat', () {
    test('33 of each, moving on by itself', () {
      var s = const GuidedState();
      expect(s.dhikrId, kSubhanallah);
      final outcomes = <GuidedOutcome>[];
      for (var i = 0; i < 99; i++) {
        final (next, outcome) = s.tapped();
        s = next;
        outcomes.add(outcome);
      }
      expect(s.done, isTrue);
      expect(s.total, 99);
      expect(outcomes[31], GuidedOutcome.counted);
      expect(outcomes[32], GuidedOutcome.stepDone);
      expect(outcomes[65], GuidedOutcome.stepDone);
      expect(outcomes[98], GuidedOutcome.finished);
      expect(outcomes.where((o) => o == GuidedOutcome.counted), hasLength(96));
      // Taps after the end change nothing.
      expect(s.tapped(), (s, GuidedOutcome.ignored));
    });

    test('the steps are Subhanallah, Alhamdulillah, Allahu Akbar', () {
      expect(kGuidedSteps, [kSubhanallah, kAlhamdulillah, kAllahuAkbar]);
      expect(kGuidedPerStep, 33);
      expect(const GuidedState(step: 1).dhikrId, kAlhamdulillah);
      expect(const GuidedState(step: 2, count: 32).dhikrId, kAllahuAkbar);
      expect(const GuidedState(step: 3).dhikrId, isNull);
    });

    test('undo goes back across a step', () {
      const s = GuidedState(step: 1);
      expect(s.undoneId, kSubhanallah);
      expect(s.undone(), const GuidedState(step: 0, count: 32));
      expect(const GuidedState(step: 1, count: 4).undoneId, kAlhamdulillah);
      expect(const GuidedState().undoneId, isNull);
      expect(const GuidedState().undone(), const GuidedState());
      // From the end back into the last step.
      expect(
        const GuidedState(step: 3).undone(),
        const GuidedState(step: 2, count: 32),
      );
    });

    test('its map is clamped', () {
      expect(
        GuidedState.fromMap({'step': 1, 'count': 12}),
        const GuidedState(step: 1, count: 12),
      );
      expect(
        GuidedState.fromMap({'step': 9, 'count': 50}),
        const GuidedState(step: 3),
      );
      expect(
        GuidedState.fromMap({'step': -1, 'count': 40}),
        const GuidedState(step: 0, count: 32),
      );
      expect(GuidedState.fromMap(null), const GuidedState());
    });
  });
}
