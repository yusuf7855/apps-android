/// Level data: everything a level is made of, as plain const values (no
/// Flutter imports, so levels can be simulated headless in tests and
/// tools). The world is 360 × 640 units, y pointing down.
library;

const double kWorldWidth = 360;
const double kWorldHeight = 640;

/// A point in world units.
class V {
  const V(this.x, this.y);
  final double x;
  final double y;

  @override
  String toString() => '($x, $y)';
}

/// What the friend gets to eat (a Fluent 3D emoji in assets/art/).
enum Snack {
  apple,
  strawberry,
  cookie,
  banana,
  cherries,
  donut,
  cupcake,
  carrot,
  grapes,
  watermelon,
  candy,
  lollipop,
  peach,
  pear,
  tangerine,
  kiwi,
  blueberries,
  pineapple,
  cheese,
  pretzel,
}

/// How a static block is painted (and how it feels).
enum BlockKind {
  /// Grassy earth (meadow), soft clouds or sand, by world.
  ground,

  /// A wooden plank or crate.
  wood,

  /// Grey stone ledge.
  rock,
}

/// A vine from a fixed pin to the snack (or to stone [holds]).
class RopeDef {
  const RopeDef(this.anchor, this.length, {this.holds = -1});
  final V anchor;
  final double length;

  /// -1: the snack; otherwise the index of the stone it holds.
  final int holds;
}

/// A static block centred at ([x], [y]), [w] × [h], tilted by [angle]
/// radians (clockwise on screen). Removable blocks vanish when tapped.
class BlockDef {
  const BlockDef(
    this.x,
    this.y,
    this.w,
    this.h, {
    this.angle = 0,
    this.kind = BlockKind.ground,
    this.removable = false,
  });
  final double x;
  final double y;
  final double w;
  final double h;
  final double angle;
  final BlockKind kind;
  final bool removable;
}

/// A bouncy mushroom: the cap is a disc centred at ([x], [y]) with radius
/// [r]; anything touching it leaves at [power] units/s or more.
class MushroomDef {
  const MushroomDef(this.x, this.y, {this.r = 28, this.power = 780});
  final double x;
  final double y;
  final double r;
  final double power;
}

/// A balloon tied to the snack (or to stone [holds]), starting [length]
/// above it and [dx] to the side.
class BalloonDef {
  const BalloonDef({
    this.dx = 0,
    this.length = 90,
    this.holds = -1,
    this.color = 0,
  });
  final double dx;
  final double length;
  final int holds;
  final int color;
}

/// A heavy round stone (it can tip a see-saw).
class StoneDef {
  const StoneDef(this.x, this.y, {this.r = 22, this.mass = 3});
  final double x;
  final double y;
  final double r;
  final double mass;
}

/// A see-saw plank pivoting at ([x], [y]). [tilt] is its starting angle
/// (positive: right end down) and [maxTilt] how far it can tip. The plank
/// is centred [offset] to the right of the pivot (negative: to the left),
/// so one arm is longer: the long arm throws.
class SeesawDef {
  const SeesawDef(
    this.x,
    this.y, {
    this.halfLength = 90,
    this.offset = 0,
    this.tilt = 0.3,
    this.maxTilt = 0.3,
  });
  final double x;
  final double y;
  final double halfLength;
  final double offset;
  final double tilt;
  final double maxTilt;
}

/// A puff cloud: tap it and it blows along ([dx], [dy]) (a unit vector),
/// pushing what is within [range] in front of it.
class PufferDef {
  const PufferDef(
    this.x,
    this.y,
    this.dx,
    this.dy, {
    this.range = 170,
    this.power = 430,
  });
  final double x;
  final double y;
  final double dx;
  final double dy;
  final double range;
  final double power;
}

/// A soap bubble floating at ([x], [y]): the snack gets caught inside and
/// rises until the bubble is tapped.
class BubbleDef {
  const BubbleDef(this.x, this.y, {this.r = 32});
  final double x;
  final double y;
  final double r;
}

/// Kinds of player actions (and of scripted solution steps).
enum Act {
  /// Cut rope [index] (swipe across it).
  cut,

  /// Pop balloon [index].
  pop,

  /// Remove block [index] (index into [LevelDef.blocks]).
  remove,

  /// Tap puffer [index].
  puff,

  /// Pop bubble [index].
  burst,
}

/// One step of a scripted solution: do [act] on [index] at [t] seconds.
class Move {
  const Move(this.t, this.act, this.index);
  final double t;
  final Act act;
  final int index;

  @override
  String toString() => '${act.name}($index) @ ${t}s';
}

/// A teaching gesture shown by the pointing hand (no reading needed): do
/// [act] on object [index]. The hand follows the object (a swipe across
/// the rope, a tap on the balloon, plank, cloud or bubble).
class Hint {
  const Hint(this.act, this.index);
  final Act act;
  final int index;
}

class LevelDef {
  const LevelDef({
    required this.snack,
    required this.start,
    required this.friend,
    required this.stars,
    required this.solution,
    this.ropes = const [],
    this.blocks = const [],
    this.mushrooms = const [],
    this.balloons = const [],
    this.stones = const [],
    this.seesaws = const [],
    this.puffers = const [],
    this.bubbles = const [],
    this.hint,
    this.solutionStars = 3,
    this.settle = false,
  });

  final Snack snack;

  /// Where the snack starts.
  final V start;

  /// The friend's mouth. The friend sits on a small perch just below.
  final V friend;
  final List<V> stars;
  final List<RopeDef> ropes;
  final List<BlockDef> blocks;
  final List<MushroomDef> mushrooms;
  final List<BalloonDef> balloons;
  final List<StoneDef> stones;
  final List<SeesawDef> seesaws;
  final List<PufferDef> puffers;
  final List<BubbleDef> bubbles;

  /// A known way to win, proven by the tests.
  final List<Move> solution;

  /// Stars [solution] collects (at least).
  final int solutionStars;
  final Hint? hint;

  /// Let the snack and stones settle (on a plank or see-saw) before the
  /// level starts; otherwise they are held exactly at their start while
  /// ropes and balloons settle.
  final bool settle;
}
