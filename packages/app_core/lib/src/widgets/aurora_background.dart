import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Slowly drifting soft color blobs behind the content, tinted with the
/// brand colors. Cheap to render (radial gradients, no blur) and paused when
/// the OS asks to reduce motion or the route is not visible.
class AuroraBackground extends StatefulWidget {
  const AuroraBackground({super.key, required this.child, this.intensity = 1});

  final Widget child;

  /// 0..1 multiplier for blob opacity.
  final double intensity;

  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 28),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brand = BrandTheme.of(context);
    return Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _AuroraPainter(
                animation: _controller,
                colors: brand.blobs,
                intensity: widget.intensity,
              ),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _AuroraPainter extends CustomPainter {
  _AuroraPainter({
    required this.animation,
    required this.colors,
    required this.intensity,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final List<Color> colors;
  final double intensity;

  @override
  void paint(Canvas canvas, Size size) {
    if (colors.isEmpty || size.isEmpty) return;
    final t = animation.value * 2 * math.pi;
    for (var i = 0; i < colors.length; i++) {
      final phase = i * 2.1;
      final cx = size.width * (0.15 + 0.7 * (0.5 + 0.5 * math.sin(t + phase)));
      final cy =
          size.height * (0.02 + 0.32 * (0.5 + 0.5 * math.cos(t * 0.8 + phase)));
      final radius = size.width * (0.75 + 0.1 * math.sin(t * 1.3 + phase));
      final center = Offset(cx, cy);
      final color = colors[i].withValues(alpha: colors[i].a * intensity);
      final paint = Paint()
        ..shader = RadialGradient(colors: [color, color.withValues(alpha: 0)])
            .createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(_AuroraPainter old) =>
      old.colors != colors || old.intensity != intensity;
}
