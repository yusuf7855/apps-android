import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../game/catalog.dart';
import '../../game/level.dart';
import '../../game/levels.dart';

/// Hand-painted level pieces, all drawn in world units (the canvas is
/// already scaled). Paint objects are reused between frames.
final _fill = Paint()..isAntiAlias = true;
final _line = Paint()
  ..isAntiAlias = true
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

const _woodLight = Color(0xFFE3AA6B);
const _woodDark = Color(0xFFB0733C);
const _woodEdge = Color(0xFF7A4A24);

/// A static or removable block. [extendLeft]/[extendRight] stretch a block
/// that touches the world's edge to the screen's edge (wide screens).
/// [glow] (0–1) outlines a plank the player can tap.
void paintBlock(
  Canvas canvas,
  BlockDef b,
  WorldTheme theme,
  WorldStyle style, {
  double extendLeft = 0,
  double extendRight = 0,
  double glow = 0,
  double fade = 1,
  int seed = 0,
}) {
  canvas.save();
  canvas.translate(b.x, b.y);
  if (b.angle != 0) canvas.rotate(b.angle);
  final hw = b.w / 2;
  final hh = b.h / 2;
  final rect = Rect.fromLTRB(-hw - extendLeft, -hh, hw + extendRight, hh);
  switch (b.kind) {
    case BlockKind.ground:
      _ground(canvas, rect, theme, style, seed);
    case BlockKind.wood:
      _wood(canvas, rect, glow, fade);
    case BlockKind.rock:
      _rock(canvas, rect, theme, style, seed);
  }
  canvas.restore();
}

