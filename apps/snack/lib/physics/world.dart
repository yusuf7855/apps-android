import 'dart:math' as math;
import 'dart:typed_data';

import 'shapes.dart';

/// Fixed simulation step: every platform runs the same 120 steps per
/// second whatever its frame rate, so the same inputs give the same result.
const double kStep = 1 / 120;
const int kStepsPerSecond = 120;

/// Downward acceleration in world units per second² (the world is 360
/// units wide, so a fall across the screen takes about a second).
const double kGravity = 1000;

/// Speed limit: keeps every circle from moving more than its own radius
/// in one step, so nothing can tunnel through a plank.
const double kMaxSpeed = 1400;

/// A point mass, optionally a solid circle. Positions use the
/// position-based-dynamics scheme: [px], [py] is where the particle was at
/// the start of the current step and velocity is derived from the move.
class Particle {
  Particle(
    this.x,
    this.y, {
    this.radius = 0,
    double mass = 1,
    this.solid = true,
    this.restitution = 0.25,
    this.friction = 0.1,
    this.gravityScale = 1,
    this.lift = 0,
    this.drag = 0.04,
  }) : px = x,
       py = y,
       invMass = mass <= 0 ? 0 : 1 / mass;

  double x;
  double y;
  double px;
  double py;
  double vx = 0;
  double vy = 0;
  double invMass;
  double radius;

  /// Solid particles collide with shapes, levers and each other; rope
  /// nodes are not solid (ropes pass through everything, like vines).
  bool solid;
  double restitution;
  double friction;
  double gravityScale;

  /// Upward force (balloons, bubbles), in mass × units/s².
  double lift;

  /// Air resistance: fraction of the velocity lost per second.
  double drag;

  /// Inactive particles (popped balloons, eaten snack) are frozen and
  /// ignored by every constraint.
  bool active = true;

  /// Strongest contact of the current step, for restitution and friction.
  Shape? contact;
  double cnx = 0;
  double cny = 0;
  double preVx = 0;
  double preVy = 0;

  /// Normal speed of the last impact (for sounds and squash), reset by the
  /// game each step.
  double impact = 0;
  Shape? impactShape;

  /// Whether the particle touched anything solid during the last step.
  bool touching = false;

  bool get pinned => invMass == 0;

  void pin() {
    invMass = 0;
    vx = 0;
    vy = 0;
  }
}

/// Equality distance constraint (a rope segment: a stiff stick between two
/// free joints). A [oneWay] link only moves [b]: the end of a rope follows
/// the snack without ever pulling it (the rope's hold on the snack is its
/// [Tether]), so where a rope is cut never changes the snack's flight.
class Link {
  Link(this.a, this.b, this.rest, {this.oneWay = false});

  final int a;
  final int b;
  final double rest;
  final bool oneWay;
  bool enabled = true;
}

/// Inequality distance constraint: particle [p] stays within [max] of a
/// fixed point (long-range attachment of a rope to its pin, which keeps
/// pinned ropes from stretching) or of another particle [other] (a
/// balloon's string).
class Tether {
  Tether.toPoint(this.p, this.ax, this.ay, this.max) : other = -1;
  Tether.between(this.p, this.other, this.max) : ax = 0, ay = 0;

  final int p;
  final int other;
  final double ax;
  final double ay;
  double max;
  bool enabled = true;
}

/// A see-saw plank rotating about the pivot [cx], [cy]. The plank's centre
/// sits [offset] along it from the pivot (a longer arm throws further).
/// Its orientation is kept as a unit vector (no trigonometry while
/// stepping, which keeps runs bit-identical); [limit] is the sine of the
/// largest tilt.
class Lever {
  Lever(
    this.cx,
    this.cy,
    this.hw,
    this.hh, {
    required double angle,
    required double maxAngle,
    this.offset = 0,
    double inertia = 600,
    this.damping = 1.5,
  }) : ux = math.cos(angle),
       uy = math.sin(angle),
       limit = math.sin(maxAngle),
       limitCos = math.cos(maxAngle),
       invInertia = 1 / inertia {
    pux = ux;
    puy = uy;
  }

