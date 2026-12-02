import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:snack_app/physics/shapes.dart';
import 'package:snack_app/physics/world.dart';

/// A pinned rope of [n] links from (ax, ay) holding a body of mass [mass].
({World world, int body, List<int> nodes, double seg}) _rope({
  double ax = 180,
  double ay = 60,
  double bx = 300,
  double by = 60,
  int n = 14,
  double mass = 1,
}) {
  final w = World();
  final body = w.add(Particle(bx, by, radius: 20, mass: mass));
  final len = math.sqrt((bx - ax) * (bx - ax) + (by - ay) * (by - ay));
  final seg = len / n;
  final nodes = <int>[];
  for (var i = 0; i < n; i++) {
    final t = i / n;
    final p = Particle(
      ax + (bx - ax) * t,
      ay + (by - ay) * t,
      mass: 0.02,
      solid: false,
      drag: 1.2,
    );
    if (i == 0) p.pin();
    nodes.add(w.add(p));
  }
  for (var i = 0; i < n - 1; i++) {
    w.links.add(Link(nodes[i], nodes[i + 1], seg));
  }
  w.links.add(Link(body, nodes[n - 1], seg, oneWay: true));
  for (var i = 1; i < n; i++) {
    w.tethers.add(Tether.toPoint(nodes[i], ax, ay, seg * i));
  }
  w.tethers.add(Tether.toPoint(body, ax, ay, len));
  return (world: w, body: body, nodes: nodes, seg: seg);
}

double _dist(Particle a, double x, double y) =>
    math.sqrt((a.x - x) * (a.x - x) + (a.y - y) * (a.y - y));