void _ground(
  Canvas canvas,
  Rect rect,
  WorldTheme theme,
  WorldStyle style,
  int seed,
) {
  final rr = RRect.fromRectAndRadius(rect, const Radius.circular(12));
  switch (theme) {
    case WorldTheme.meadow:
      _fill.color = const Color(0xFFFFFFFF);
      _fill.shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [style.groundTop, style.groundBottom],
      ).createShader(rect);
      canvas.drawRRect(rr, _fill);
      _fill.shader = null;
      // Pebbles.
      final r = math.Random(seed * 13 + 5);
      _fill.color = const Color(0xFF8D6240);
      for (var i = 0; i < rect.width / 18; i++) {
        final x = rect.left + 8 + r.nextDouble() * (rect.width - 16);
        final y =
            rect.top + 18 + r.nextDouble() * math.max(1, rect.height - 24);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x, y),
            width: 5 + r.nextDouble() * 4,
            height: 3 + r.nextDouble() * 2,
          ),
          _fill,
        );
      }
      // Grass rim with a wavy lower edge and a light top line.
      final grass = Path()
        ..moveTo(rect.left, rect.top + 6)
        ..arcToPoint(
          Offset(rect.left + 8, rect.top - 2),
          radius: const Radius.circular(8),
        );
      grass.lineTo(rect.right - 8, rect.top - 2);
      grass.arcToPoint(
        Offset(rect.right, rect.top + 6),
        radius: const Radius.circular(8),
      );
      final depth = math.min(14.0, rect.height * 0.6);
      for (var x = rect.right; x >= rect.left; x -= 10) {
        final wobble = ((x / 10).round().isEven) ? 0.0 : 4.0;
        grass.lineTo(x, rect.top + depth - wobble);
      }
      grass.close();
      _fill.color = const Color(0xFFFFFFFF);
      _fill.shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [const Color(0xFF8FE36B), style.groundEdge],
      ).createShader(Rect.fromLTWH(rect.left, rect.top - 2, rect.width, depth));
      canvas.drawPath(grass, _fill);
      _fill.shader = null;
      _line
        ..color = Colors.white.withValues(alpha: 0.45)
        ..strokeWidth = 2;
      canvas.drawLine(
        Offset(rect.left + 9, rect.top + 1),
        Offset(rect.right - 9, rect.top + 1),
        _line,
      );
      // Grass blades.
      _line
        ..color = const Color(0xFF4CB548)
        ..strokeWidth = 1.6;
      for (var x = rect.left + 6; x < rect.right - 4; x += 11) {
        final h = 4 + ((x * 7).round() % 5);
        canvas.drawLine(
          Offset(x, rect.top),
          Offset(x - 1.5, rect.top - h),
          _line,
        );
      }
      // A few flowers on wide meadows.
      if (rect.width > 150) {
        final fr = math.Random(seed * 7 + 1);
        const petals = [
          Color(0xFFFF6B9A),
          Color(0xFFFFD54F),
          Color(0xFFFFFFFF),
          Color(0xFFB388FF),
        ];
        for (var i = 0; i < rect.width / 70; i++) {
          final x = rect.left + 14 + fr.nextDouble() * (rect.width - 28);
          final y = rect.top + 3 + fr.nextDouble() * 6;
          _line
            ..color = const Color(0xFF3E9E44)
            ..strokeWidth = 1.4;
          canvas.drawLine(Offset(x, y), Offset(x, y - 7), _line);
          _fill.color = petals[fr.nextInt(petals.length)];
          for (var k = 0; k < 5; k++) {
            final a = k * math.pi * 2 / 5;
            canvas.drawCircle(
              Offset(x + math.cos(a) * 2.6, y - 8 + math.sin(a) * 2.6),
              2,
              _fill,
            );
          }
          _fill.color = const Color(0xFFFFB300);
          canvas.drawCircle(Offset(x, y - 8), 1.5, _fill);
        }
      }
    case WorldTheme.clouds:
      // A fluffy cloud slab: puffs along the top, soft lilac shading.
      final puffR = math.min(18.0, rect.height * 0.55);
      final path = Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(
              rect.left,
              rect.top + puffR * 0.4,
              rect.right,
              rect.bottom,
            ),
            Radius.circular(puffR),
          ),
        );
      final count = math.max(2, (rect.width / (puffR * 1.5)).round());
      for (var i = 0; i < count; i++) {
        final x =
            rect.left +
            puffR * 0.8 +
            (rect.width - puffR * 1.6) * (count == 1 ? 0.5 : i / (count - 1));
        final y = rect.top + puffR * 0.45 + (i.isEven ? 0 : puffR * 0.18);
        path.addOval(Rect.fromCircle(center: Offset(x, y), radius: puffR));
      }
      canvas.drawShadow(path, const Color(0xFF6B4FB0), 4, false);
      _fill.color = const Color(0xFFFFFFFF);
      _fill.shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [style.groundTop, style.groundBottom],
      ).createShader(rect.inflate(puffR));
      canvas.drawPath(path, _fill);
      _fill.shader = null;
    case WorldTheme.beach:
      _fill.color = const Color(0xFFFFFFFF);
      _fill.shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [style.groundTop, style.groundBottom],
      ).createShader(rect);
      canvas.drawRRect(rr, _fill);
      _fill.shader = null;
      final r = math.Random(seed * 17 + 3);
      _fill.color = const Color(0xFFD9A35A).withValues(alpha: 0.6);
      for (var i = 0; i < rect.width * rect.height / 260; i++) {
        canvas.drawCircle(
          Offset(
            rect.left + 4 + r.nextDouble() * (rect.width - 8),
            rect.top + 8 + r.nextDouble() * math.max(1, rect.height - 12),
          ),
          0.8 + r.nextDouble() * 1.2,
          _fill,
        );
      }
      _line
        ..color = style.groundEdge
        ..strokeWidth = 5;
      canvas.drawLine(
        Offset(rect.left + 8, rect.top + 3),
        Offset(rect.right - 8, rect.top + 3),
        _line,
      );
  }
}

