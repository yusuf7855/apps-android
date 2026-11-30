import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import 'format.dart';

/// One column of [SleepWindowChart]: the day and its main night (or none).
typedef SleepWindow = ({DateTime day, Night? night});

/// Bedtime → wake-up as a floating bar per day, evening at the top and
/// morning at the bottom, so consistent nights line up. Grows in from the
/// bedtime.
class SleepWindowChart extends StatelessWidget {
  const SleepWindowChart({
    super.key,
    required this.windows,
    this.targetBed,
    this.targetWake,
    this.height = 210,
  });

  final List<SleepWindow> windows;

  /// Target times (minutes after midnight), drawn as dashed lines.
  final int? targetBed;
  final int? targetWake;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = localeTag(context);
    final brand = BrandTheme.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final labelStyle = (theme.textTheme.labelSmall ?? const TextStyle())
        .copyWith(color: theme.colorScheme.onSurfaceVariant);
    final many = windows.length > 7;
    return SizedBox(
      height: height,
      child: TweenAnimationBuilder<double>(
        key: ValueKey(windows.length),
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 1000),
        curve: Curves.easeOutCubic,
        builder: (context, t, _) => CustomPaint(
          size: Size.infinite,
          painter: _WindowPainter(
            windows: windows,
            progress: t,
            targetBed: targetBed,
            targetWake: targetWake,
            colors: [brand.gradient.first, const Color(0xFFF2B65B)],
            grid: theme.colorScheme.onSurface.withValues(alpha: 0.07),
            target: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            labelStyle: labelStyle,
            scaler: scaler,
            clockLabel: (m) => formatClock(context, m),
            dayLabel: (d) => many
                ? '${d.day}'
                : DateFormat.E(locale).format(d).characters.take(3).string,
            direction: Directionality.of(context),
          ),
        ),
      ),
    );
  }
}

class _WindowPainter extends CustomPainter {
  _WindowPainter({
    required this.windows,
    required this.progress,
    required this.targetBed,
    required this.targetWake,
    required this.colors,
    required this.grid,
    required this.target,
    required this.labelStyle,
    required this.scaler,
    required this.clockLabel,
    required this.dayLabel,
    required this.direction,
  });

  final List<SleepWindow> windows;
  final double progress;
  final int? targetBed;
  final int? targetWake;
  final List<Color> colors;
  final Color grid;
  final Color target;
  final TextStyle labelStyle;
  final TextScaler scaler;
  final String Function(int minutes) clockLabel;
  final String Function(DateTime day) dayLabel;
  final TextDirection direction;

  /// Minutes after 18:00 (18:00 → 0, midnight → 360, 06:00 → 720).
  static int _fromEvening(int minutesOfDay) =>
      ((minutesOfDay - 18 * 60) % kMinutesPerDay + kMinutesPerDay) %
      kMinutesPerDay;

  TextPainter _text(String s) => TextPainter(
    text: TextSpan(text: s, style: labelStyle),
    textDirection: direction,
    textScaler: scaler,
    maxLines: 1,
  )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    final spans = <(int, int)?>[
      for (final w in windows)
        if (w.night case final n?)
          () {
            final bed = _fromEvening(minutesOfDay(n.bedtime));
            var wake = _fromEvening(minutesOfDay(n.wake!));
            if (wake <= bed) wake += kMinutesPerDay;
            return (bed, wake);
          }()
        else
          null,
    ];
    final known = spans.whereType<(int, int)>().toList();
    var lo = known.isEmpty ? 4 * 60 : known.map((s) => s.$1).reduce(math.min);
    var hi = known.isEmpty ? 14 * 60 : known.map((s) => s.$2).reduce(math.max);
    for (final t in [targetBed, targetWake]) {
      if (t == null) continue;
      var v = _fromEvening(t);
      if (t == targetWake && v < lo) v += kMinutesPerDay;
      lo = math.min(lo, v);
      hi = math.max(hi, v);
    }
    // Whole hours with a little air; at least eight hours tall.
    lo = (lo ~/ 60) * 60;
    hi = ((hi + 59) ~/ 60) * 60;
    if (hi - lo < 8 * 60) hi = lo + 8 * 60;

