import 'dart:math' as math;

/// Result of a circle-vs-shape query: the push-out normal (unit, pointing
/// from the shape towards the circle), the penetration depth and the contact
/// point on the shape's surface. Reused, never allocated per query.
class Hit {
  double nx = 0;
  double ny = 0;
  double depth = 0;
  double px = 0;
  double py = 0;
}

/// Static collision shape (ground, planks, mushroom caps…). Pure Dart and
/// allocation free: queries write into a caller-owned [Hit].
abstract class Shape {
  Shape({this.restitution = 0.2, this.friction = 0.1, this.bounce = 0});

  /// Fraction of the normal speed kept after an impact (0 = dead stop).
  final double restitution;

  /// Coulomb-like friction factor for the tangential speed.
  final double friction;

  /// Minimum outgoing normal speed (bouncy mushrooms); 0 = none.
  final double bounce;

  /// Disabled shapes (removed planks) are skipped by the solver.
  bool enabled = true;

  /// Whether a circle at ([x], [y]) with radius [r] overlaps the shape;
  /// fills [out] when it does.
  bool collide(double x, double y, double r, Hit out);

  /// Distance from the point to the shape's surface (negative inside).
  double distance(double x, double y);
}

/// A segment with thickness: logs, branches, round-ended ledges.
class Capsule extends Shape {
  Capsule(
    this.ax,
    this.ay,
    this.bx,
    this.by,
    this.radius, {
    super.restitution,
    super.friction,
    super.bounce,
  });

  final double ax;
  final double ay;
  final double bx;
  final double by;
  final double radius;

  @override
  bool collide(double x, double y, double r, Hit out) {
    final dx = bx - ax;
    final dy = by - ay;
    final len2 = dx * dx + dy * dy;
    var t = len2 == 0 ? 0.0 : ((x - ax) * dx + (y - ay) * dy) / len2;
    if (t < 0) t = 0;
    if (t > 1) t = 1;
    final cx = ax + dx * t;
    final cy = ay + dy * t;
    final ex = x - cx;
    final ey = y - cy;
    final d2 = ex * ex + ey * ey;
    final reach = r + radius;
    if (d2 >= reach * reach) return false;
    final d = math.sqrt(d2);
    if (d > 1e-9) {
      out.nx = ex / d;
      out.ny = ey / d;
    } else {
      // Exactly on the axis: push out along the segment's normal.
      final l = math.sqrt(len2);
      out.nx = l == 0 ? 0 : -dy / l;
      out.ny = l == 0 ? -1 : dx / l;
    }
    out.depth = reach - d;
    out.px = cx + out.nx * radius;
    out.py = cy + out.ny * radius;
    return true;
  }

  @override
  double distance(double x, double y) {
    final dx = bx - ax;
    final dy = by - ay;
    final len2 = dx * dx + dy * dy;
    var t = len2 == 0 ? 0.0 : ((x - ax) * dx + (y - ay) * dy) / len2;
    if (t < 0) t = 0;
    if (t > 1) t = 1;
    final ex = x - (ax + dx * t);
    final ey = y - (ay + dy * t);
    return math.sqrt(ex * ex + ey * ey) - radius;
  }
}

/// A solid disc (mushroom caps, round rocks).
class Disc extends Shape {
  Disc(
    this.cx,
    this.cy,
    this.radius, {
    super.restitution,
    super.friction,
    super.bounce,
  });

  final double cx;
  final double cy;
  final double radius;

  @override
  bool collide(double x, double y, double r, Hit out) {
    final ex = x - cx;
    final ey = y - cy;
    final d2 = ex * ex + ey * ey;
    final reach = r + radius;
    if (d2 >= reach * reach) return false;
    final d = math.sqrt(d2);
    if (d > 1e-9) {
      out.nx = ex / d;
      out.ny = ey / d;
    } else {
      out.nx = 0;
      out.ny = -1;
    }
    out.depth = reach - d;
    out.px = cx + out.nx * radius;
    out.py = cy + out.ny * radius;
    return true;
  }

  @override
  double distance(double x, double y) {
    final ex = x - cx;
    final ey = y - cy;
    return math.sqrt(ex * ex + ey * ey) - radius;
  }
}

/// An oriented box (ground, planks, crates, ledges). [ux], [uy] is the unit
/// direction of the box's local x axis; corners are sharp for collision.
class Box extends Shape {
  Box(
    this.cx,
    this.cy,
    this.hw,
    this.hh, {
    this.ux = 1,
    this.uy = 0,
    super.restitution,
    super.friction,
    super.bounce,
  });

  /// A box rotated by [angle] radians (trigonometry only at build time).
  factory Box.rotated(
    double cx,
    double cy,
    double hw,
    double hh,
    double angle, {
    double restitution = 0.2,
    double friction = 0.1,
    double bounce = 0,
  }) => Box(
    cx,
    cy,
    hw,
    hh,
    ux: angle == 0 ? 1 : math.cos(angle),
    uy: angle == 0 ? 0 : math.sin(angle),
    restitution: restitution,
    friction: friction,
    bounce: bounce,
  );

  final double cx;
  final double cy;
  final double hw;
  final double hh;
  final double ux;
  final double uy;

  @override
  bool collide(double x, double y, double r, Hit out) =>
      collideBox(cx, cy, hw, hh, ux, uy, x, y, r, out);

  @override
  double distance(double x, double y) {
    final dx = x - cx;
    final dy = y - cy;
    final lx = dx * ux + dy * uy;
    final ly = -dx * uy + dy * ux;
    final ox = lx.abs() - hw;
    final oy = ly.abs() - hh;
    final qx = ox > 0 ? ox : 0.0;
    final qy = oy > 0 ? oy : 0.0;
    final outside = math.sqrt(qx * qx + qy * qy);
    final inside = math.min(math.max(ox, oy), 0.0);
    return outside + inside;
  }
}

/// Circle vs oriented box; shared by [Box] and the see-saw [Lever].
bool collideBox(
  double cx,
  double cy,
  double hw,
  double hh,
  double ux,
  double uy,
  double x,
  double y,
  double r,
  Hit out,
) {
  final dx = x - cx;
  final dy = y - cy;
  // Into the box's local frame.
  final lx = dx * ux + dy * uy;
  final ly = -dx * uy + dy * ux;
  if (lx.abs() >= hw + r || ly.abs() >= hh + r) return false;
  var qx = lx;
  var qy = ly;
  if (qx < -hw) qx = -hw;
  if (qx > hw) qx = hw;
  if (qy < -hh) qy = -hh;
  if (qy > hh) qy = hh;
  double lnx;
  double lny;
  if (qx != lx || qy != ly) {
    // Centre outside the box: closest point on the boundary.
    final ex = lx - qx;
    final ey = ly - qy;
    final d2 = ex * ex + ey * ey;
    if (d2 >= r * r) return false;
    final d = math.sqrt(d2);
    lnx = ex / d;
    lny = ey / d;
    out.depth = r - d;
  } else {
    // Centre inside: leave through the nearest face.
    final px = hw - lx.abs();
    final py = hh - ly.abs();
    if (px < py) {
      lnx = lx < 0 ? -1 : 1;
      lny = 0;
      qx = lnx * hw;
      out.depth = r + px;
    } else {
      lnx = 0;
      lny = ly < 0 ? -1 : 1;
      qy = lny * hh;
      out.depth = r + py;
    }
  }
  // Back to world space.
  out.nx = lnx * ux - lny * uy;
  out.ny = lnx * uy + lny * ux;
  out.px = cx + qx * ux - qy * uy;
  out.py = cy + qx * uy + qy * ux;
  return true;
}
