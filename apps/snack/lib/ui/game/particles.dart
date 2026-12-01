import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// What a particle looks like.
enum Bit { dot, star, confetti, leaf, chip, gust, ring }

/// A fixed pool of visual particles (crumbs, sparkles, wood chips, gusts):
/// nothing is allocated while playing. Purely cosmetic: it uses its own
/// seeded random numbers and never touches the simulation.
class Particles {
  Particles([this.capacity = 260])
    : x = List.filled(capacity, 0),
      y = List.filled(capacity, 0),
      vx = List.filled(capacity, 0),
      vy = List.filled(capacity, 0),
      age = List.filled(capacity, 0),
      life = List.filled(capacity, 0),
      size = List.filled(capacity, 0),
      rot = List.filled(capacity, 0),
      spin = List.filled(capacity, 0),
      gravity = List.filled(capacity, 0),
      kind = List.filled(capacity, Bit.dot),
      color = List.filled(capacity, Colors.white);

  final int capacity;
  final List<double> x;
  final List<double> y;
  final List<double> vx;
  final List<double> vy;
  final List<double> age;
  final List<double> life;
  final List<double> size;
  final List<double> rot;
  final List<double> spin;
  final List<double> gravity;
  final List<Bit> kind;
  final List<Color> color;
  final _rnd = math.Random(42);
  int _next = 0;
  final _fill = Paint()..isAntiAlias = true;
  final _line = Paint()
    ..isAntiAlias = true
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  final _star = Path();

  bool get isEmpty {
    for (var i = 0; i < capacity; i++) {
      if (age[i] < life[i]) return false;
    }
    return true;
  }

  void clear() {
    for (var i = 0; i < capacity; i++) {
      life[i] = 0;
      age[i] = 0;
    }
  }

  double _r(double a, double b) => a + _rnd.nextDouble() * (b - a);

  /// A burst of [count] particles at ([px], [py]).
  void burst(
    double px,
    double py, {
    required List<Color> colors,
    int count = 14,
    Bit bit = Bit.dot,
    double speed = 160,
    double up = 60,
    double minSize = 3,
    double maxSize = 6,
    double lifeSpan = 0.8,
    double grav = 500,
    double spread = math.pi * 2,
    double direction = -math.pi / 2,
  }) {
    for (var k = 0; k < count; k++) {
      final i = _next;
      _next = (_next + 1) % capacity;
      final a = direction + (_rnd.nextDouble() - 0.5) * spread;
      final v = speed * _r(0.45, 1);
      x[i] = px;
      y[i] = py;
      vx[i] = math.cos(a) * v;
      vy[i] = math.sin(a) * v - up;
      age[i] = 0;
      life[i] = lifeSpan * _r(0.7, 1.1);
      size[i] = _r(minSize, maxSize);
      rot[i] = _r(0, math.pi * 2);
      spin[i] = _r(-8, 8);
      gravity[i] = grav;
      kind[i] = bit;
      color[i] = colors[_rnd.nextInt(colors.length)];
    }
  }

  void update(double dt) {
    for (var i = 0; i < capacity; i++) {
      if (age[i] >= life[i]) continue;
      age[i] += dt;
      final drag = kind[i] == Bit.gust
          ? 2.5
          : (kind[i] == Bit.leaf ? 1.6 : 0.6);
      final k = 1 - drag * dt;
      vx[i] *= k;
      vy[i] = vy[i] * k + gravity[i] * dt;
      x[i] += vx[i] * dt;
      y[i] += vy[i] * dt;
      rot[i] += spin[i] * dt;
    }
  }

  void paint(Canvas canvas) {
    for (var i = 0; i < capacity; i++) {
      if (age[i] >= life[i]) continue;
      final f = age[i] / life[i];
      final alpha = (1 - f * f).clamp(0.0, 1.0);
      final c = color[i].withValues(alpha: color[i].a * alpha);
      final s = size[i];
      switch (kind[i]) {
        case Bit.dot:
          _fill.color = c;
          canvas.drawCircle(Offset(x[i], y[i]), s * (1 - 0.4 * f), _fill);
        case Bit.ring:
          _line
            ..color = c
            ..strokeWidth = 2.5 * (1 - f);
          canvas.drawCircle(Offset(x[i], y[i]), s * (0.4 + 1.6 * f), _line);
        case Bit.star:
          _fill.color = c;
          canvas.save();
          canvas.translate(x[i], y[i]);
          canvas.rotate(rot[i]);
          _starPath(s);
          canvas.drawPath(_star, _fill);
          canvas.restore();
        case Bit.confetti || Bit.chip:
          _fill.color = c;
          canvas.save();
          canvas.translate(x[i], y[i]);
          canvas.rotate(rot[i]);
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset.zero,
                width: s * (kind[i] == Bit.chip ? 1.2 : 0.6),
                height: s * (kind[i] == Bit.chip ? 0.6 : 1.4),
              ),
              const Radius.circular(1.2),
            ),
            _fill,
          );
          canvas.restore();
        case Bit.leaf:
          _fill.color = c;
          canvas.save();
          canvas.translate(x[i], y[i]);
          canvas.rotate(rot[i]);
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset.zero,
              width: s * 1.6,
              height: s * 0.8,
            ),
            _fill,
          );
          canvas.restore();
        case Bit.gust:
          // A short curved breeze line along the velocity.
          final sp = math.sqrt(vx[i] * vx[i] + vy[i] * vy[i]);
          if (sp < 1) continue;
          final ux = vx[i] / sp;
          final uy = vy[i] / sp;
          _line
            ..color = c
            ..strokeWidth = 2.4 * (1 - f * 0.6);
          final len = s * 3;
          canvas.drawPath(
            Path()
              ..moveTo(x[i] - ux * len, y[i] - uy * len)
              ..quadraticBezierTo(
                x[i] - uy * s * 0.6,
                y[i] + ux * s * 0.6,
                x[i] + ux * len * 0.4,
                y[i] + uy * len * 0.4,
              ),
            _line,
          );
      }
    }
  }

  void _starPath(double r) {
    _star.reset();
    for (var i = 0; i < 10; i++) {
      final rad = i.isEven ? r : r * 0.45;
      final a = -math.pi / 2 + i * math.pi / 5;
      final ox = math.cos(a) * rad;
      final oy = math.sin(a) * rad;
      if (i == 0) {
        _star.moveTo(ox, oy);
      } else {
        _star.lineTo(ox, oy);
      }
    }
    _star.close();
  }
}