void _wood(Canvas canvas, Rect rect, double glow, double fade) {
  final vertical = rect.height > rect.width;
  final rr = RRect.fromRectAndRadius(rect, const Radius.circular(6));
  if (glow > 0) {
    _line
      ..color = const Color(0xFFFFF59D).withValues(alpha: 0.35 + 0.5 * glow)
      ..strokeWidth = 6 + 3 * glow;
    canvas.drawRRect(rr.inflate(2), _line);
  }
  _fill.color = const Color(0xFFFFFFFF);
  _fill.shader = LinearGradient(
    begin: vertical ? Alignment.centerLeft : Alignment.topCenter,
    end: vertical ? Alignment.centerRight : Alignment.bottomCenter,
    colors: [
      _woodLight.withValues(alpha: fade),
      _woodDark.withValues(alpha: fade),
    ],
  ).createShader(rect);
  canvas.drawRRect(rr, _fill);
  _fill.shader = null;
  // Grain.
  _line
    ..color = _woodEdge.withValues(alpha: 0.28 * fade)
    ..strokeWidth = 1.3;
  if (vertical) {
    for (var i = 1; i < 3; i++) {
      final x = rect.left + rect.width * i / 3;
      canvas.drawLine(
        Offset(x, rect.top + 6),
        Offset(x + (i.isEven ? 1.5 : -1.5), rect.bottom - 6),
        _line,
      );
    }
  } else {
    for (var i = 1; i < 3; i++) {
      final y = rect.top + rect.height * i / 3;
      final path = Path()..moveTo(rect.left + 8, y);
      for (var x = rect.left + 8; x < rect.right - 8; x += 24) {
        path.quadraticBezierTo(x + 6, y + (i.isEven ? 1.6 : -1.6), x + 12, y);
      }
      canvas.drawPath(path, _line);
    }
  }
  _line
    ..color = _woodEdge.withValues(alpha: fade)
    ..strokeWidth = 2;
  canvas.drawRRect(rr, _line);
  // Nails.
  _fill.color = const Color(0xFF8A8F98).withValues(alpha: fade);
  final nails = vertical
      ? [
          Offset(rect.center.dx, rect.top + 6),
          Offset(rect.center.dx, rect.bottom - 6),
        ]
      : [
          Offset(rect.left + 7, rect.center.dy),
          Offset(rect.right - 7, rect.center.dy),
        ];
  for (final n in nails) {
    canvas.drawCircle(n, 2.2, _fill);
  }
  // Highlight.
  _line
    ..color = Colors.white.withValues(alpha: 0.35 * fade)
    ..strokeWidth = 1.5;
  if (vertical) {
    canvas.drawLine(
      Offset(rect.left + 2.5, rect.top + 5),
      Offset(rect.left + 2.5, rect.bottom - 5),
      _line,
    );
  } else {
    canvas.drawLine(
      Offset(rect.left + 6, rect.top + 2.5),
      Offset(rect.right - 6, rect.top + 2.5),
      _line,
    );
  }
}

void _rock(
  Canvas canvas,
  Rect rect,
  WorldTheme theme,
  WorldStyle style,
  int seed,
) {
  final radius = math.min(10.0, math.min(rect.width, rect.height) / 2.2);
  final rr = RRect.fromRectAndRadius(rect, Radius.circular(radius));
  _fill.color = const Color(0xFFFFFFFF);
  _fill.shader = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [style.rockLight, style.rockDark],
  ).createShader(rect);
  canvas.drawRRect(rr, _fill);
  _fill.shader = null;
  // Speckles.
  final r = math.Random(seed * 31 + 11);
  _fill.color = style.rockDark.withValues(alpha: 0.35);
  for (var i = 0; i < rect.width * rect.height / 500; i++) {
    canvas.drawCircle(
      Offset(
        rect.left + 4 + r.nextDouble() * math.max(1, rect.width - 8),
        rect.top + 4 + r.nextDouble() * math.max(1, rect.height - 8),
      ),
      1 + r.nextDouble() * 2,
      _fill,
    );
  }
  _line
    ..color = Colors.white.withValues(alpha: 0.45)
    ..strokeWidth = 2;
  canvas.drawLine(
    Offset(rect.left + radius * 0.8, rect.top + 2.5),
    Offset(rect.right - radius * 0.8, rect.top + 2.5),
    _line,
  );
  _line
    ..color = style.rockDark
    ..strokeWidth = 1.6;
  canvas.drawRRect(rr, _line);
  if (theme == WorldTheme.meadow && rect.width > 30) {
    // Moss on top.
    _fill.color = const Color(0xFF7BCB5C);
    for (var x = rect.left + 6; x < rect.right - 6; x += 9) {
      canvas.drawCircle(
        Offset(x, rect.top + 1),
        3 + ((x * 3).round() % 3),
        _fill,
      );
    }
  } else if (theme == WorldTheme.beach && rect.width > 40) {
    // A little starfish-pink coral dot.
    _fill.color = const Color(0xFFFF8A80);
    canvas.drawCircle(Offset(rect.right - 10, rect.top + 6), 2.5, _fill);
  }
}