void main() {
  group('integration', () {
    test('free fall follows g·t²/2 and keeps a fixed step', () {
      final w = World();
      final p = w.add(Particle(0, 0, radius: 10, drag: 0));
      for (var i = 0; i < kStepsPerSecond; i++) {
        w.step();
      }
      final y = w.particles[p].y;
      // Semi-implicit integration lands a hair beyond the exact value.
      expect(y, closeTo(kGravity / 2, kGravity * kStep));
      expect(w.particles[p].vy, closeTo(kGravity, 1e-6));
      expect(w.steps, kStepsPerSecond);
    });

    test('a body resting on the ground stays put (no jitter, no sinking)', () {
      final w = World();
      w.shapes.add(Box(180, 630, 200, 30)); // top at y = 600
      final p = w.add(Particle(180, 580, radius: 20));
      for (var i = 0; i < 5 * kStepsPerSecond; i++) {
        w.step();
      }
      final b = w.particles[p];
      expect(b.y, closeTo(580, 0.5));
      expect(b.x, closeTo(180, 1e-6));
      expect(b.vx.abs() + b.vy.abs(), lessThan(1));
    });

    test('a ball rolls down a slope and friction stops it on the flat', () {
      final w = World();
      w.shapes
        ..add(Box(180, 630, 2000, 30))
        ..add(Box.rotated(100, 500, 100, 8, 0.4));
      final p = w.add(Particle(40, 440, radius: 20));
      for (var i = 0; i < 8 * kStepsPerSecond; i++) {
        w.step();
      }
      final b = w.particles[p];
      expect(b.x, greaterThan(200), reason: 'it rolled down and away');
      expect(b.vx.abs(), lessThan(5), reason: 'friction stopped it');
    });

    test('speed is capped', () {
      final w = World();
      final p = w.add(
        Particle(0, 0, radius: 10)
          ..vx = 50000
          ..vy = -50000,
      );
      w.step();
      final b = w.particles[p];
      expect(
        math.sqrt(b.vx * b.vx + b.vy * b.vy),
        lessThanOrEqualTo(kMaxSpeed + 1e-6),
      );
    });
  });

  group('ropes', () {
    test('a swinging rope keeps its length (within 1 %)', () {
      final r = _rope();
      final len = 120.0;
      var maxStretch = 0.0;
      var maxLink = 0.0;
      for (var i = 0; i < 6 * kStepsPerSecond; i++) {
        r.world.step();
        final body = r.world.particles[r.body];
        maxStretch = math.max(maxStretch, _dist(body, 180, 60) / len);
        for (var k = 0; k < r.nodes.length - 1; k++) {
          final a = r.world.particles[r.nodes[k]];
          final b = r.world.particles[r.nodes[k + 1]];
          maxLink = math.max(maxLink, _dist(a, b.x, b.y) / r.seg);
        }
      }
      expect(maxStretch, lessThan(1.01));
      expect(maxLink, lessThan(1.05));
    });

    test('the body swings like a pendulum (it actually moves)', () {
      final r = _rope();
      var lowest = 0.0;
      for (var i = 0; i < 2 * kStepsPerSecond; i++) {
        r.world.step();
        lowest = math.max(lowest, r.world.particles[r.body].y);
      }
      // Released level with the pin, it passes 120 units below it.
      expect(lowest, closeTo(180, 3));
    });

    test('a cut rope releases the body', () {
      final r = _rope(bx: 180, by: 180);
      for (var i = 0; i < kStepsPerSecond; i++) {
        r.world.step();
      }
      expect(r.world.particles[r.body].y, closeTo(180, 1));
      for (final t in r.world.tethers) {
        t.enabled = false;
      }
      r.world.links[5].enabled = false;
      for (var i = 0; i < kStepsPerSecond; i++) {
        r.world.step();
      }
      expect(r.world.particles[r.body].y, greaterThan(500));
    });

    test('a one-way link never pulls the body', () {
      final w = World();
      final body = w.add(Particle(0, 0, radius: 10, drag: 0)..pin());
      final node = w.add(Particle(50, 0, mass: 1000, solid: false));
      w.links.add(Link(body, node, 10, oneWay: true));
      w.particles[body].invMass = 1;
      w.step();
      // The heavy node is pulled to the body; the body only fell.
      expect(w.particles[body].x, 0);
      expect(
        _dist(w.particles[node], w.particles[body].x, w.particles[body].y),
        closeTo(10, 1e-6),
      );
    });
  });

  group('collisions', () {
    test('nothing tunnels through a thin plank at top speed', () {
      for (var a = 0; a < 24; a++) {
        final angle = a * math.pi / 12;
        final w = World();
        // A thin plank (8 units) right below the ball.
        w.shapes.add(Box.rotated(0, 0, 200, 4, angle));
        final nx = -math.sin(angle);
        final ny = math.cos(angle);
        final p = w.add(
          Particle(-nx * 30, -ny * 30, radius: 20, drag: 0)
            ..vx = nx * kMaxSpeed * 3
            ..vy = ny * kMaxSpeed * 3,
        );
        for (var i = 0; i < 30; i++) {
          w.step();
          final b = w.particles[p];
          final side = b.x * nx + b.y * ny;
          expect(side, lessThan(0), reason: 'angle $a step $i');
        }
      }
    });

    test('nothing tunnels through a thin capsule or a small disc', () {
      for (final shape in <Shape>[Capsule(-200, 0, 200, 0, 3), Disc(0, 0, 6)]) {
        final w = World()..shapes.add(shape);
        final p = w.add(Particle(0, -40, radius: 20, drag: 0)..vy = kMaxSpeed);
        for (var i = 0; i < 60; i++) {
          w.step();
          expect(w.particles[p].y, lessThan(0), reason: '$shape step $i');
        }
      }
    });

    test('restitution: a bouncy shape launches at its minimum speed', () {
      final w = World();
      w.shapes.add(Disc(0, 100, 28, bounce: 780));
      final p = w.add(Particle(0, -100, radius: 20, drag: 0));
      var maxUp = 0.0;
      for (var i = 0; i < kStepsPerSecond; i++) {
        w.step();
        maxUp = math.max(maxUp, -w.particles[p].vy);
      }
      expect(maxUp, greaterThanOrEqualTo(770));
    });

    test('solid circles push each other apart, heavier moves less', () {
      final w = World();
      final a = w.add(
        Particle(0, 0, radius: 20, mass: 1, drag: 0)..gravityScale = 0,
      );
      final b = w.add(
        Particle(30, 0, radius: 20, mass: 3, drag: 0)..gravityScale = 0,
      );
      w.step();
      final pa = w.particles[a];
      final pb = w.particles[b];
      expect(pb.x - pa.x, closeTo(40, 1e-6));
      expect(pa.x.abs(), greaterThan((pb.x - 30).abs()));
    });

    test('box distance and collision agree', () {
      final box = Box.rotated(10, 20, 30, 10, 0.3);
      final hit = Hit();
      for (var x = -60.0; x <= 80; x += 7) {
        for (var y = -40.0; y <= 80; y += 7) {
          final d = box.distance(x, y);
          final collides = box.collide(x, y, 5, hit);
          expect(collides, d < 5, reason: '($x, $y) d=$d');
          if (collides) {
            expect(hit.depth, closeTo(5 - d, 1e-9));
          }
        }
      }
    });
  });

  group('see-saw', () {
    test('a falling stone tips it and throws what sits on the other end', () {
      final w = World();
      w.levers.add(Lever(180, 500, 90, 7, angle: 0.4, maxAngle: 0.4));
      final lever = w.levers.single;
      // The right end is down; a ball rests there, a stone drops on the left.
      final ball = w.add(
        Particle(lever.topX(70) + 8, lever.topY(70) - 22, radius: 20),
      );
      for (var i = 0; i < 60; i++) {
        w.step();
      }
      final stone = w.add(Particle(lever.topX(-60), 250, radius: 22, mass: 4));
      var highest = double.infinity;
      for (var i = 0; i < 3 * kStepsPerSecond; i++) {
        w.step();
        highest = math.min(highest, w.particles[ball].y);
        // The plank never tips past its stops.
        expect(lever.uy.abs(), lessThanOrEqualTo(math.sin(0.4) + 1e-9));
      }
      expect(w.particles[stone].y, greaterThan(400));
      expect(highest, lessThan(300), reason: 'the ball was thrown up');
    });
  });

  group('determinism', () {
    int run() {
      final r = _rope(bx: 280, by: 120);
      r.world.shapes.add(Box(180, 630, 400, 30));
      r.world.levers.add(Lever(120, 520, 80, 7, angle: 0.2, maxAngle: 0.3));
      r.world.add(Particle(100, 300, radius: 22, mass: 3));
      final hashes = <int>[];
      for (var i = 0; i < 4 * kStepsPerSecond; i++) {
        if (i == 150) {
          for (final t in r.world.tethers) {
            t.enabled = false;
          }
        }
        r.world.step();
        hashes.add(r.world.stateHash());
      }
      return Object.hashAll(hashes);
    }

    test('two runs give bit-identical states', () {
      expect(run(), run());
    });

    test('the hash sees every bit', () {
      final a = World()..add(Particle(1, 2));
      final b = World()..add(Particle(1, 2 + 1e-12));
      expect(a.stateHash(), isNot(b.stateHash()));
    });
  });
}
