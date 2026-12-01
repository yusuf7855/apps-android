import 'package:flutter_test/flutter_test.dart';
import 'package:snack_app/game/level.dart';
import 'package:snack_app/game/sim.dart';

const _ground = BlockDef(180, 630, 420, 60);

LevelDef _level({
  List<RopeDef> ropes = const [],
  List<BlockDef> blocks = const [_ground],
  List<BalloonDef> balloons = const [],
  List<BubbleDef> bubbles = const [],
  List<PufferDef> puffers = const [],
  V start = const V(180, 200),
  V friend = const V(180, 553),
  List<V> stars = const [V(180, 300), V(180, 380), V(180, 460)],
  bool settle = false,
}) => LevelDef(
  snack: Snack.apple,
  start: start,
  friend: friend,
  ropes: ropes,
  blocks: blocks,
  balloons: balloons,
  bubbles: bubbles,
  puffers: puffers,
  stars: stars,
  settle: settle,
  solution: const [Move(0, Act.cut, 0)],
);

void _ticks(GameSim sim, double seconds) {
  for (var i = 0; i < seconds * 120; i++) {
    sim.tick();
  }
}

void main() {
  test('a vine holds the snack until a swipe crosses it', () {
    final sim = GameSim(_level(ropes: const [RopeDef(V(180, 60), 140)]));
    _ticks(sim, 1);
    expect(sim.snackBody.y, closeTo(200, 2));
    // A swipe beside the vine does nothing…
    expect(sim.swipe(220, 120, 300, 120), 0);
    // …one across it cuts it.
    expect(sim.swipe(120, 120, 240, 130), 1);
    expect(sim.events.map((e) => e.kind), contains(Ev.cut));
    expect(sim.ropes.single.intact, isFalse);
    _ticks(sim, 2);
    expect(sim.status, SimStatus.won);
    expect(sim.starCount, 3);
    expect(sim.events.map((e) => e.kind), containsAll([Ev.star, Ev.eaten]));
  });

  test('one swipe can cut two vines', () {
    final sim = GameSim(
      _level(ropes: const [RopeDef(V(120, 60), 160), RopeDef(V(240, 60), 160)]),
    );
    expect(sim.swipe(60, 120, 300, 120), 2);
  });

  test('a tap pops a balloon; the snack falls', () {
    final sim = GameSim(
      _level(
        start: const V(180, 380),
        balloons: const [BalloonDef(length: 80)],
        blocks: const [_ground, BlockDef(180, 200, 220, 22)],
      ),
    );
    _ticks(sim, 1.5);
    final b = sim.world.particles[sim.balloons.single.particle];
    expect(sim.snackBody.y, lessThan(380), reason: 'it floated up');
    expect(sim.tap(b.x + 5, b.y - 5), Act.pop);
    _ticks(sim, 2);
    expect(sim.status, SimStatus.won);
  });

  test('a tap removes a wooden plank but not the ground', () {
    final sim = GameSim(
      _level(
        start: const V(180, 300),
        settle: true,
        blocks: const [
          _ground,
          BlockDef(180, 330, 110, 16, kind: BlockKind.wood, removable: true),
        ],
      ),
    );
    expect(sim.tap(20, 620), isNull);
    expect(sim.tap(220, 334), Act.remove);
    expect(sim.blocks[1].removed, isTrue);
    _ticks(sim, 2);
    expect(sim.status, SimStatus.won);
  });

  test('a bubble catches the falling snack and floats it up', () {
    final sim = GameSim(
      _level(
        ropes: const [RopeDef(V(180, 60), 140)],
        bubbles: const [BubbleDef(180, 400)],
        friend: const V(60, 553),
      ),
    );
    sim.cut(0);
    _ticks(sim, 1);
    expect(sim.caughtIn, isNotNull);
    final low = sim.snackBody.y;
    _ticks(sim, 1);
    expect(sim.snackBody.y, lessThan(low));
    expect(sim.tap(sim.snackBody.x, sim.snackBody.y), Act.burst);
    expect(sim.caughtIn, isNull);
  });

  test('a puff pushes what is in front of the cloud, not behind it', () {
    final sim = GameSim(
      _level(
        start: const V(100, 578),
        settle: true,
        puffers: const [PufferDef(40, 572, 1, 0)],
        friend: const V(330, 553),
      ),
    );
    expect(sim.puff(0), isTrue);
    expect(sim.puff(0), isFalse, reason: 'a short rest between puffs');
    _ticks(sim, 0.2);
    expect(sim.snackBody.vx, greaterThan(150));

    final behind = GameSim(
      _level(
        start: const V(100, 578),
        settle: true,
        puffers: const [PufferDef(160, 572, 1, 0)],
        friend: const V(330, 553),
      ),
    );
    behind.puff(0);
    _ticks(behind, 0.2);
    expect(behind.snackBody.vx.abs(), lessThan(1));
  });

  test('falling off the world is a gentle loss, never a win', () {
    final sim = GameSim(
      _level(
        ropes: const [RopeDef(V(180, 60), 140)],
        friend: const V(330, 300),
        blocks: const [],
      ),
    );
    sim.cut(0);
    _ticks(sim, 3);
    expect(sim.status, SimStatus.lost);
    expect(sim.events.map((e) => e.kind), contains(Ev.lost));
    // Nothing reacts once the round is over.
    expect(sim.cut(0), isFalse);
    expect(sim.tap(180, 300), isNull);
  });

  test('the friend eating releases balloons and vines', () {
    final sim = GameSim(
      _level(
        start: const V(180, 420),
        ropes: const [RopeDef(V(180, 300), 120)],
        balloons: const [BalloonDef(length: 60)],
        friend: const V(180, 420),
      ),
    );
    sim.tick();
    expect(sim.status, SimStatus.won);
    expect(sim.balloons.single.released, isTrue);
    expect(sim.ropes.single.intact, isFalse);
    expect(sim.snackBody.active, isFalse);
    // The balloon drifts away after the munch.
    final y = sim.world.particles[sim.balloons.single.particle].y;
    _ticks(sim, 1);
    expect(sim.world.particles[sim.balloons.single.particle].y, lessThan(y));
  });
}