/// Bouncy mushroom: the cap's centre is ([x], [y]) (the collision disc),
/// [squash] 0–1 squishes it right after a bounce.
void paintMushroom(
  Canvas canvas,
  MushroomDef m,
  WorldTheme theme, {
  double squash = 0,
  double groundY = 600,
}) {
  final r = m.r;
  // Stem down to the ground.
  final stem = RRect.fromRectAndRadius(
    Rect.fromLTRB(m.x - r * 0.42, m.y - 4, m.x + r * 0.42, groundY + 4),
    Radius.circular(r * 0.3),
  );
  _fill.color = const Color(0xFFFFFFFF);
  _fill.shader = const LinearGradient(
    colors: [Color(0xFFFFF6E6), Color(0xFFE8D5B8)],
  ).createShader(stem.outerRect);
  canvas.drawRRect(stem, _fill);
  _fill.shader = null;
  canvas.save();
  canvas.translate(m.x, m.y + 4);
  canvas.scale(1 + 0.22 * squash, 1 - 0.3 * squash);
  final cap = Path()
    ..moveTo(-r * 1.25, 0)
    ..cubicTo(-r * 1.25, -r * 1.45, r * 1.25, -r * 1.45, r * 1.25, 0)
    ..quadraticBezierTo(0, r * 0.32, -r * 1.25, 0)
    ..close();
  final colors = switch (theme) {
    WorldTheme.meadow => [const Color(0xFFFF6B5E), const Color(0xFFD93A3A)],
    WorldTheme.clouds => [const Color(0xFFFF8BC8), const Color(0xFFD9469A)],
    WorldTheme.beach => [const Color(0xFFFFB347), const Color(0xFFE5732C)],
  };
  canvas.drawShadow(cap, Colors.black, 3, false);
  _fill.color = const Color(0xFFFFFFFF);
  _fill.shader = RadialGradient(
    center: const Alignment(-0.3, -0.6),
    radius: 1,
    colors: colors,
  ).createShader(Rect.fromLTRB(-r * 1.25, -r * 1.1, r * 1.25, r * 0.3));
  canvas.drawPath(cap, _fill);
  _fill.shader = null;
  _fill.color = Colors.white.withValues(alpha: 0.92);
  for (final (dx, dy, s) in const [
    (-0.62, -0.42, 0.2),
    (0.0, -0.78, 0.24),
    (0.6, -0.4, 0.18),
    (-0.25, -0.2, 0.12),
    (0.32, -0.75, 0.1),
  ]) {
    canvas.drawCircle(Offset(dx * r, dy * r), s * r, _fill);
  }
  canvas.restore();
}

/// A vine through [pts] (x0, y0, x1, y1, …): outlined, with little leaves.
void paintVine(
  Canvas canvas,
  List<double> pts,
  WorldStyle style, {
  double fade = 1,
  required Path path,
}) {
  final n = pts.length ~/ 2;
  if (n < 2) return;
  path.reset();
  path.moveTo(pts[0], pts[1]);
  for (var i = 1; i < n - 1; i++) {
    final mx = (pts[i * 2] + pts[i * 2 + 2]) / 2;
    final my = (pts[i * 2 + 1] + pts[i * 2 + 3]) / 2;
    path.quadraticBezierTo(pts[i * 2], pts[i * 2 + 1], mx, my);
  }
  path.lineTo(pts[n * 2 - 2], pts[n * 2 - 1]);
  _line
    ..color = style.vineDark.withValues(alpha: fade)
    ..strokeWidth = 6.5;
  canvas.drawPath(path, _line);
  _line
    ..color = style.vine.withValues(alpha: fade)
    ..strokeWidth = 4;
  canvas.drawPath(path, _line);
  _line
    ..color = Colors.white.withValues(alpha: 0.35 * fade)
    ..strokeWidth = 1.2;
  canvas.drawPath(path, _line);
  // Leaves every few links, alternating sides.
  _fill.color = style.vine.withValues(alpha: fade);
  for (var i = 2; i < n - 1; i += 3) {
    final x = pts[i * 2];
    final y = pts[i * 2 + 1];
    final dx = pts[i * 2 + 2] - x;
    final dy = pts[i * 2 + 3] - y;
    final a = math.atan2(dy, dx) + (i % 2 == 0 ? 1 : -1) * 0.9;
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(a);
    canvas.drawOval(const Rect.fromLTWH(0, -2.6, 10, 5.2), _fill);
    canvas.restore();
  }
}