    // Hour labels every two hours (every hour when the span is short).
    final step = hi - lo > 10 * 60 ? 120 : 60;
    final first = ((lo + step - 1) ~/ step) * step;
    final labels = [
      for (var m = first; m <= hi; m += step)
        (m, _text(clockLabel((m + 18 * 60) % kMinutesPerDay))),
    ];
    final gutter =
        labels.fold<double>(0, (w, l) => math.max(w, l.$2.width)) + 8;
    final dayLabels = [for (final w in windows) _text(dayLabel(w.day))];
    final bottomSpace =
        dayLabels.fold<double>(0, (h, l) => math.max(h, l.height)) + 6;
    final top = labels.isEmpty ? 6.0 : labels.first.$2.height / 2;
    final chart = Rect.fromLTRB(
      gutter,
      top,
      size.width,
      size.height - bottomSpace,
    );
    double y(int m) => chart.top + chart.height * (m - lo) / (hi - lo);

    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final (m, painter) in labels) {
      canvas.drawLine(
        Offset(chart.left, y(m)),
        Offset(chart.right, y(m)),
        gridPaint,
      );
      painter.paint(canvas, Offset(0, y(m) - painter.height / 2));
    }
    // Target bedtime / wake-up.
    for (final t in [targetBed, targetWake]) {
      if (t == null) continue;
      var v = _fromEvening(t);
      if (v < lo) v += kMinutesPerDay;
      final dy = y(v);
      final paint = Paint()
        ..color = target
        ..strokeWidth = 1.2;
      for (var x = chart.left; x < chart.right; x += 9) {
        canvas.drawLine(
          Offset(x, dy),
          Offset(math.min(x + 5, chart.right), dy),
          paint,
        );
      }
    }

    final n = windows.length;
    if (n == 0) return;
    final col = chart.width / n;
    final barWidth = math.min(16.0, col * 0.55);
    for (var i = 0; i < n; i++) {
      final cx = chart.left + col * (i + 0.5);
      final label = dayLabels[i];
      if (n <= 14 || i % 3 == (n - 1) % 3) {
        label.paint(canvas, Offset(cx - label.width / 2, chart.bottom + 6));
      }
      final span = spans[i];
      if (span == null) continue;
      final top = y(span.$1);
      final full = y(span.$2) - top;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          cx - barWidth / 2,
          top,
          barWidth,
          math.max(barWidth, full * progress),
        ),
        Radius.circular(barWidth / 2),
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors,
          ).createShader(Rect.fromLTWH(cx, top, 1, math.max(1, full))),
      );
    }
  }

  @override
  bool shouldRepaint(_WindowPainter old) =>
      old.progress != progress ||
      old.windows != windows ||
      old.targetBed != targetBed ||
      old.targetWake != targetWake ||
      old.colors != colors ||
      old.labelStyle != labelStyle ||
      old.scaler != scaler;
}

/// One tag in "what affects your sleep": average quality and duration with
/// and without it, and the differences as pills.
class ImpactRow extends StatelessWidget {
  const ImpactRow({super.key, required this.impact});

  final TagImpact impact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    final q = impact.qualityDelta;
    final d = impact.durationDelta;
    final better = (q ?? 0) + d.inMinutes / 120 >= 0;
    final color = better ? brand.success : brand.warning;
    // One comparison line (quality when rated, else duration); the pills
    // carry both differences.
    final line = impact.qualityWith != null
        ? l10n.qualityWithWithout(
            formatAverage(context, impact.qualityWith!),
            formatAverage(context, impact.qualityWithout!),
          )
        : l10n.durationWithWithout(
            formatDuration(l10n, impact.durationWith),
            formatDuration(l10n, impact.durationWithout),
          );
    Widget pill(String text, Color c) => Container(
      padding: const EdgeInsets.symmetric(horizontal: Space.xs, vertical: 2),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: Text(
        text,
        maxLines: 1,
        style: theme.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w800,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
    Color tone(num delta, num neutral) => delta.abs() < neutral
        ? theme.colorScheme.onSurfaceVariant
        : delta > 0
        ? brand.success
        : brand.warning;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.xs),
      child: Row(
        children: [
          IconBubble(emoji: tagEmoji(impact.tagId), color: color, size: 40),
          const Gap(Space.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tagLabel(l10n, impact.tagId),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
                Text(
                  line,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const Gap(Space.xs),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (q != null) ...[
                pill('🌙 ${formatDelta(context, q)}', tone(q, 0.05)),
                const Gap(Space.xxs),
              ],
              FittedBox(
                fit: BoxFit.scaleDown,
                child: pill(formatDurationDelta(l10n, d), tone(d.inMinutes, 3)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
