import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import 'mood_style.dart';

/// A hand-drawn mood face. [mood] is continuous (1 = awful … 5 = great),
/// so the expression can morph between levels: the mouth bends from a
/// frown to an open smile, worried brows fade in below "bad", cheeks blush
/// above "okay" and the eyes close happily at "great".
class MoodFace extends StatelessWidget {
  const MoodFace({
    super.key,
    required this.mood,
    this.size = 56,
    this.blink = 1,
    this.muted = 0,
    this.shadow = true,
  });

  final double mood;
  final double size;

  /// Eye openness, 1 = open.
  final double blink;

  /// 0 = full color, 1 = greyed out (not selected).
  final double muted;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: MoodFacePainter(
        mood: mood,
        blink: blink,
        muted: muted,
        shadow: shadow,
        dark: Theme.of(context).brightness == Brightness.dark,
      ),
    );
  }
}

class MoodFacePainter extends CustomPainter {
  MoodFacePainter({
    required this.mood,
    this.blink = 1,
    this.muted = 0,
    this.shadow = true,
    this.dark = false,
  });

  final double mood;
  final double blink;
  final double muted;
  final bool shadow;
  final bool dark;

  static const _ink = Color(0xFF263042);
  static const _grey = Color(0xFFB9BEC9);

  @override
  void paint(Canvas canvas, Size size) {
    final m = mood.clamp(1.0, 5.0);
    final t = (m - 3) / 2; // -1 frown … +1 big smile
    final center = size.center(Offset.zero);
    final r = size.shortestSide / 2 * (shadow ? 0.9 : 0.98);
    var base = moodColorAt(m);
    if (muted > 0) {
      base = Color.lerp(base, dark ? const Color(0xFF5A606C) : _grey, muted)!;
    }
    final ink = _ink.withValues(alpha: 0.9 - 0.35 * muted);

    if (shadow) {
      canvas.drawCircle(
        center + Offset(0, r * 0.1),
        r * 0.94,
        Paint()
          ..color = base.withValues(alpha: 0.38 * (1 - muted * 0.7))
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.16),
      );
    }