/// The wooden peg a vine hangs from.
void paintPin(Canvas canvas, double x, double y) {
  _fill.color = const Color(0xFFFFFFFF);
  _fill.shader = const RadialGradient(
    center: Alignment(-0.3, -0.3),
    colors: [Color(0xFFFFD27A), Color(0xFFC98A2E)],
  ).createShader(Rect.fromCircle(center: Offset(x, y), radius: 8));
  canvas.drawCircle(Offset(x, y), 8, _fill);
  _fill.shader = null;
  _line
    ..color = const Color(0xFF7A4A24)
    ..strokeWidth = 2;
  canvas.drawCircle(Offset(x, y), 8, _line);
  _fill.color = const Color(0xFF7A4A24);
  canvas.drawCircle(Offset(x, y), 2.5, _fill);
}

/// A balloon at ([x], [y]) of radius [r]; the string goes to ([sx], [sy]).
void paintBalloon(
  Canvas canvas,
  double x,
  double y,
  double r,
  int color,
  double sx,
  double sy,
  double slack,
  double t,
) {
  final (base, light) = kBalloonColors[color % kBalloonColors.length];
  // String with a gentle sag and sway.
  final knotY = y + r * 1.1;
  final midX = (x + sx) / 2 + math.sin(t * 2.2 + x) * 3 + slack * 0.2;
  final midY = (knotY + sy) / 2 + slack * 0.35;
  _line
    ..color = const Color(0xFF6D6A7A)
    ..strokeWidth = 1.3;
  canvas.drawPath(
    Path()
      ..moveTo(x, knotY)
      ..quadraticBezierTo(midX, midY, sx, sy),
    _line,
  );
  final rect = Rect.fromCenter(
    center: Offset(x, y),
    width: r * 1.8,
    height: r * 2.15,
  );
  _fill.color = const Color(0xFFFFFFFF);
  _fill.shader = RadialGradient(
    center: const Alignment(-0.35, -0.45),
    radius: 0.9,
    colors: [light, base, Color.lerp(base, Colors.black, 0.18)!],
    stops: const [0, 0.55, 1],
  ).createShader(rect);
  canvas.drawOval(rect, _fill);
  _fill.shader = null;
  _fill.color = base;
  canvas.drawPath(
    Path()
      ..moveTo(x - 3.5, knotY + 2)
      ..lineTo(x + 3.5, knotY + 2)
      ..lineTo(x, knotY - 3)
      ..close(),
    _fill,
  );
  _fill.color = Colors.white.withValues(alpha: 0.7);
  canvas.drawOval(
    Rect.fromCenter(
      center: Offset(x - r * 0.38, y - r * 0.45),
      width: r * 0.32,
      height: r * 0.55,
    ),
    _fill,
  );
}

