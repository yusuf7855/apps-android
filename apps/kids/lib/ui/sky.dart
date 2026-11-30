import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Hand-painted animated landscape: gradient sky, smiling sun with rotating
/// rays, drifting fluffy clouds (parallax), rolling hills with flowers.
/// One controller drives everything; paused for "reduce motion".
class SkyBackground extends StatefulWidget {
  const SkyBackground({super.key, this.palette = SkyPalette.day});

  final SkyPalette palette;

  @override
  State<SkyBackground> createState() => _SkyBackgroundState();
}

@immutable
class SkyPalette {
  const SkyPalette({
    required this.skyTop,
    required this.skyBottom,
    required this.hillBack,
    required this.hillFront,
    required this.hillFrontDark,
    this.showSun = true,
  });

  final Color skyTop;
  final Color skyBottom;
  final Color hillBack;
  final Color hillFront;
  final Color hillFrontDark;
  final bool showSun;

  static const day = SkyPalette(
    skyTop: Color(0xFF55C2FF),
    skyBottom: Color(0xFFCDF2FF),
    hillBack: Color(0xFF9BE58A),
    hillFront: Color(0xFF66D06C),
    hillFrontDark: Color(0xFF3FAE58),
  );

  static const candy = SkyPalette(
    skyTop: Color(0xFFB28CFF),
    skyBottom: Color(0xFFFFD6F2),
    hillBack: Color(0xFFFFB8DE),
    hillFront: Color(0xFFFF8CC6),
    hillFrontDark: Color(0xFFE85FA8),
    showSun: false,
  );

  static const meadow = SkyPalette(
    skyTop: Color(0xFF7FD7FF),
    skyBottom: Color(0xFFFFF4C9),
    hillBack: Color(0xFFB7E98A),
    hillFront: Color(0xFF8BD76A),
    hillFrontDark: Color(0xFF5DB84B),
  );
}

class _SkyBackgroundState extends State<SkyBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 60),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _SkyPainter(_c, widget.palette),
      size: Size.infinite,
    ),
  );
}

class _SkyPainter extends CustomPainter {
  _SkyPainter(this.anim, this.p) : super(repaint: anim);

  final Animation<double> anim;
  final SkyPalette p;

  static final _flowers = List.generate(16, (i) {
    final r = math.Random(i * 31 + 7);
    return (
      x: r.nextDouble(),
      y: r.nextDouble(),
      c: r.nextInt(4),
      s: 0.7 + r.nextDouble() * 0.6,
    );
  });

