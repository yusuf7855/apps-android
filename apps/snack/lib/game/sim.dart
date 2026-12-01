import 'dart:math' as math;

import '../physics/shapes.dart';
import '../physics/world.dart';
import 'level.dart';

/// Snack body.
const double kSnackRadius = 20;
const double kSnackMass = 1;
const double kSnackFriction = 0.1;

/// The friend eats the snack once its centre comes this close to the mouth
/// (generous: a near miss on the friend's perch still counts).
const double kMouthRadius = 40;

/// The snack picks a star up within this distance of its centre.
const double kStarReach = 34;

/// Rope links are about this long.
const double kRopeLink = 11;

/// Upward force of one balloon (the snack weighs kGravity).
const double kBalloonLift = 1400;
const double kBalloonRadius = 22;
const double kBigBalloonRadius = 30;

/// Upward force on a snack caught in a bubble, and its air drag there.
const double kBubbleLift = 1250;
const double kBubbleDrag = 2.2;

/// Cosine of the half-angle of a puff cloud's breeze.
const double kPuffCone = 0.35;

/// Air drag of the snack in flight and while hanging from a vine.
const double kAirDrag = 0.05;
const double kSwingDrag = 0.6;

/// Steps run before the level starts, with the snack and stones held in
/// place, so ropes hang and balloons float naturally on the first frame.
const int kPrerollSteps = 90;

/// Outside these bounds the snack is lost.
const double kLostLeft = -70;
const double kLostRight = kWorldWidth + 70;
const double kLostTop = -110;
const double kLostBottom = kWorldHeight + 90;

enum SimStatus { playing, won, lost }

/// Something that happened in a step, for sounds, particles and haptics.
enum Ev {
  cut,
  pop,
  remove,
  puff,
  bounce,
  boing,
  thud,
  slam,
  star,
  bubble,
  burst,
  eaten,
  lost,
}

class SimEvent {
  const SimEvent(
    this.kind,
    this.x,
    this.y, {
    this.strength = 0,
    this.index = -1,
  });
  final Ev kind;
  final double x;
  final double y;

  /// Impact speed (bounce/thud/slam) in units per second.
  final double strength;
  final int index;

  @override
  String toString() => '${kind.name}#$index';
}

class SimRope {
  SimRope(this.def, this.points, this.holder, this.seg);
  final RopeDef def;

  /// Particle indices from the pin (pinned) to the last free node; the
  /// held body ([holder]) follows the last one.
  final List<int> points;
  final int holder;
  final double seg;
  final links = <Link>[];
  final tethers = <Tether>[];

  /// Link index that was cut (links[i] joins points[i] and the next point;
  /// the last link joins the holder), or -1 while intact.
  int cutLink = -1;
  double cutTime = 0;
  bool get intact => cutLink < 0;
}

class SimBalloon {
  SimBalloon(this.def, this.particle, this.holder, this.leash);
  final BalloonDef def;
  final int particle;
  final int holder;
  final Tether leash;
  bool popped = false;
  double poppedAt = 0;

  /// Let go (the friend ate the snack): drifts up and away.
  bool released = false;
}

class SimBubble {
  SimBubble(this.def) : x = def.x, y = def.y;
  final BubbleDef def;
  double x;
  double y;

  /// The snack is inside.
  bool holding = false;
  bool burst = false;
  double burstAt = 0;
  double caughtAt = 0;
}

class SimBlock {
  SimBlock(this.def, this.shape);
  final BlockDef def;
  final Box shape;
  bool removed = false;
  double removedAt = 0;
}

class SimPuffer {
  SimPuffer(this.def);
  final PufferDef def;
  double lastPuff = -10;
}

class SimStar {
  SimStar(this.pos);
  final V pos;
  bool taken = false;
  double takenAt = 0;
}

/// One play of a level: the physics world plus the game's rules (cutting,
/// popping, stars, the friend's mouth). Deterministic: the same moves at
/// the same steps always give the same result, so solutions can be proven
/// by tests and replayed.
class GameSim {
  GameSim(this.level, {bool preroll = true}) {
    _build();
    if (preroll) _preroll();
  }