/// A soap bubble of radius [r] (wobbling with [t]).
void paintBubble(
  Canvas canvas,
  double x,
  double y,
  double r,
  double t, {
  double alpha = 1,
}) {
  final wob = 1 + 0.035 * math.sin(t * 5.2);
  canvas.save();
  canvas.translate(x, y);
  canvas.scale(wob, 2 - wob);
  final rect = Rect.fromCircle(center: Offset.zero, radius: r);
  _fill.color = const Color(0xFFFFFFFF);
  _fill.shader = RadialGradient(
    colors: [
      Colors.white.withValues(alpha: 0.04 * alpha),
      const Color(0xFFB8F1FF).withValues(alpha: 0.18 * alpha),
      const Color(0xFF7FD7FF).withValues(alpha: 0.55 * alpha),
    ],
    stops: const [0, 0.78, 1],
  ).createShader(rect);
  canvas.drawCircle(Offset.zero, r, _fill);
  _fill.color = const Color(0xFFFFFFFF);
  _fill.shader = SweepGradient(
    transform: GradientRotation(t * 0.8),
    colors: [
      const Color(0xFFFF9AE0).withValues(alpha: 0.5 * alpha),
      const Color(0xFF9AF7FF).withValues(alpha: 0.5 * alpha),
      const Color(0xFFFFF39A).withValues(alpha: 0.5 * alpha),
      const Color(0xFFFF9AE0).withValues(alpha: 0.5 * alpha),
    ],
  ).createShader(rect);
  _line
    ..shader = _fill.shader
    ..strokeWidth = 2.2;
  _fill.shader = null;
  canvas.drawCircle(Offset.zero, r - 1, _line);
  _line
    ..shader = null
    ..color = Colors.white.withValues(alpha: 0.85 * alpha)
    ..strokeWidth = 3;
  canvas.drawArc(
    Rect.fromCircle(center: Offset.zero, radius: r * 0.72),
    math.pi * 1.1,
    math.pi * 0.35,
    false,
    _line,
  );
  _fill.color = Colors.white.withValues(alpha: 0.8 * alpha);
  canvas.drawCircle(Offset(r * 0.42, -r * 0.5), r * 0.08, _fill);
  canvas.restore();
}

/// A puff cloud with a face, blowing along ([dx], [dy]); [puff] 0–1 right
/// after a tap (cheeks full, a bit bigger).
void paintPuffer(Canvas canvas, PufferDef p, double t, double puff) {
  canvas.save();
  canvas.translate(p.x, p.y);
  final bob = math.sin(t * 2.4 + p.x) * 1.5;
  canvas.translate(0, bob);
  final s = 1 + 0.18 * puff;
  canvas.scale(s, s);
  // Face towards the blowing direction (mirror for the left).
  final angle = math.atan2(p.dy, p.dx);
  final flip = p.dx < 0;
  canvas.rotate(flip ? angle - math.pi : angle);
  if (flip) canvas.scale(-1, 1);
  final body = Path()
    ..addOval(Rect.fromCircle(center: const Offset(-10, 3), radius: 13))
    ..addOval(Rect.fromCircle(center: const Offset(2, -6), radius: 15))
    ..addOval(Rect.fromCircle(center: const Offset(10, 5), radius: 12))
    ..addRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-20, 0, 36, 16),
        const Radius.circular(8),
      ),
    );
  canvas.drawShadow(body, const Color(0xFF4A6FA5), 3, false);
  _fill.color = const Color(0xFFFFFFFF);
  _fill.shader = const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.white, Color(0xFFD8E8FF)],
  ).createShader(const Rect.fromLTWH(-24, -22, 48, 40));
  canvas.drawPath(body, _fill);
  _fill.shader = null;
  _line
    ..color = const Color(0xFF9DB6DE)
    ..strokeWidth = 1.4;
  canvas.drawPath(body, _line);
  // Closed happy eyes, blush, round "o" mouth near the front.
  _line
    ..color = const Color(0xFF3D4A7A)
    ..strokeWidth = 1.8;
  for (final ex in const [-6.0, 4.0]) {
    canvas.drawArc(
      Rect.fromCenter(center: Offset(ex, -2), width: 6, height: 5),
      math.pi,
      math.pi,
      false,
      _line,
    );
  }
  _fill.color = const Color(0xFFFFA3B5).withValues(alpha: 0.7);
  canvas.drawCircle(Offset(-9, 4 + puff), 2.6 + 2.5 * puff, _fill);
  canvas.drawCircle(Offset(8, 4 + puff), 2.6 + 2.5 * puff, _fill);
  _fill.color = const Color(0xFF3D4A7A);
  canvas.drawOval(
    Rect.fromCenter(
      center: const Offset(16, 4),
      width: 4 + 3 * puff,
      height: 5 + 3 * puff,
    ),
    _fill,
  );
  canvas.restore();
}

