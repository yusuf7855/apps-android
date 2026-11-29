import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class ConfettiController extends ChangeNotifier {
  void burst() => notifyListeners();
}

/// Lightweight particle confetti drawn over [child]. Celebrations (goal
/// reached, streak milestone) create the dopamine loop that brings users
/// back tomorrow.
class ConfettiOverlay extends StatefulWidget {
  const ConfettiOverlay({
    super.key,
    required this.controller,
    required this.child,
    this.particleCount = 110,
  });

  final ConfettiController controller;
  final Widget child;
  final int particleCount;

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _Particle {
  _Particle({
    required this.position,
    required this.velocity,
    required this.color,
    required this.size,
    required this.spin,
    required this.isCircle,
  });

  Offset position;
  Offset velocity;
  final Color color;
  final Size size;
  final double spin;
  final bool isCircle;
  double rotation = 0;
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  static const _lifetime = 2.6;
  final _random = math.Random();
  final _particles = <_Particle>[];
  final _repaint = ValueNotifier<int>(0);
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  double _age = 0;
  Size _size = Size.zero;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_burst);
  }

  @override
  void didUpdateWidget(ConfettiOverlay old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_burst);
      widget.controller.addListener(_burst);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_burst);
    _ticker.dispose();
    _repaint.dispose();
    super.dispose();
  }

  void _burst() {
    if (!mounted || _size.isEmpty) return;
    if (MediaQuery.disableAnimationsOf(context)) return;
    final brand = BrandTheme.of(context);
    final colors = [
      ...brand.gradient,
      const Color(0xFFFFC145),
      const Color(0xFF4ADE80),
      const Color(0xFFFF6B9A),
      const Color(0xFF60A5FA),
    ];
    final origin = Offset(_size.width / 2, _size.height * 0.28);
    for (var i = 0; i < widget.particleCount; i++) {
      final angle = -math.pi / 2 + (_random.nextDouble() - 0.5) * math.pi * 1.1;
      final speed = 380 + _random.nextDouble() * 620;
      _particles.add(
        _Particle(
          position: origin,
          velocity: Offset(math.cos(angle) * speed, math.sin(angle) * speed),
          color: colors[_random.nextInt(colors.length)],
          size: Size(
            6 + _random.nextDouble() * 6,
            9 + _random.nextDouble() * 8,
          ),
          spin: (_random.nextDouble() - 0.5) * 14,
          isCircle: _random.nextDouble() < 0.25,
        ),
      );
    }
    _age = 0;
    _last = Duration.zero;
    if (!_ticker.isActive) _ticker.start();
  }

  void _tick(Duration elapsed) {
    final dt = _last == Duration.zero
        ? 1 / 60
        : (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    _age += dt;
    for (final p in _particles) {
      p.velocity = Offset(
        p.velocity.dx * 0.985,
        p.velocity.dy * 0.985 + 1100 * dt,
      );
      p.position += p.velocity * dt;
      p.rotation += p.spin * dt;
    }
    if (_age > _lifetime) {
      _particles.clear();
      _ticker.stop();
    }
    _repaint.value++;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _size = constraints.biggest;
        return Stack(
          children: [
            widget.child,
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _ConfettiPainter(
                      particles: _particles,
                      repaint: _repaint,
                      opacity: () => (1 - ((_age - (_lifetime - 0.7)) / 0.7))
                          .clamp(0.0, 1.0),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({
    required this.particles,
    required Listenable repaint,
    required this.opacity,
  }) : super(repaint: repaint);

  final List<_Particle> particles;
  final double Function() opacity;

  @override
  void paint(Canvas canvas, Size size) {
    if (particles.isEmpty) return;
    final alpha = opacity();
    final paint = Paint();
    for (final p in particles) {
      paint.color = p.color.withValues(alpha: alpha);
      canvas.save();
      canvas.translate(p.position.dx, p.position.dy);
      canvas.rotate(p.rotation);
      if (p.isCircle) {
        canvas.drawCircle(Offset.zero, p.size.width / 2, paint);
      } else {
        // Fake 3D flutter by squashing the width over time.
        final w = p.size.width * math.cos(p.rotation * 1.7).abs().clamp(0.2, 1);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: w,
              height: p.size.height,
            ),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => true;
}
