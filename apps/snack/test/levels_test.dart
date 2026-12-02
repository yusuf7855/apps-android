import 'package:flutter_test/flutter_test.dart';
import 'package:snack_app/game/level.dart';
import 'package:snack_app/game/levels.dart';
import 'package:snack_app/game/sim.dart';
import 'package:snack_app/physics/shapes.dart';

/// Every level is proven solvable: its scripted solution, run through the
/// deterministic simulation headless, feeds the friend and collects the
/// stars it claims; doing nothing never wins.
void main() {
  test('three worlds of twelve levels, the first one free', () {
    expect(kWorlds, hasLength(3));
    for (final w in kWorlds) {
      expect(w.levels, hasLength(12));
    }
    expect(kWorlds.first.free, isTrue);
    expect(kWorlds.skip(1).every((w) => !w.free), isTrue);
    expect(allLevels().length, 36);
  });

  for (final e in allLevels()) {
    final id = levelId(e.world, e.index);
    final level = e.level;

    group('level $id', () {
      test('is well formed', () {
        expect(level.stars, hasLength(3));
        expect(level.solutionStars, 3, reason: 'aim for 3-star solutions');
        expect(level.solution, isNotEmpty);
        for (var i = 1; i < level.solution.length; i++) {
          expect(
            level.solution[i].t,
            greaterThanOrEqualTo(level.solution[i - 1].t),
          );
        }
        for (final v in [level.start, level.friend, ...level.stars]) {
          expect(v.x, inInclusiveRange(0, kWorldWidth));
          expect(v.y, inInclusiveRange(0, kWorldHeight));
        }
        final hint = level.hint;
        if (hint != null) {
          final count = switch (hint.act) {
            Act.cut => level.ropes.length,
            Act.pop => level.balloons.length,
            Act.remove => level.blocks.length,
            Act.puff => level.puffers.length,
            Act.burst => level.bubbles.length,
          };
          expect(hint.index, lessThan(count));
        }
        // Nothing starts stuck inside a block or the friend's perch.
        final sim = GameSim(level, preroll: false);
        final hit = Hit();
        for (final i in [sim.snack, ...sim.stoneParticles]) {
          final p = sim.world.particles[i];
          for (final s in sim.world.shapes) {
            final inside = s.collide(p.x, p.y, p.radius, hit) && hit.depth > 2;
            expect(inside, isFalse, reason: 'body $i starts inside $s');
          }
        }
      });

      test('its solution wins with every star', () {
        final sim = GameSim(level);
        var next = 0;
        final moves = level.solution;
        while (sim.status == SimStatus.playing && sim.time < 15) {
          while (next < moves.length &&
              (moves[next].t * 120).round() <= sim.step) {
            expect(
              sim.perform(moves[next]),
              isTrue,
              reason: '${moves[next]} did nothing',
            );
            next++;
          }
          sim.tick();
        }
        expect(sim.status, SimStatus.won);
        expect(next, moves.length, reason: 'won before the last move');
        expect(sim.starCount, greaterThanOrEqualTo(level.solutionStars));
      });

      test('doing nothing never wins', () {
        final sim = GameSim(level)..run(const [], seconds: 20);
        expect(sim.status, isNot(SimStatus.won));
      });

      test('a replay is identical (determinism)', () {
        int run() {
          final sim = GameSim(level)..run(level.solution);
          return Object.hash(sim.world.stateHash(), sim.step, sim.starCount);
        }

        expect(run(), run());
      });
    });
  }

  test('every world introduces its mechanics with a hint', () {
    for (final w in kWorlds) {
      expect(w.levels.first.hint, isNotNull);
    }
    final hinted = {
      for (final e in allLevels())
        if (e.level.hint != null) e.level.hint!.act,
    };
    expect(hinted, containsAll(Act.values));
  });
}