/// A see-saw plank pivoting at ([px], [py]) whose unit direction is
/// ([ux], [uy]); its centre sits [offset] along it.
void paintSeesaw(
  Canvas canvas,
  double px,
  double py,
  double hw,
  double hh,
  double offset,
  double ux,
  double uy,
  WorldStyle style, {
  double groundY = 600,
}) {
  // Stand: a sturdy triangle from the pivot to the ground.
  final stand = Path()
    ..moveTo(px, py - 2)
    ..lineTo(px - 26, groundY + 2)
    ..lineTo(px + 26, groundY + 2)
    ..close();
  _fill.color = const Color(0xFFFFFFFF);
  _fill.shader = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [style.rockLight, style.rockDark],
  ).createShader(Rect.fromLTRB(px - 26, py, px + 26, groundY));
  canvas.drawPath(stand, _fill);
  _fill.shader = null;
  _line
    ..color = style.rockDark
    ..strokeWidth = 1.6;
  canvas.drawPath(stand, _line);
  canvas.save();
  canvas.translate(px, py);
  canvas.rotate(math.atan2(uy, ux));
  final plank = Rect.fromLTRB(offset - hw, -hh, offset + hw, hh);
  _wood(canvas, plank, 0, 1);
  // End stops.
  for (final side in const [-1.0, 1.0]) {
    final x = offset + side * (hw - 4);
    _wood(canvas, Rect.fromLTRB(x - 4, -hh - 9, x + 4, -hh + 1), 0, 1);
  }
  canvas.restore();
  // Pivot bolt.
  _fill.color = const Color(0xFF8A8F98);
  canvas.drawCircle(Offset(px, py), 4.5, _fill);
  _fill.color = Colors.white.withValues(alpha: 0.6);
  canvas.drawCircle(Offset(px - 1.2, py - 1.2), 1.4, _fill);
}

/// A round stone.
void paintStone(Canvas canvas, double x, double y, double r, double angle) {
  final rect = Rect.fromCircle(center: Offset(x, y), radius: r);
  _fill.color = const Color(0xFFFFFFFF);
  _fill.shader = const RadialGradient(
    center: Alignment(-0.35, -0.4),
    colors: [Color(0xFFC9CDD6), Color(0xFF8D93A1), Color(0xFF6A6F7C)],
    stops: [0, 0.6, 1],
  ).createShader(rect);
  canvas.drawCircle(Offset(x, y), r, _fill);
  _fill.shader = null;
  canvas.save();
  canvas.translate(x, y);
  canvas.rotate(angle);
  _fill.color = const Color(0xFF6A6F7C).withValues(alpha: 0.5);
  canvas.drawCircle(Offset(r * 0.3, r * 0.25), r * 0.14, _fill);
  canvas.drawCircle(Offset(-r * 0.2, r * 0.42), r * 0.09, _fill);
  canvas.drawCircle(Offset(r * 0.45, -r * 0.2), r * 0.07, _fill);
  canvas.restore();
  _fill.color = Colors.white.withValues(alpha: 0.55);
  canvas.drawOval(
    Rect.fromCenter(
      center: Offset(x - r * 0.38, y - r * 0.45),
      width: r * 0.42,
      height: r * 0.24,
    ),
    _fill,
  );
}

/// A soft glow behind a star.
void paintHalo(Canvas canvas, double x, double y, double r, double alpha) {
  _fill.color = const Color(0xFFFFFFFF);
  _fill.shader = RadialGradient(
    colors: [
      const Color(0xFFFFF3A6).withValues(alpha: 0.85 * alpha),
      const Color(0xFFFFE066).withValues(alpha: 0),
    ],
  ).createShader(Rect.fromCircle(center: Offset(x, y), radius: r));
  canvas.drawCircle(Offset(x, y), r, _fill);
  _fill.shader = null;
}

/// A soft white glow (behind the pointing hand).
void paintGlow(Canvas canvas, double x, double y, double r, double alpha) {
  _fill.color = const Color(0xFFFFFFFF);
  _fill.shader = RadialGradient(
    colors: [
      Colors.white.withValues(alpha: 0.75 * alpha),
      Colors.white.withValues(alpha: 0),
    ],
  ).createShader(Rect.fromCircle(center: Offset(x, y), radius: r));
  canvas.drawCircle(Offset(x, y), r, _fill);
  _fill.shader = null;
}