  final LevelDef level;
  final world = World();
  final ropes = <SimRope>[];
  final balloons = <SimBalloon>[];
  final bubbles = <SimBubble>[];
  final blocks = <SimBlock>[];
  final puffers = <SimPuffer>[];
  final stars = <SimStar>[];
  final mushrooms = <Disc>[];
  final stoneParticles = <int>[];
  final events = <SimEvent>[];

  /// The friend's perch (a small static ledge under it).
  late final Box perch;
  late final int snack;
  SimStatus status = SimStatus.playing;

  /// Game steps since the level started.
  int step = 0;
  double get time => step * kStep;

  /// Seconds the snack has been lying still.
  double restingFor = 0;

  /// When the snack was eaten / lost.
  double endedAt = 0;

  /// Stuck in a bubble right now.
  SimBubble? get caughtIn {
    for (final b in bubbles) {
      if (b.holding) return b;
    }
    return null;
  }

  Particle get snackBody => world.particles[snack];
  int get starCount => stars.where((s) => s.taken).length;
  bool get over => status != SimStatus.playing;

  void _build() {
    final w = world;
    snack = w.add(
      Particle(
        level.start.x,
        level.start.y,
        radius: kSnackRadius,
        mass: kSnackMass,
        restitution: 0.3,
        friction: kSnackFriction,
        drag: kAirDrag,
      ),
    );
    for (final s in level.stones) {
      stoneParticles.add(
        w.add(
          Particle(
            s.x,
            s.y,
            radius: s.r,
            mass: s.mass,
            restitution: 0.1,
            friction: 0.25,
            drag: 0.05,
          ),
        ),
      );
    }
    for (final b in level.blocks) {
      final shape = Box.rotated(
        b.x,
        b.y,
        b.w / 2,
        b.h / 2,
        b.angle,
        restitution: b.kind == BlockKind.wood ? 0.15 : 0.2,
      );
      blocks.add(SimBlock(b, shape));
      w.shapes.add(shape);
    }
    perch = Box(level.friend.x, level.friend.y + 58, 40, 11);
    w.shapes.add(perch);
    for (final m in level.mushrooms) {
      final disc = Disc(m.x, m.y, m.r, restitution: 0.9, bounce: m.power);
      mushrooms.add(disc);
      w.shapes.add(disc);
    }
    for (final s in level.seesaws) {
      w.levers.add(
        Lever(
          s.x,
          s.y,
          s.halfLength,
          7,
          angle: s.tilt,
          maxAngle: s.maxTilt,
          offset: s.offset,
        ),
      );
    }
    for (final r in level.ropes) {
      _addRope(r);
    }
    for (final b in level.balloons) {
      final holder = b.holds < 0 ? snack : stoneParticles[b.holds];
      final h = w.particles[holder];
      // A big balloon carries a stone (a bit more than its weight).
      final big = b.holds >= 0;
      final p = w.add(
        Particle(
          h.x + b.dx,
          h.y - math.sqrt(math.max(0, b.length * b.length - b.dx * b.dx)),
          radius: big ? kBigBalloonRadius : kBalloonRadius,
          mass: 0.2,
          gravityScale: 0,
          lift: big
              ? kGravity * level.stones[b.holds].mass * 1.15
              : kBalloonLift,
          drag: 14,
          restitution: 0.4,
          friction: 0,
        ),
      );
      final leash = Tether.between(p, holder, b.length);
      w.tethers.add(leash);
      balloons.add(SimBalloon(b, p, holder, leash));
    }
    for (final b in level.bubbles) {
      bubbles.add(SimBubble(b));
    }
    for (final p in level.puffers) {
      puffers.add(SimPuffer(p));
    }
    for (final s in level.stars) {
      stars.add(SimStar(s));
    }
  }