  final double cx;
  final double cy;
  final double hw;
  final double hh;
  final double offset;
  double ux;
  double uy;
  double pux = 1;
  double puy = 0;

  /// Angular velocity in radians per second.
  double omega = 0;
  final double limit;
  final double limitCos;
  final double invInertia;
  final double damping;

  /// Set when the plank slams into its stop this step (for sound/shake).
  double slam = 0;

  void rotate(double dAngle) {
    // Small-angle rotation + renormalisation (only + - * / sqrt).
    final nx = ux - uy * dAngle;
    final ny = uy + ux * dAngle;
    final l = math.sqrt(nx * nx + ny * ny);
    ux = nx / l;
    uy = ny / l;
  }

  void clamp() {
    if (uy > limit) {
      ux = limitCos;
      uy = limit;
    } else if (uy < -limit) {
      ux = limitCos;
      uy = -limit;
    }
  }

  /// Point at [t] along the plank's top surface (from the pivot).
  double topX(double t) => cx + ux * t + uy * hh;
  double topY(double t) => cy + uy * t - ux * hh;

  /// The plank's centre.
  double get mx => cx + ux * offset;
  double get my => cy + uy * offset;

  /// Small end stops on top of both ends keep a resting snack on the plank.
  static const lipHalfW = 4.0;
  static const lipHalfH = 4.5;

  /// Circle vs the plank and its end stops; [out] gets the deepest hit.
  bool collide(double x, double y, double r, Hit out, Hit tmp) {
    var found = false;
    if (collideBox(mx, my, hw, hh, ux, uy, x, y, r, tmp)) {
      _copy(tmp, out);
      found = true;
    }
    for (var side = -1.0; side <= 1.0; side += 2.0) {
      final lx = offset + side * (hw - lipHalfW);
      const ly = -(lipHalfH);
      final ox = lx * ux - (ly - hh) * uy;
      final oy = lx * uy + (ly - hh) * ux;
      if (collideBox(
            cx + ox,
            cy + oy,
            lipHalfW,
            lipHalfH,
            ux,
            uy,
            x,
            y,
            r,
            tmp,
          ) &&
          (!found || tmp.depth > out.depth)) {
        _copy(tmp, out);
        found = true;
      }
    }
    return found;
  }

  static void _copy(Hit from, Hit to) {
    to.nx = from.nx;
    to.ny = from.ny;
    to.depth = from.depth;
    to.px = from.px;
    to.py = from.py;
  }
}

/// The physics world: particles, constraints, static shapes and levers,
/// stepped with a fixed time step. Deterministic: lists are iterated in
/// order, there is no randomness and nothing depends on frame time.
class World {
  World({this.iterations = 12});

  final int iterations;
  final particles = <Particle>[];
  final links = <Link>[];
  final tethers = <Tether>[];
  final shapes = <Shape>[];
  final levers = <Lever>[];

  /// Steps taken so far.
  int steps = 0;

  final _hit = Hit();
  final _tmp = Hit();

  int add(Particle p) {
    particles.add(p);
    return particles.length - 1;
  }

