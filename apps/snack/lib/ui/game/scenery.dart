import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../game/catalog.dart';
import '../../game/level.dart';
import '../../game/levels.dart';
import 'props.dart';

/// Painted, gently animated backdrop of a world (sky, sun, drifting clouds,
/// hills, sea…), drawn in world units over [view] (the visible part of the
/// world, which is wider or taller than 360 × 640 on most screens). Shaders
/// are cached per size, so a frame allocates almost nothing.
class Scenery {
  Scenery(this.theme) : style = kWorldStyles[theme]!;

  final WorldTheme theme;
  final WorldStyle style;

  final _fill = Paint()..isAntiAlias = true;
  final _line = Paint()
    ..isAntiAlias = true
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;
  Rect? _cachedView;
  Shader? _sky;
  Shader? _sea;
  ui.Picture? _static;

  /// Paints the backdrop. [horizon] is where the hills or the sea meet the
  /// ground (world units); [t] drives the animation.
  void paint(Canvas canvas, Rect view, double t, {double groundY = 600}) {
    if (_cachedView != view) {
      _cachedView = view;
      _sky = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [style.skyTop, style.skyBottom],
      ).createShader(Rect.fromLTRB(view.left, view.top, view.right, groundY));
      _sea = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF1FA9D6), Color(0xFF6FE0E8)],
      ).createShader(Rect.fromLTRB(view.left, 470, view.right, groundY));
      _static?.dispose();
      final recorder = ui.PictureRecorder();
      _paintStatic(Canvas(recorder), view, groundY);
      _static = recorder.endRecording();
    }
    _fill.color = const Color(0xFFFFFFFF);
    _fill.shader = _sky;
    canvas.drawRect(view, _fill);
    _fill.shader = null;
    switch (theme) {
      case WorldTheme.meadow:
        _sun(canvas, const Offset(300, 78), 30, t);
        _clouds(canvas, view, t, const Color(0xFFFFFFFF), 4);
      case WorldTheme.clouds:
        _twinkles(canvas, view, t);
        _clouds(canvas, view, t, const Color(0xFFFFF4FB), 5);
      case WorldTheme.beach:
        _sun(canvas, const Offset(70, 90), 28, t);
        _clouds(canvas, view, t, const Color(0xFFFFFFFF), 3);
        _gulls(canvas, view, t);
    }
    canvas.drawPicture(_static!);
    if (theme == WorldTheme.beach) _waves(canvas, view, t, groundY);
    // Below the ground slab on tall screens.
    if (view.bottom > groundY + 40) {
      _fill.color = style.groundBottom;
      canvas.drawRect(
        Rect.fromLTRB(view.left, groundY + 40, view.right, view.bottom),
        _fill,
      );
    }
  }

  void dispose() {
    _static?.dispose();
    _static = null;
  }

  void _paintStatic(Canvas canvas, Rect view, double groundY) {
    switch (theme) {
      case WorldTheme.meadow:
        _hills(canvas, view, 515, 26, const Color(0xFFB9EBA8), 0.9, 1.3);
        _trees(canvas, view, 515);
        _hills(canvas, view, 560, 18, const Color(0xFF9EDF8A), 2.4, 2.1);
      case WorldTheme.clouds:
        _rainbow(canvas);
        _cloudBank(canvas, view, 520, const Color(0xFFFFD3EC), 30, 3);
        _cloudBank(canvas, view, 566, const Color(0xFFF1E4FF), 24, 7);
      case WorldTheme.beach:
        _fill.color = const Color(0xFFFFFFFF);
        _fill.shader = _sea;
        canvas.drawRect(
          Rect.fromLTRB(view.left, 470, view.right, groundY + 4),
          _fill,
        );
        _fill.shader = null;
        _island(canvas, 270, 470);
    }
  }

  void _sun(Canvas canvas, Offset c, double r, double t) {
    _fill.color = const Color(0xFFFFFFFF);
    _fill.shader = RadialGradient(
      colors: [
        const Color(0xFFFFF59D).withValues(alpha: 0.75),
        const Color(0xFFFFF59D).withValues(alpha: 0),
      ],
    ).createShader(Rect.fromCircle(center: c, radius: r * 2.6));
    canvas.drawCircle(c, r * 2.6, _fill);
    _fill.shader = null;
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(t * 0.15);
    _fill.color = const Color(0xFFFFE082).withValues(alpha: 0.8);
    for (var i = 0; i < 12; i++) {
      canvas.rotate(math.pi / 6);
      canvas.drawPath(
        Path()
          ..moveTo(-r * 0.15, -r * 1.15)
          ..lineTo(0, -r * 1.6)
          ..lineTo(r * 0.15, -r * 1.15)
          ..close(),
        _fill,
      );
    }
    canvas.restore();
    _fill.color = const Color(0xFFFFFFFF);
    _fill.shader = const RadialGradient(
      center: Alignment(-0.3, -0.35),
      colors: [Color(0xFFFFF176), Color(0xFFFFB300)],
    ).createShader(Rect.fromCircle(center: c, radius: r));
    canvas.drawCircle(c, r, _fill);
    _fill.shader = null;
    // A sleepy smile.
    _line
      ..color = const Color(0xFF9A6200)
      ..strokeWidth = r * 0.08;
    canvas.drawArc(
      Rect.fromCircle(
        center: c + Offset(-r * 0.32, -r * 0.08),
        radius: r * 0.13,
      ),
      0.2,
      math.pi - 0.4,
      false,
      _line,
    );
    canvas.drawArc(
      Rect.fromCircle(
        center: c + Offset(r * 0.32, -r * 0.08),
        radius: r * 0.13,
      ),
      0.2,
      math.pi - 0.4,
      false,
      _line,
    );
    canvas.drawArc(
      Rect.fromCircle(center: c + Offset(0, r * 0.12), radius: r * 0.33),
      0.4,
      math.pi - 0.8,
      false,
      _line,
    );
    _fill.color = const Color(0xFFFF8A65).withValues(alpha: 0.5);
    canvas.drawCircle(c + Offset(-r * 0.58, r * 0.2), r * 0.13, _fill);
    canvas.drawCircle(c + Offset(r * 0.58, r * 0.2), r * 0.13, _fill);
  }

  void _clouds(Canvas canvas, Rect view, double t, Color color, int count) {
    const rows = [
      (0.0, 70.0, 1.0, 6.0),
      (0.37, 150.0, 0.7, 9.0),
      (0.71, 240.0, 0.85, 7.5),
      (0.18, 330.0, 0.55, 12.0),
      (0.55, 410.0, 0.65, 10.0),
    ];
    final span = view.width + 220;
    for (var i = 0; i < count; i++) {
      final (phase, y, scale, speed) = rows[i];
      final x = view.left - 110 + ((phase * span + t * speed) % span);
      _cloud(canvas, Offset(x, y), scale * 1.1, color);
    }
  }

  void _cloud(Canvas canvas, Offset o, double s, Color color) {
    const puffs = [
      (0.0, 0.0, 22.0),
      (24.0, -12.0, 26.0),
      (52.0, -3.0, 22.0),
      (72.0, 7.0, 15.0),
      (-20.0, 7.0, 15.0),
    ];
    _fill.color = const Color(0xFF7FA8D9).withValues(alpha: 0.25);
    for (final (dx, dy, r) in puffs) {
      canvas.drawCircle(o + Offset(dx * s, (dy + 6) * s), r * s, _fill);
    }
    _fill.color = color;
    for (final (dx, dy, r) in puffs) {
      canvas.drawCircle(o + Offset(dx * s, dy * s), r * s, _fill);
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(o.dx - 20 * s, o.dy, 92 * s, 22 * s),
        Radius.circular(11 * s),
      ),
      _fill,
    );
  }

  void _hills(
    Canvas canvas,
    Rect view,
    double base,
    double amp,
    Color color,
    double phase,
    double freq,
  ) {
    final path = Path()..moveTo(view.left, view.bottom);
    for (var x = view.left; x <= view.right + 6; x += 6) {
      final y = base + math.sin(x / 360 * math.pi * freq + phase) * amp;
      path.lineTo(x, y);
    }
    path
      ..lineTo(view.right, view.bottom)
      ..close();
    _fill.color = color;
    canvas.drawPath(path, _fill);
  }

  void _trees(Canvas canvas, Rect view, double base) {
    for (final (x, s) in const [
      (40.0, 1.0),
      (120.0, 0.8),
      (230.0, 1.1),
      (330.0, 0.85),
    ]) {
      final y = base + math.sin(x / 360 * math.pi * 1.3 + 0.9) * 26;
      _fill.color = const Color(0xFF9B6B43);
      canvas.drawRect(
        Rect.fromLTWH(x - 2.5 * s, y - 16 * s, 5 * s, 18 * s),
        _fill,
      );
      _fill.color = const Color(0xFF6CC062);
      canvas.drawCircle(Offset(x, y - 24 * s), 13 * s, _fill);
      canvas.drawCircle(Offset(x - 8 * s, y - 17 * s), 9 * s, _fill);
      canvas.drawCircle(Offset(x + 8 * s, y - 17 * s), 9 * s, _fill);
      _fill.color = Colors.white.withValues(alpha: 0.25);
      canvas.drawCircle(Offset(x - 4 * s, y - 29 * s), 4 * s, _fill);
    }
  }

  void _rainbow(Canvas canvas) {
    const colors = [
      Color(0xFFFF8FA3),
      Color(0xFFFFC48F),
      Color(0xFFFFF09A),
      Color(0xFFA7F0A0),
      Color(0xFF9AD7FF),
      Color(0xFFC6A8FF),
    ];
    for (var i = 0; i < colors.length; i++) {
      _line
        ..color = colors[i].withValues(alpha: 0.5)
        ..strokeWidth = 9;
      canvas.drawArc(
        Rect.fromCircle(center: const Offset(190, 560), radius: 250 - i * 9),
        math.pi,
        math.pi,
        false,
        _line,
      );
    }
  }

  void _cloudBank(
    Canvas canvas,
    Rect view,
    double base,
    Color color,
    double r,
    int seed,
  ) {
    _fill.color = color;
    final rnd = math.Random(seed);
    for (var x = view.left - r; x <= view.right + r; x += r * 1.2) {
      canvas.drawCircle(Offset(x, base + rnd.nextDouble() * 10), r, _fill);
    }
    canvas.drawRect(
      Rect.fromLTRB(view.left, base, view.right, view.bottom),
      _fill,
    );
  }

  void _twinkles(Canvas canvas, Rect view, double t) {
    for (var i = 0; i < 14; i++) {
      final rnd = math.Random(i * 7 + 1);
      final x = view.left + rnd.nextDouble() * view.width;
      final y = 30 + rnd.nextDouble() * 360;
      final a = 0.4 + 0.6 * (0.5 + 0.5 * math.sin(t * 2.2 + i * 1.7));
      final s = 2.5 + rnd.nextDouble() * 3;
      _fill.color = Colors.white.withValues(alpha: a);
      canvas.drawPath(
        Path()
          ..moveTo(x, y - s * 2)
          ..quadraticBezierTo(x, y, x + s * 2, y)
          ..quadraticBezierTo(x, y, x, y + s * 2)
          ..quadraticBezierTo(x, y, x - s * 2, y)
          ..quadraticBezierTo(x, y, x, y - s * 2),
        _fill,
      );
    }
  }

  void _island(Canvas canvas, double x, double y) {
    _fill.color = const Color(0xFF7FCF8C);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, y + 2), width: 90, height: 18),
      _fill,
    );
    _fill.color = const Color(0xFFF3D598);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(x, y + 4), width: 100, height: 10),
      _fill,
    );
    // Palm.
    _line
      ..color = const Color(0xFF9B6B43)
      ..strokeWidth = 4;
    canvas.drawPath(
      Path()
        ..moveTo(x - 6, y)
        ..quadraticBezierTo(x - 4, y - 24, x + 6, y - 44),
      _line,
    );
    _fill.color = const Color(0xFF3FAF6A);
    for (final a in const [-2.6, -1.9, -1.2, -0.5, 0.2]) {
      canvas.save();
      canvas.translate(x + 6, y - 44);
      canvas.rotate(a);
      canvas.drawOval(const Rect.fromLTWH(0, -4, 26, 8), _fill);
      canvas.restore();
    }
  }

  void _waves(Canvas canvas, Rect view, double t, double groundY) {
    _line
      ..color = Colors.white.withValues(alpha: 0.55)
      ..strokeWidth = 2;
    for (var row = 0; row < 4; row++) {
      final y = 490.0 + row * 26;
      final path = Path();
      final shift = (t * (14 + row * 5)) % 40;
      for (var x = view.left - 40 + shift; x < view.right; x += 40) {
        path
          ..moveTo(x, y)
          ..quadraticBezierTo(x + 10, y - 4, x + 20, y);
      }
      canvas.drawPath(path, _line);
    }
  }

  void _gulls(Canvas canvas, Rect view, double t) {
    _line
      ..color = const Color(0xFF4B6680)
      ..strokeWidth = 2;
    for (var i = 0; i < 2; i++) {
      final x =
          view.left + ((t * (18 + i * 7) + i * 170) % (view.width + 60)) - 30;
      final y = 160.0 + i * 50 + math.sin(t * 1.5 + i) * 6;
      final flap = math.sin(t * 6 + i) * 3;
      canvas.drawPath(
        Path()
          ..moveTo(x - 9, y - 2 + flap)
          ..quadraticBezierTo(x - 4, y - 6, x, y)
          ..quadraticBezierTo(x + 4, y - 6, x + 9, y - 2 + flap),
        _line,
      );
    }
  }
}

