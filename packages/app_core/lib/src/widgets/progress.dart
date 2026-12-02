import 'dart:math' as math;

import 'package:intl/intl.dart';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.dart';

/// Gradient progress ring with a soft glow; animates between values.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.progress,
    this.size = 120,
    this.stroke = 12,
    this.colors,
    this.child,
    this.duration = Motion.slower,
  });

  final double progress;
  final double size;
  final double stroke;
  final List<Color>? colors;
  final Widget? child;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final gradient = colors ?? BrandTheme.of(context).gradient;
    // "%25" in Turkish, "25%" in English: the locale's own percent pattern.
    final percent = NumberFormat.percentPattern(
      Localizations.maybeLocaleOf(context)?.toLanguageTag(),
    ).format(progress.clamp(0, 1));
    return Semantics(
      value: percent,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: progress.clamp(0.0, 1.0)),
        duration: duration,
        curve: Motion.emphasized,
        builder: (context, value, child) => CustomPaint(
          painter: _RingPainter(
            value: value,
            stroke: stroke,
            colors: gradient,
            track: scheme.onSurface.withValues(alpha: 0.07),
          ),
          child: child,
        ),
        child: SizedBox.square(
          dimension: size,
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.value,
    required this.stroke,
    required this.colors,
    required this.track,
  });

  final double value;
  final double stroke;
  final List<Color> colors;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(stroke / 2 + 2);
    canvas.drawArc(
      arcRect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = track,
    );
    if (value <= 0) return;
    final sweep = math.pi * 2 * value;
    final gradientColors = colors.length == 1 ? [colors[0], colors[0]] : colors;
    final shader = SweepGradient(
      colors: [...gradientColors, gradientColors.first],
      transform: const GradientRotation(-math.pi / 2),
    ).createShader(arcRect);
    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = gradientColors.first.withValues(alpha: 0.35)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, stroke * 0.7);
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = shader;
    canvas.drawArc(arcRect, -math.pi / 2, sweep, false, glow);
    canvas.drawArc(arcRect, -math.pi / 2, sweep, false, arc);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.colors != colors || old.track != track;
}

/// Number that counts up/down smoothly to [value].
class AnimatedCount extends StatelessWidget {
  const AnimatedCount({
    super.key,
    required this.value,
    this.style,
    this.format,
    this.duration = Motion.slower,
  });

  final num value;
  final TextStyle? style;
  final String Function(num value)? format;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: duration,
      curve: Motion.emphasized,
      builder: (context, v, _) => Text(
        format?.call(v) ?? v.round().toString(),
        style: (style ?? const TextStyle()).copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

@immutable
class BarDatum {
  const BarDatum({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final double value;
  final bool highlight;
}

/// Minimal animated bar chart (no chart dependency, matches the design).
class AnimatedBarChart extends StatelessWidget {
  const AnimatedBarChart({
    super.key,
    required this.bars,
    this.height = 160,
    this.maxValue,
    this.goal,
    this.valueLabel,
  });

  final List<BarDatum> bars;
  final double height;
  final double? maxValue;

  /// Draws a dashed goal line at this value.
  final double? goal;
  final String Function(double value)? valueLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    final peak = [
      maxValue ?? 0,
      goal ?? 0,
      for (final b in bars) b.value,
    ].reduce(math.max);
    final max = peak <= 0 ? 1.0 : peak;
    final n = bars.length;

    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          const labelSpace = 22.0;
          const valueSpace = 18.0;
          final barArea = constraints.maxHeight - labelSpace - valueSpace;
          return Stack(
            children: [
              if (goal != null && goal! > 0)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: labelSpace + barArea * (goal! / max),
                  child: CustomPaint(
                    painter: _DashPainter(
                      theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
                    ),
                    size: const Size(double.infinity, 1),
                  ),
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < n; i++)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: n > 10 ? 2 : 5,
                        ),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: bars[i].value / max),
                          duration: const Duration(milliseconds: 900),
                          curve: Interval(
                            (i / n) * 0.4,
                            0.6 + (i / n) * 0.4,
                            curve: Curves.easeOutCubic,
                          ),
                          builder: (context, f, _) => Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              SizedBox(
                                height: valueSpace,
                                child: bars[i].highlight && valueLabel != null
                                    ? FittedBox(
                                        child: Text(
                                          valueLabel!(bars[i].value),
                                          style: theme.textTheme.labelSmall,
                                        ),
                                      )
                                    : null,
                              ),
                              Container(
                                height: math.max(4, barArea * f),
                                decoration: BoxDecoration(
                                  // Brand gradient for every bar; the
                                  // highlighted one (usually today) at full
                                  // strength, the rest translucent.
                                  gradient: LinearGradient(
                                    colors: [
                                      for (final c in brand.gradient.reversed)
                                        bars[i].highlight
                                            ? c
                                            : c.withValues(
                                                alpha:
                                                    theme.brightness ==
                                                        Brightness.dark
                                                    ? 0.5
                                                    : 0.34,
                                              ),
                                    ],
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    n > 10 ? 4 : 8,
                                  ),
                                ),
                              ),
                              SizedBox(
                                height: labelSpace,
                                // Shrinks to fit rather than wrapping out of
                                // sight: "Cum" (Friday in Turkish) showed as
                                // "Cu" at large text.
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    bars[i].label,
                                    maxLines: 1,
                                    softWrap: false,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: bars[i].highlight
                                          ? theme.colorScheme.onSurface
                                          : theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DashPainter extends CustomPainter {
  _DashPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2;
    var x = 0.0;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(math.min(x + 5, size.width), 0),
        paint,
      );
      x += 9;
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}