  static const _flowerColors = [
    Color(0xFFFF6B9A),
    Color(0xFFFFD54F),
    Color(0xFFFFFFFF),
    Color(0xFFB388FF),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final t = anim.value;

    // Sky
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [p.skyTop, p.skyBottom],
        ).createShader(Offset.zero & size),
    );

    if (p.showSun) _sun(canvas, Offset(w * 0.82, h * 0.1), w * 0.11, t);

    // Clouds: (y, scale, speed)
    const clouds = [
      (0.08, 1.0, 1.0),
      (0.2, 0.7, 1.6),
      (0.33, 0.85, 1.25),
      (0.14, 0.55, 2.2),
    ];
    for (var i = 0; i < clouds.length; i++) {
      final (cy, sc, speed) = clouds[i];
      final span = w + 260 * sc;
      final x = ((t * speed + i * 0.27) % 1.0) * span - 130 * sc;
      _cloud(canvas, Offset(x, h * cy), 1.25 * sc * (w / 400).clamp(0.8, 1.6));
    }

    // Back hill
    final back = Path()..moveTo(0, h);
    for (var x = 0.0; x <= w; x += 6) {
      final y = h * 0.78 + math.sin(x / w * math.pi * 2.2 + 0.6) * h * 0.035;
      back.lineTo(x, y);
    }
    back
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(back, Paint()..color = p.hillBack);

    // Front hill with gradient + highlight rim
    final front = Path()..moveTo(0, h);
    final rim = Path();
    for (var x = 0.0; x <= w; x += 6) {
      final y = h * 0.86 + math.sin(x / w * math.pi * 1.4 + 2.2) * h * 0.03;
      front.lineTo(x, y);
      if (x == 0) {
        rim.moveTo(x, y);
      } else {
        rim.lineTo(x, y);
      }
    }
    front
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      front,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [p.hillFront, p.hillFrontDark],
        ).createShader(Rect.fromLTWH(0, h * 0.82, w, h * 0.18)),
    );
    canvas.drawPath(
      rim,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = Colors.white.withValues(alpha: 0.35),
    );

    // Flowers on the front hill, gently swaying
    for (final f in _flowers) {
      final x = f.x * w;
      final baseY = h * 0.86 + math.sin(x / w * math.pi * 1.4 + 2.2) * h * 0.03;
      final y = baseY + 14 + f.y * (h - baseY - 24);
      final sway = math.sin(t * math.pi * 2 * 6 + f.x * 10) * 1.5;
      _flower(canvas, Offset(x + sway, y), 5.5 * f.s, _flowerColors[f.c]);
    }
  }

  void _sun(Canvas canvas, Offset c, double r, double t) {
    canvas.drawCircle(
      c,
      r * 2.6,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFF59D).withValues(alpha: 0.75),
            const Color(0xFFFFF59D).withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r * 2.6)),
    );
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(t * math.pi * 2 * 2);
    final ray = Paint()..color = const Color(0xFFFFE082).withValues(alpha: 0.8);
    for (var i = 0; i < 12; i++) {
      canvas.rotate(math.pi / 6);
      final path = Path()
        ..moveTo(-r * 0.16, -r * 1.15)
        ..lineTo(0, -r * 1.65)
        ..lineTo(r * 0.16, -r * 1.15)
        ..close();
      canvas.drawPath(path, ray);
    }
    canvas.restore();
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.35),
          colors: [Color(0xFFFFF176), Color(0xFFFFB300)],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    // Cute face
    final ink = Paint()..color = const Color(0xFF8D5A00);
    canvas.drawCircle(c + Offset(-r * 0.32, -r * 0.1), r * 0.09, ink);
    canvas.drawCircle(c + Offset(r * 0.32, -r * 0.1), r * 0.09, ink);
    canvas.drawArc(
      Rect.fromCircle(center: c + Offset(0, r * 0.1), radius: r * 0.35),
      0.35,
      math.pi - 0.7,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.08
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF8D5A00),
    );
    final blush = Paint()
      ..color = const Color(0xFFFF8A65).withValues(alpha: 0.55);
    canvas.drawCircle(c + Offset(-r * 0.58, r * 0.2), r * 0.13, blush);
    canvas.drawCircle(c + Offset(r * 0.58, r * 0.2), r * 0.13, blush);
  }

  void _cloud(Canvas canvas, Offset o, double s) {
    const puffs = [
      (0.0, 0.0, 26.0),
      (28.0, -14.0, 30.0),
      (60.0, -4.0, 26.0),
      (84.0, 8.0, 18.0),
      (-24.0, 8.0, 18.0),
    ];
    final shadow = Paint()
      ..color = const Color(0xFF7FA8D9).withValues(alpha: 0.35);
    final body = Paint()..color = Colors.white;
    for (final (dx, dy, r) in puffs) {
      canvas.drawCircle(o + Offset(dx * s, (dy + 7) * s), r * s, shadow);
    }
    for (final (dx, dy, r) in puffs) {
      canvas.drawCircle(o + Offset(dx * s, dy * s), r * s, body);
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(o.dx - 24 * s, o.dy, 108 * s, 26 * s),
        Radius.circular(13 * s),
      ),
      body,
    );
  }

  void _flower(Canvas canvas, Offset c, double r, Color color) {
    final petal = Paint()..color = color;
    for (var i = 0; i < 5; i++) {
      final a = i * math.pi * 2 / 5;
      canvas.drawCircle(
        c + Offset(math.cos(a) * r, math.sin(a) * r),
        r * 0.75,
        petal,
      );
    }
    canvas.drawCircle(c, r * 0.6, Paint()..color = const Color(0xFFFFB300));
  }

  @override
  bool shouldRepaint(_SkyPainter old) => old.p != p;
}
