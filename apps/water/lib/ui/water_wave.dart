import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

/// Animated water level with two layered sine waves and rising bubbles.
/// The level eases to new values; the waves loop continuously.
class WaterWave extends StatefulWidget {
  const WaterWave({
    super.key,
    required this.progress,
    required this.colors,
    this.child,
  });

  /// 0..1 (values above 1 are shown full).
  final double progress;
  final List<Color> colors;
  final Widget? child;

  @override
  State<WaterWave> createState() => _WaterWaveState();
}

class _WaterWaveState extends State<WaterWave>
    with SingleTickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _loop.stop();
    } else if (!_loop.isAnimating) {
      _loop.repeat();
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: widget.progress.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 1200),
      curve: Curves.easeOutCubic,
      builder: (context, level, child) => CustomPaint(
        painter: _WavePainter(
          loop: _loop,
          level: level,
          colors: widget.colors,
          empty: scheme.primary.withValues(alpha: 0.06),
        ),
        child: child,
      ),
      child: Center(child: widget.child),
    );
  }
}

class _WavePainter extends CustomPainter {
  _WavePainter({
    required this.loop,
    required this.level,
    required this.colors,
    required this.empty,
  }) : super(repaint: loop);

  final Animation<double> loop;
  final double level;
  final List<Color> colors;
  final Color empty;

  static final _bubbles = List.generate(9, (i) {
    final r = math.Random(i * 7919);
    return (
      x: r.nextDouble(),
      size: 3 + r.nextDouble() * 5,
      speed: 0.4 + r.nextDouble() * 0.6,
      phase: r.nextDouble(),
    );
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(Radii.xl),
    );
    canvas.save();
    canvas.clipRRect(rrect);
    canvas.drawRRect(rrect, Paint()..color = empty);

    final t = loop.value * 2 * math.pi;
    // Keep a sliver visible when empty and a little headroom when full.
    final surface = size.height * (1 - (0.04 + level * 0.92));
    final amplitude = 6 + 4 * (1 - level);

    Path wave(double phase, double amp, double freq) {
      final path = Path()..moveTo(0, size.height);
      for (var x = 0.0; x <= size.width; x += 4) {
        final y =
            surface +
            math.sin((x / size.width) * freq * 2 * math.pi + phase) * amp;
        path.lineTo(x, y);
      }
      return path
        ..lineTo(size.width, size.height)
        ..close();
    }

    final shader =
        LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ).createShader(
          Offset(0, surface - amplitude) & Size(size.width, size.height),
        );

    canvas.drawPath(
      wave(t + math.pi, amplitude * 0.8, 1.2),
      Paint()..color = colors.last.withValues(alpha: 0.35),
    );
    canvas.drawPath(wave(t, amplitude, 1.0), Paint()..shader = shader);

    // Bubbles rise through the water only.
    final bubblePaint = Paint()..color = Colors.white.withValues(alpha: 0.35);
    final waterHeight = size.height - surface;
    if (waterHeight > 20) {
      for (final b in _bubbles) {
        final p = (loop.value * b.speed + b.phase) % 1.0;
        final y = size.height - p * waterHeight;
        final x = b.x * size.width + math.sin(t * 2 + b.phase * 6) * 6;
        canvas.drawCircle(Offset(x, y), b.size * (0.6 + 0.4 * p), bubblePaint);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_WavePainter old) =>
      old.level != level || old.colors != colors || old.empty != empty;
}