    // Face with a soft light from the top left.
    final faceRect = Rect.fromCircle(center: center, radius: r);
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.45),
          radius: 1.05,
          colors: [
            Color.lerp(base, Colors.white, 0.38)!,
            base,
            Color.lerp(base, Colors.black, 0.08)!,
          ],
          stops: const [0, 0.62, 1],
        ).createShader(faceRect),
    );
    // Gloss.
    canvas.drawOval(
      Rect.fromCenter(
        center: center + Offset(-r * 0.32, -r * 0.5),
        width: r * 0.62,
        height: r * 0.3,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.22),
    );

    // Cheeks.
    final blush = ((m - 3.4) / 1.4).clamp(0.0, 1.0) * (1 - muted);
    if (blush > 0) {
      final cheek = Paint()
        ..color = const Color(0xFFFF7A8A).withValues(alpha: 0.38 * blush)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.05);
      for (final dx in [-1, 1]) {
        canvas.drawCircle(
          center + Offset(dx * r * 0.56, r * 0.2),
          r * 0.13,
          cheek,
        );
      }
    }

    final stroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = r * 0.085;
    final fill = Paint()..color = ink;

    // Eyes.
    final eyeY = center.dy - r * 0.14;
    final happy = ((m - 4.35) / 0.4).clamp(0.0, 1.0);
    for (final dx in [-1, 1]) {
      final eye = Offset(center.dx + dx * r * 0.36, eyeY);
      if (happy >= 0.5) {
        // Smiling eyes: ∩ arcs.
        final path = Path()
          ..moveTo(eye.dx - r * 0.13, eye.dy + r * 0.04)
          ..quadraticBezierTo(
            eye.dx,
            eye.dy - r * 0.16,
            eye.dx + r * 0.13,
            eye.dy + r * 0.04,
          );
        canvas.drawPath(path, stroke);
      } else {
        final h = r * 0.24 * math.max(blink, 0.12);
        canvas.drawOval(
          Rect.fromCenter(center: eye, width: r * 0.16, height: h),
          fill,
        );
        if (blink > 0.6) {
          canvas.drawCircle(
            eye + Offset(r * 0.03, -h * 0.22),
            r * 0.035,
            Paint()..color = Colors.white.withValues(alpha: 0.85),
          );
        }
      }
    }

    // Worried brows below "okay".
    final worry = ((2.6 - m) / 1.6).clamp(0.0, 1.0);
    if (worry > 0) {
      final brow = Paint()
        ..color = ink.withValues(alpha: ink.a * worry)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = r * 0.07;
      for (final dx in [-1, 1]) {
        final outer = Offset(center.dx + dx * r * 0.54, eyeY - r * 0.2);
        final inner = Offset(
          center.dx + dx * r * 0.2,
          eyeY - r * 0.2 - r * 0.14 * worry,
        );
        canvas.drawLine(outer, inner, brow);
      }
    }

    // Mouth: one curve from frown to smile; it opens up near "great".
    final mouthY = center.dy + r * 0.34;
    final halfWidth = r * (0.3 + 0.08 * t.abs());
    final lift = r * 0.06 * t;
    final left = Offset(center.dx - halfWidth, mouthY - lift);
    final right = Offset(center.dx + halfWidth, mouthY - lift);
    final bend = r * 0.34 * t;
    final upper = Path()
      ..moveTo(left.dx, left.dy)
      ..quadraticBezierTo(center.dx, mouthY + bend, right.dx, right.dy);
    final open = ((m - 4.2) / 0.8).clamp(0.0, 1.0);
    if (open > 0) {
      final upperCtrl = mouthY + bend * (1 - 0.75 * open);
      final lowerCtrl = mouthY + bend + r * 0.3 * open;
      final mouth = Path()
        ..moveTo(left.dx, left.dy)
        ..quadraticBezierTo(center.dx, upperCtrl, right.dx, right.dy)
        ..quadraticBezierTo(center.dx, lowerCtrl, left.dx, left.dy)
        ..close();
      canvas.drawPath(mouth, fill);
      canvas.save();
      canvas.clipPath(mouth);
      canvas.drawCircle(
        Offset(center.dx, lowerCtrl - r * 0.06),
        r * 0.2,
        Paint()..color = const Color(0xFFFF8A8A).withValues(alpha: 0.95),
      );
      canvas.restore();
      canvas.drawPath(mouth, stroke..strokeWidth = r * 0.06);
    } else {
      canvas.drawPath(upper, stroke);
    }
  }

  @override
  bool shouldRepaint(MoodFacePainter old) =>
      old.mood != mood ||
      old.blink != blink ||
      old.muted != muted ||
      old.shadow != shadow ||
      old.dark != dark;
}

/// A [MoodFace] that morphs smoothly when [mood] changes, pops with a
/// springy bounce each time [bounceKey] changes, and blinks now and then.
class AnimatedMoodFace extends StatefulWidget {
  const AnimatedMoodFace({
    super.key,
    required this.mood,
    this.size = 140,
    this.bounceKey,
    this.blinking = true,
  });

  final double mood;
  final double size;

  /// Change it (e.g. a tap counter) to replay the bounce.
  final Object? bounceKey;
  final bool blinking;

  @override
  State<AnimatedMoodFace> createState() => _AnimatedMoodFaceState();
}

class _AnimatedMoodFaceState extends State<AnimatedMoodFace>
    with TickerProviderStateMixin {
  late final AnimationController _bounce = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    value: 1,
  );
  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.disableAnimationsOf(context);
    if (widget.blinking && !still && !_blink.isAnimating) {
      _blink.repeat();
    } else if (still) {
      _blink.stop();
    }
  }

  @override
  void didUpdateWidget(AnimatedMoodFace old) {
    super.didUpdateWidget(old);
    if (old.bounceKey != widget.bounceKey) _bounce.forward(from: 0);
  }

  @override
  void dispose() {
    _bounce.dispose();
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: widget.mood),
      duration: Motion.slower,
      curve: Motion.emphasized,
      builder: (context, mood, _) => AnimatedBuilder(
        animation: Listenable.merge([_bounce, _blink]),
        builder: (context, _) {
          final b = _bounce.value;
          final scale = b >= 1
              ? 1.0
              : 0.82 + 0.18 * Curves.elasticOut.transform(b);
          final v = _blink.value;
          final open = v < 0.93
              ? 1.0
              : 1 - math.sin(math.pi * (v - 0.93) / 0.07);
          return Transform.scale(
            scale: scale,
            child: MoodFace(mood: mood, size: widget.size, blink: open),
          );
        },
      ),
    );
  }
}
