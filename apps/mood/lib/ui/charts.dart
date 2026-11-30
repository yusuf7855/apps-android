import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import 'mood_face.dart';
import 'mood_style.dart';

/// Mood over time: a smooth line from awful (bottom) to great (top), tinted
/// by mood, with little faces as the y axis. Gaps (no check-ins) are
/// bridged. Draws itself in from left to right.
class MoodLineChart extends StatelessWidget {
  const MoodLineChart({super.key, required this.points, this.height = 190});

  final List<TrendPoint> points;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = localeTag(context);
    final format = DateFormat.MMMd(locale);
    const axis = 26.0;
    const labels = 20.0;
    final firstDate = points.isEmpty ? null : points.first.start;
    final lastDate = points.isEmpty ? null : points.last.start;
    return SizedBox(
      height: height,
      child: Row(
        children: [
          // Faces as y-axis labels, great on top.
          SizedBox(
            width: axis,
            child: Padding(
              padding: const EdgeInsets.only(bottom: labels),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var m = 5; m >= 1; m--)
                    MoodFace(mood: m.toDouble(), size: 18, shadow: false),
                ],
              ),
            ),
          ),
          const Gap(Space.xs),
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey(points.length),
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 1100),
                    curve: Curves.easeOutCubic,
                    builder: (context, t, _) => CustomPaint(
                      size: Size.infinite,
                      painter: _LinePainter(
                        points: points,
                        progress: t,
                        grid: theme.colorScheme.onSurface.withValues(
                          alpha: 0.07,
                        ),
                        dot: theme.colorScheme.surfaceContainerLow,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: labels,
                  child: firstDate == null
                      ? null
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              format.format(firstDate),
                              style: theme.textTheme.labelSmall,
                            ),
                            Text(
                              format.format(lastDate!),
                              style: theme.textTheme.labelSmall,
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter({
    required this.points,
    required this.progress,
    required this.grid,
    required this.dot,
  });

  final List<TrendPoint> points;
  final double progress;
  final Color grid;
  final Color dot;

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 9.0; // room for the stroke at the top and bottom
    double yFor(double v) => pad + (size.height - 2 * pad) * (1 - (v - 1) / 4);
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var m = 1; m <= 5; m++) {
      canvas.drawLine(
        Offset(0, yFor(m.toDouble())),
        Offset(size.width, yFor(m.toDouble())),
        gridPaint,
      );
    }
    final n = points.length;
    if (n == 0) return;
    final step = n == 1 ? 0.0 : size.width / (n - 1);
    final pts = <Offset>[
      for (var i = 0; i < n; i++)
        if (points[i].average != null)
          Offset(n == 1 ? size.width / 2 : i * step, yFor(points[i].average!)),
    ];
    if (pts.isEmpty) return;

    // Mood colors from bottom (awful) to top (great).
    final shader = LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: kMoodColors,
    ).createShader(Rect.fromLTWH(0, pad, size.width, size.height - 2 * pad));

    canvas.save();
    canvas.clipRect(
      Rect.fromLTWH(-4, -4, size.width * progress + 8, size.height + 8),
    );
    final path = _smooth(pts);
    if (pts.length > 1) {
      final area = Path.from(path)
        ..lineTo(pts.last.dx, size.height)
        ..lineTo(pts.first.dx, size.height)
        ..close();
      canvas.drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              kMoodColors.last.withValues(alpha: 0.22),
              kMoodColors.first.withValues(alpha: 0.02),
            ],
          ).createShader(Offset.zero & size),
      );
      canvas.drawPath(
        path,
        Paint()
          ..shader = shader
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
    // Dots only when they are few enough to read.
    if (pts.length <= 40) {
      for (final p in pts) {
        canvas.drawCircle(p, 4.5, Paint()..shader = shader);
        canvas.drawCircle(p, 2, Paint()..color = dot);
      }
    }
    canvas.restore();
  }

  /// Monotone cubic through the points (never overshoots 1–5).
  static Path _smooth(List<Offset> p) {
    final path = Path()..moveTo(p.first.dx, p.first.dy);
    if (p.length < 2) return path;
    final n = p.length;
    final slopes = List<double>.filled(n, 0);
    final d = [
      for (var i = 0; i < n - 1; i++)
        (p[i + 1].dy - p[i].dy) / math.max(p[i + 1].dx - p[i].dx, 1e-6),
    ];
    slopes[0] = d.first;
    slopes[n - 1] = d.last;
    for (var i = 1; i < n - 1; i++) {
      slopes[i] = d[i - 1] * d[i] <= 0 ? 0 : (d[i - 1] + d[i]) / 2;
    }
    for (var i = 0; i < n - 1; i++) {
      final dx = (p[i + 1].dx - p[i].dx) / 3;
      path.cubicTo(
        p[i].dx + dx,
        p[i].dy + slopes[i] * dx,
        p[i + 1].dx - dx,
        p[i + 1].dy - slopes[i + 1] * dx,
        p[i + 1].dx,
        p[i + 1].dy,
      );
    }
    return path;
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.progress != progress ||
      old.points != points ||
      old.grid != grid ||
      old.dot != dot;
}