  void _addRope(RopeDef r) {
    final w = world;
    final holder = r.holds < 0 ? snack : stoneParticles[r.holds];
    final h = w.particles[holder];
    final n = math.max(2, (r.length / kRopeLink).ceil());
    final seg = r.length / n;
    final ax = r.anchor.x;
    final ay = r.anchor.y;
    final dx = h.x - ax;
    final dy = h.y - ay;
    final dist = math.sqrt(dx * dx + dy * dy);
    // Slack ropes start along a sagging curve of about the right length.
    final sag = _sagFor(dist, r.length);
    final points = <int>[];
    for (var i = 0; i < n; i++) {
      final t = i / n;
      final p = Particle(
        ax + dx * t,
        ay + dy * t + sag * 4 * t * (1 - t),
        mass: 0.02,
        solid: false,
        drag: 1.2,
      );
      if (i == 0) p.pin();
      points.add(w.add(p));
    }
    final rope = SimRope(r, points, holder, seg);
    for (var i = 0; i < n - 1; i++) {
      final l = Link(points[i], points[i + 1], seg);
      rope.links.add(l);
      w.links.add(l);
    }
    // The held body drives the rope's end; the rope never pulls it…
    final end = Link(holder, points[n - 1], seg, oneWay: true);
    rope.links.add(end);
    w.links.add(end);
    // …the rope holds it with a tether to the pin instead (and keeps every
    // node within reach of the pin, so ropes never stretch).
    for (var i = 1; i < n; i++) {
      final t = Tether.toPoint(points[i], ax, ay, seg * i);
      rope.tethers.add(t);
      w.tethers.add(t);
    }
    final hold = Tether.toPoint(holder, ax, ay, r.length);
    rope.tethers.add(hold);
    w.tethers.add(hold);
    ropes.add(rope);
  }