/// A world's painted backdrop as a widget (title screen, map), scaled so
/// the world's width fills the screen.
class SceneryView extends StatefulWidget {
  const SceneryView({super.key, required this.theme});

  final WorldTheme theme;

  @override
  State<SceneryView> createState() => _SceneryViewState();
}

class _SceneryViewState extends State<SceneryView>
    with SingleTickerProviderStateMixin {
  late Scenery _scenery = Scenery(widget.theme);
  late final Ticker _ticker = createTicker(_tick);
  final _time = ValueNotifier<double>(0);

  @override
  void didUpdateWidget(SceneryView old) {
    super.didUpdateWidget(old);
    if (old.theme != widget.theme) {
      _scenery.dispose();
      _scenery = Scenery(widget.theme);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _ticker.stop();
    } else if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  void _tick(Duration elapsed) => _time.value = elapsed.inMicroseconds / 1e6;

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    _scenery.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _SceneryPainter(_scenery, _time),
      size: Size.infinite,
    ),
  );
}

class _SceneryPainter extends CustomPainter {
  _SceneryPainter(this.scenery, this.time) : super(repaint: time);

  final Scenery scenery;
  final ValueNotifier<double> time;

  @override
  void paint(Canvas canvas, Size size) {
    // Fit the world's width; the ground stays at the bottom of the screen.
    final s = size.width / 360;
    final groundScreen = size.height - 70;
    final oy = groundScreen - 600 * s;
    canvas.save();
    canvas.translate(0, oy);
    canvas.scale(s);
    final view = Rect.fromLTRB(0, -oy / s, 360, (size.height - oy) / s);
    scenery.paint(canvas, view, time.value);
    // The world's ground along the bottom.
    paintBlock(
      canvas,
      const BlockDef(180, 630, 360, 60),
      scenery.theme,
      scenery.style,
      extendLeft: 10,
      extendRight: 10,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SceneryPainter old) => old.scenery != scenery;
}