/// Share of each mood as one rounded stacked bar plus a legend.
class MoodDistribution extends StatelessWidget {
  const MoodDistribution({super.key, required this.counts});

  /// Index 0 = awful … 4 = great.
  final List<int> counts;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final total = counts.fold<int>(0, (a, b) => a + b);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(Radii.pill),
          child: SizedBox(
            height: 18,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: Motion.slower,
              curve: Motion.emphasized,
              builder: (context, t, _) => Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 4; i >= 0; i--)
                    if (counts[i] > 0)
                      Expanded(
                        flex: math.max(1, (counts[i] * 1000 * t).round()),
                        child: ColoredBox(color: kMoodColors[i]),
                      ),
                  if (total == 0)
                    Expanded(
                      child: ColoredBox(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.06,
                        ),
                      ),
                    )
                  else if (t < 1)
                    Expanded(
                      flex: math.max(1, (total * 1000 * (1 - t)).round()),
                      child: const SizedBox.shrink(),
                    ),
                ],
              ),
            ),
          ),
        ),
        const Gap(Space.md),
        for (var i = 4; i >= 0; i--)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.xs),
            child: Row(
              children: [
                MoodFace(mood: i + 1.0, size: 24, shadow: false),
                const Gap(Space.sm),
                Expanded(
                  child: Text(
                    moodLabel(l10n, Mood.of(i + 1)),
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                Text(
                  '${counts[i]}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                SizedBox(
                  width: 56,
                  child: Text(
                    total == 0
                        ? '–'
                        : formatPercent(context, counts[i] / total),
                    textAlign: TextAlign.end,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// One activity in "what lifts your mood": averages with and without it
/// and the difference as a small bar.
class TagImpactRow extends StatelessWidget {
  const TagImpactRow({
    super.key,
    required this.emoji,
    required this.label,
    required this.impact,
  });

  final String emoji;
  final String label;
  final TagImpact impact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final positive = impact.delta >= 0;
    final color = positive ? kMoodColors.last : kMoodColors[1];
    final share = (impact.delta.abs() / 1.5).clamp(0.06, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.xs),
      child: Row(
        children: [
          IconBubble(emoji: emoji, color: color, size: 40),
          const Gap(Space.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
                Text(
                  l10n.withVsWithout(
                    formatAverage(context, impact.withAverage),
                    formatAverage(context, impact.withoutAverage),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
                const Gap(Space.xxs),
                LayoutBuilder(
                  builder: (context, c) => Align(
                    alignment: Alignment.centerLeft,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: share),
                      duration: Motion.slower,
                      curve: Motion.emphasized,
                      builder: (context, f, _) => Container(
                        height: 6,
                        width: c.maxWidth * f,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Gap(Space.sm),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.xs,
              vertical: Space.xxs,
            ),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(Radii.pill),
            ),
            child: Text(
              formatDelta(context, impact.delta),
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