  /// Sag of a parabola of chord [d] whose arc is about [len] long.
  static double _sagFor(double d, double len) {
    if (len <= d) return 0;
    double arc(double s) {
      // Arc length of y = 4 s t (1 - t) over a chord d, by sampling.
      var total = 0.0;
      var lx = 0.0;
      var ly = 0.0;
      for (var i = 1; i <= 24; i++) {
        final t = i / 24;
        final x = d * t;
        final y = 4 * s * t * (1 - t);
        total += math.sqrt((x - lx) * (x - lx) + (y - ly) * (y - ly));
        lx = x;
        ly = y;
      }
      return total;
    }

    var lo = 0.0;
    var hi = len;
    for (var i = 0; i < 30; i++) {
      final mid = (lo + hi) / 2;
      if (arc(mid) < len) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    return lo;
  }

  void _preroll() {
    final held = level.settle ? const <int>[] : [snack, ...stoneParticles];
    final masses = [for (final i in held) world.particles[i].invMass];
    for (final i in held) {
      world.particles[i].pin();
    }
    for (var i = 0; i < kPrerollSteps; i++) {
      world.step();
    }
    for (var k = 0; k < held.length; k++) {
      final p = world.particles[held[k]];
      p.invMass = masses[k];
      p.px = p.x;
      p.py = p.y;
    }
    for (final p in world.particles) {
      p.impact = 0;
      if (level.settle) {
        p.vx = 0;
        p.vy = 0;
      }
    }
    for (final l in world.levers) {
      l.omega = 0;
    }
  }

  /// Advances the game by one fixed step.
  void tick() {
    if (status != SimStatus.playing) {
      // Released balloons, cut vines and a lost snack keep moving.
      world.step();
      step++;
      return;
    }
    _updateBubbles();
    _updateDrag();
    world.step();
    step++;
    _afterStep();
  }

  /// A snack swinging on a vine calms down within a few seconds (kinder
  /// timing for small players); in free flight it barely slows.
  void _updateDrag() {
    final s = snackBody;
    if (caughtIn != null) return;
    var hanging = false;
    for (final r in ropes) {
      if (r.intact && r.holder == snack) hanging = true;
    }
    s.drag = hanging ? kSwingDrag : kAirDrag;
  }

  void _updateBubbles() {
    final s = snackBody;
    for (final b in bubbles) {
      if (b.burst) continue;
      if (b.holding) {
        b.x = s.x;
        b.y = s.y;
        if (s.y < 14) {
          // Floated to the top of the sky: pop, let it fall again.
          _burst(b);
        }
        continue;
      }
      if (caughtIn != null) continue;
      final dx = s.x - b.x;
      final dy = s.y - b.y;
      if (dx * dx + dy * dy < (b.def.r + 4) * (b.def.r + 4)) {
        b.holding = true;
        b.caughtAt = time;
        s.lift = kBubbleLift;
        s.drag = kBubbleDrag;
        s.radius = b.def.r;
        s.friction = 0;
        // Caught softly: most of the fall is absorbed.
        s.vx *= 0.35;
        s.vy *= 0.2;
        events.add(SimEvent(Ev.bubble, b.x, b.y, index: bubbles.indexOf(b)));
      }
    }
  }

  void _afterStep() {
    final s = snackBody;
    // Impacts → sounds and squash.
    for (final i in [snack, ...stoneParticles]) {
      final p = world.particles[i];
      if (p.impact > 0) {
        final shape = p.impactShape;
        final boing = shape is Disc && shape.bounce > 0;
        if (boing) {
          events.add(
            SimEvent(
              Ev.boing,
              p.x,
              p.y,
              strength: p.impact,
              index: mushrooms.indexOf(shape),
            ),
          );
        } else if (p.impact > 120) {
          events.add(
            SimEvent(
              i == snack ? Ev.bounce : Ev.thud,
              p.x,
              p.y,
              strength: p.impact,
              index: i,
            ),
          );
        }
        p.impact = 0;
      }
    }
    for (final l in world.levers) {
      if (l.slam > 0) {
        events.add(SimEvent(Ev.slam, l.cx, l.cy, strength: l.slam));
      }
    }
    // Stars.
    for (var i = 0; i < stars.length; i++) {
      final st = stars[i];
      if (st.taken) continue;
      final dx = s.x - st.pos.x;
      final dy = s.y - st.pos.y;
      if (dx * dx + dy * dy < kStarReach * kStarReach) {
        st.taken = true;
        st.takenAt = time;
        events.add(SimEvent(Ev.star, st.pos.x, st.pos.y, index: i));
      }
    }
    // The friend's mouth.
    final mx = s.x - level.friend.x;
    final my = s.y - level.friend.y;
    if (mx * mx + my * my < kMouthRadius * kMouthRadius) {
      _eaten();
      return;
    }
    if (s.x < kLostLeft ||
        s.x > kLostRight ||
        s.y < kLostTop ||
        s.y > kLostBottom) {
      status = SimStatus.lost;
      endedAt = time;
      events.add(SimEvent(Ev.lost, s.x, s.y));
      return;
    }
    final speed2 = s.vx * s.vx + s.vy * s.vy;
    restingFor = speed2 < 36 ? restingFor + kStep : 0;
  }

  void _eaten() {
    status = SimStatus.won;
    endedAt = time;
    final s = snackBody;
    events.add(SimEvent(Ev.eaten, s.x, s.y, index: starCount));
    s.active = false;
    for (final r in ropes) {
      if (r.intact && r.holder == snack) _cutRope(r, r.links.length - 1);
    }
    for (final b in balloons) {
      if (!b.popped && b.holder == snack) {
        b.released = true;
        b.leash.enabled = false;
      }
    }
    for (final b in bubbles) {
      if (b.holding) {
        b.holding = false;
        b.burst = true;
        b.burstAt = time;
      }
    }
  }

  // ---------------------------------------------------------------------
  // Player actions. Each returns whether it did something.

  bool perform(Move m) => switch (m.act) {
    Act.cut => cut(m.index),
    Act.pop => pop(m.index),
    Act.remove => remove(m.index),
    Act.puff => puff(m.index),
    Act.burst => burst(m.index),
  };

  /// Cuts rope [i] in the middle.
  bool cut(int i, {int? link}) {
    if (over || i < 0 || i >= ropes.length) return false;
    final r = ropes[i];
    if (!r.intact) return false;
    _cutRope(r, link ?? (r.links.length ~/ 2));
    events.add(
      SimEvent(Ev.cut, _linkX(r, r.cutLink), _linkY(r, r.cutLink), index: i),
    );
    return true;
  }

  void _cutRope(SimRope r, int link) {
    r.cutLink = link;
    r.cutTime = time;
    r.links[link].enabled = false;
    // Nodes past the cut (and the held body) are no longer held by the pin.
    for (var k = 0; k < r.tethers.length; k++) {
      // tethers[k] holds points[k + 1]; the last one holds the body.
      if (k + 1 > link) r.tethers[k].enabled = false;
    }
  }

  double _linkX(SimRope r, int link) {
    final a = world.particles[r.points[link]];
    final b = world
        .particles[link + 1 < r.points.length ? r.points[link + 1] : r.holder];
    return (a.x + b.x) / 2;
  }

  double _linkY(SimRope r, int link) {
    final a = world.particles[r.points[link]];
    final b = world
        .particles[link + 1 < r.points.length ? r.points[link + 1] : r.holder];
    return (a.y + b.y) / 2;
  }

  bool pop(int i) {
    if (over || i < 0 || i >= balloons.length) return false;
    final b = balloons[i];
    if (b.popped || b.released) return false;
    b.popped = true;
    b.poppedAt = time;
    b.leash.enabled = false;
    final p = world.particles[b.particle];
    p.active = false;
    events.add(SimEvent(Ev.pop, p.x, p.y, index: i));
    return true;
  }

  bool remove(int i) {
    if (over || i < 0 || i >= blocks.length) return false;
    final b = blocks[i];
    if (!b.def.removable || b.removed) return false;
    b.removed = true;
    b.removedAt = time;
    b.shape.enabled = false;
    events.add(SimEvent(Ev.remove, b.def.x, b.def.y, index: i));
    return true;
  }

  bool puff(int i) {
    if (over || i < 0 || i >= puffers.length) return false;
    final pf = puffers[i];
    if (time - pf.lastPuff < 0.35) return false;
    pf.lastPuff = time;
    final d = pf.def;
    for (final idx in [
      snack,
      ...stoneParticles,
      for (final b in balloons) b.particle,
    ]) {
      final p = world.particles[idx];
      if (!p.active || p.pinned) continue;
      final ex = p.x - d.x;
      final ey = p.y - d.y;
      final dist = math.sqrt(ex * ex + ey * ey);
      if (dist > d.range + p.radius) continue;
      // Within a wide cone (about 70° each side) in front of the cloud.
      if (dist > 1e-6 && (ex * d.dx + ey * d.dy) / dist < kPuffCone) continue;
      final falloff = 1 - 0.5 * math.min(1.0, dist / d.range);
      final heavy = p.invMass < 0.5 ? 0.45 : 1.0;
      p.vx += d.dx * d.power * falloff * heavy;
      p.vy += d.dy * d.power * falloff * heavy;
    }
    events.add(SimEvent(Ev.puff, d.x, d.y, index: i));
    return true;
  }

  bool burst(int i) {
    if (over || i < 0 || i >= bubbles.length) return false;
    final b = bubbles[i];
    if (b.burst) return false;
    _burst(b);
    return true;
  }

  void _burst(SimBubble b) {
    final wasHolding = b.holding;
    b.burst = true;
    b.burstAt = time;
    b.holding = false;
    if (wasHolding) {
      final s = snackBody;
      s.lift = 0;
      s.drag = kAirDrag;
      s.radius = kSnackRadius;
      s.friction = kSnackFriction;
    }
    events.add(SimEvent(Ev.burst, b.x, b.y, index: bubbles.indexOf(b)));
  }

  /// A swipe from (x0, y0) to (x1, y1) cuts every intact rope it crosses.
  /// Returns how many ropes were cut.
  int swipe(double x0, double y0, double x1, double y1) {
    if (over) return 0;
    var count = 0;
    for (var i = 0; i < ropes.length; i++) {
      final r = ropes[i];
      if (!r.intact) continue;
      for (var k = 0; k < r.links.length; k++) {
        final a = world.particles[r.points[k]];
        final b = world
            .particles[k + 1 < r.points.length ? r.points[k + 1] : r.holder];
        if (_segmentsCross(x0, y0, x1, y1, a.x, a.y, b.x, b.y)) {
          cut(i, link: k);
          count++;
          break;
        }
      }
    }
    return count;
  }

  /// A tap at (x, y): pops the bubble or balloon under it, puffs a cloud,
  /// removes a plank, or (for small fingers) cuts a rope right under it.
  /// Returns what reacted, or null.
  Act? tap(double x, double y) {
    if (over) return null;
    for (var i = 0; i < bubbles.length; i++) {
      final b = bubbles[i];
      if (b.burst) continue;
      if (_near(x, y, b.x, b.y, b.def.r + 18)) {
        return burst(i) ? Act.burst : null;
      }
    }
    var best = -1;
    var bestD = double.infinity;
    for (var i = 0; i < balloons.length; i++) {
      final b = balloons[i];
      if (b.popped || b.released) continue;
      final p = world.particles[b.particle];
      final d = _dist(x, y, p.x, p.y);
      if (d < p.radius + 18 && d < bestD) {
        best = i;
        bestD = d;
      }
    }
    if (best >= 0) return pop(best) ? Act.pop : null;
    for (var i = 0; i < puffers.length; i++) {
      final p = puffers[i].def;
      if (_near(x, y, p.x, p.y, 42)) return puff(i) ? Act.puff : null;
    }
    for (var i = 0; i < blocks.length; i++) {
      final b = blocks[i];
      if (!b.def.removable || b.removed) continue;
      if (b.shape.distance(x, y) < 16) return remove(i) ? Act.remove : null;
    }
    for (var i = 0; i < ropes.length; i++) {
      final r = ropes[i];
      if (!r.intact) continue;
      for (var k = 0; k < r.links.length; k++) {
        final a = world.particles[r.points[k]];
        final b = world
            .particles[k + 1 < r.points.length ? r.points[k + 1] : r.holder];
        if (Capsule(a.x, a.y, b.x, b.y, 0).distance(x, y) < 12) {
          cut(i, link: k);
          return Act.cut;
        }
      }
    }
    return null;
  }

  static double _dist(double ax, double ay, double bx, double by) {
    final dx = ax - bx;
    final dy = ay - by;
    return math.sqrt(dx * dx + dy * dy);
  }

  static bool _near(double ax, double ay, double bx, double by, double r) =>
      _dist(ax, ay, bx, by) < r;

  static bool _segmentsCross(
    double ax,
    double ay,
    double bx,
    double by,
    double cx,
    double cy,
    double dx,
    double dy,
  ) {
    double orient(
      double px,
      double py,
      double qx,
      double qy,
      double rx,
      double ry,
    ) => (qx - px) * (ry - py) - (qy - py) * (rx - px);
    final o1 = orient(ax, ay, bx, by, cx, cy);
    final o2 = orient(ax, ay, bx, by, dx, dy);
    final o3 = orient(cx, cy, dx, dy, ax, ay);
    final o4 = orient(cx, cy, dx, dy, bx, by);
    return (o1 > 0) != (o2 > 0) && (o3 > 0) != (o4 > 0);
  }

  /// Runs [moves] (sorted by time) until the level ends or [seconds] pass.
  /// Used by tests, tools and the demo replay.
  void run(List<Move> moves, {double seconds = 15}) {
    var next = 0;
    final limit = (seconds * kStepsPerSecond).round();
    while (step < limit && status == SimStatus.playing) {
      while (next < moves.length &&
          (moves[next].t * kStepsPerSecond).round() <= step) {
        perform(moves[next]);
        next++;
      }
      tick();
    }
  }
}