  /// Advances the world by one [kStep].
  void step() {
    const dt = kStep;
    for (final p in particles) {
      p.contact = null;
      p.touching = false;
      if (!p.active || p.pinned) continue;
      p.px = p.x;
      p.py = p.y;
      // Drag first, on the velocity the particle actually has (a light
      // balloon held by its string must not lose its lift to drag).
      if (p.drag > 0) {
        final k = 1 - p.drag * dt;
        p.vx *= k;
        p.vy *= k;
      }
      p.vy += (kGravity * p.gravityScale - p.lift * p.invMass) * dt;
      final s2 = p.vx * p.vx + p.vy * p.vy;
      if (s2 > kMaxSpeed * kMaxSpeed) {
        final k = kMaxSpeed / math.sqrt(s2);
        p.vx *= k;
        p.vy *= k;
      }
      p.preVx = p.vx;
      p.preVy = p.vy;
      p.x += p.vx * dt;
      p.y += p.vy * dt;
    }
    for (final l in levers) {
      l.pux = l.ux;
      l.puy = l.uy;
      l.omega *= 1 - l.damping * dt;
      l.rotate(l.omega * dt);
      l.clamp();
      l.slam = 0;
    }

    for (var it = 0; it < iterations; it++) {
      _solveLinks();
      _solveTethers();
      _solveCollisions();
    }

    for (final p in particles) {
      if (!p.active || p.pinned) continue;
      p.vx = (p.x - p.px) / dt;
      p.vy = (p.y - p.py) / dt;
      final c = p.contact;
      if (c != null) _respond(p, c);
    }
    for (final l in levers) {
      final cross = l.pux * l.uy - l.puy * l.ux;
      final omega = cross / dt;
      // Hitting a stop: report how hard, for sound and screen shake.
      final atStop = l.uy.abs() >= l.limit - 1e-9;
      if (atStop && l.omega.abs() > 1.2 && omega.abs() < l.omega.abs() * 0.5) {
        l.slam = l.omega.abs();
      }
      l.omega = omega;
    }
    steps++;
  }

  void _solveLinks() {
    final ps = particles;
    for (final l in links) {
      if (!l.enabled) continue;
      final a = ps[l.a];
      final b = ps[l.b];
      if (!a.active || !b.active) continue;
      final wa = l.oneWay ? 0.0 : a.invMass;
      final w = wa + b.invMass;
      if (w == 0) continue;
      final dx = b.x - a.x;
      final dy = b.y - a.y;
      final d = math.sqrt(dx * dx + dy * dy);
      if (d < 1e-9) continue;
      final k = (d - l.rest) / (d * w);
      a.x += dx * k * wa;
      a.y += dy * k * wa;
      b.x -= dx * k * b.invMass;
      b.y -= dy * k * b.invMass;
    }
  }

  void _solveTethers() {
    final ps = particles;
    for (final t in tethers) {
      if (!t.enabled) continue;
      final p = ps[t.p];
      if (!p.active) continue;
      if (t.other < 0) {
        if (p.pinned) continue;
        final dx = p.x - t.ax;
        final dy = p.y - t.ay;
        final d2 = dx * dx + dy * dy;
        if (d2 <= t.max * t.max) continue;
        final d = math.sqrt(d2);
        final k = t.max / d;
        p.x = t.ax + dx * k;
        p.y = t.ay + dy * k;
      } else {
        final o = ps[t.other];
        if (!o.active) continue;
        final w = p.invMass + o.invMass;
        if (w == 0) continue;
        final dx = p.x - o.x;
        final dy = p.y - o.y;
        final d2 = dx * dx + dy * dy;
        if (d2 <= t.max * t.max) continue;
        final d = math.sqrt(d2);
        final k = (d - t.max) / (d * w);
        p.x -= dx * k * p.invMass;
        p.y -= dy * k * p.invMass;
        o.x += dx * k * o.invMass;
        o.y += dy * k * o.invMass;
      }
    }
  }

  void _solveCollisions() {
    final ps = particles;
    final hit = _hit;
    final n = ps.length;
    for (var i = 0; i < n; i++) {
      final p = ps[i];
      if (!p.active || !p.solid || p.pinned) continue;
      for (final s in shapes) {
        if (!s.enabled) continue;
        if (!s.collide(p.x, p.y, p.radius, hit)) continue;
        p.x += hit.nx * hit.depth;
        p.y += hit.ny * hit.depth;
        _touch(p, s, hit.nx, hit.ny);
      }
      for (final l in levers) {
        if (!l.collide(p.x, p.y, p.radius, hit, _tmp)) continue;
        // Share the correction between the particle and the plank's
        // rotation (generalised inverse mass at the contact point).
        final rx = hit.px - l.cx;
        final ry = hit.py - l.cy;
        final rn = rx * hit.ny - ry * hit.nx;
        final wl = rn * rn * l.invInertia;
        final lambda = hit.depth / (p.invMass + wl);
        p.x += hit.nx * lambda * p.invMass;
        p.y += hit.ny * lambda * p.invMass;
        l.rotate(-lambda * rn * l.invInertia);
        l.clamp();
        p.touching = true;
      }
      // Other solid circles (balloons, stones, the snack).
      for (var j = i + 1; j < n; j++) {
        final o = ps[j];
        if (!o.active || !o.solid) continue;
        final dx = o.x - p.x;
        final dy = o.y - p.y;
        final reach = p.radius + o.radius;
        final d2 = dx * dx + dy * dy;
        if (d2 >= reach * reach) continue;
        final w = p.invMass + o.invMass;
        if (w == 0) continue;
        final d = math.sqrt(d2);
        final nx = d > 1e-9 ? dx / d : 0.0;
        final ny = d > 1e-9 ? dy / d : 1.0;
        final k = (reach - d) / w;
        p.x -= nx * k * p.invMass;
        p.y -= ny * k * p.invMass;
        o.x += nx * k * o.invMass;
        o.y += ny * k * o.invMass;
        p.touching = true;
        o.touching = true;
      }
    }
  }

  void _touch(Particle p, Shape s, double nx, double ny) {
    p.touching = true;
    p.contact = s;
    p.cnx = nx;
    p.cny = ny;
  }

  /// Velocity pass: bounce off what the particle hit (restitution, and the
  /// minimum launch speed of bouncy shapes), then friction.
  void _respond(Particle p, Shape s) {
    final nx = p.cnx;
    final ny = p.cny;
    final approach = p.preVx * nx + p.preVy * ny; // < 0: moving into it
    final vn = p.vx * nx + p.vy * ny;
    var target = vn;
    if (approach < -40) {
      final e = math.max(p.restitution, s.restitution);
      target = math.max(vn, -approach * e);
      if (s.bounce > 0) target = math.max(target, s.bounce);
      p.impact = -approach;
      p.impactShape = s;
    } else if (s.bounce > 0 && approach < -1) {
      target = math.max(vn, s.bounce);
      p.impact = -approach;
      p.impactShape = s;
    }
    final dvn = target - vn;
    p.vx += nx * dvn;
    p.vy += ny * dvn;
    // Friction on the tangential part, proportional to how hard it pressed.
    final vn2 = p.vx * nx + p.vy * ny;
    final tx = p.vx - nx * vn2;
    final ty = p.vy - ny * vn2;
    final vt = math.sqrt(tx * tx + ty * ty);
    if (vt > 1e-9) {
      // Coulomb: the tangential change is at most mu × the normal change.
      final press = math.max(-approach, 0.0);
      final mu = math.min(p.friction, s.friction);
      final keep = math.max(0.0, 1 - mu * press / vt);
      p.vx = nx * vn2 + tx * keep;
      p.vy = ny * vn2 + ty * keep;
    }
  }

  /// A hash of the complete dynamic state (every bit of every position,
  /// velocity and plank angle), for determinism tests. 30-bit arithmetic,
  /// so it gives the same value on the web.
  int stateHash() {
    final data = ByteData(8);
    var h = 17;
    void mix(double v) {
      data.setFloat64(0, v);
      for (var i = 0; i < 8; i++) {
        h = (h * 31 + data.getUint8(i)) & 0x3fffffff;
      }
    }

    for (final p in particles) {
      mix(p.x);
      mix(p.y);
      mix(p.vx);
      mix(p.vy);
    }
    for (final l in levers) {
      mix(l.ux);
      mix(l.uy);
      mix(l.omega);
    }
    return h;
  }
}
