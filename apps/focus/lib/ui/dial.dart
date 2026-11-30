import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../data/timer.dart';
import '../l10n/gen/app_localizations.dart';
import 'format.dart';
import 'widgets.dart';

/// Ring colors per phase: lime for focus, calm blues for breaks.
List<Color> phaseColors(Phase phase) => switch (phase) {
  Phase.focus => const [Color(0xFF65A30D), Color(0xFFA3E635)],
  Phase.shortBreak => const [Color(0xFF0284C7), Color(0xFF38BDF8)],
  Phase.longBreak => const [Color(0xFF6366F1), Color(0xFFA78BFA)],
};

/// The big dial: a ring that empties as the phase runs, minute ticks, a
/// spark at the ring's head and the time left in the middle.
class TimerDial extends StatelessWidget {
  const TimerDial({
    super.key,
    required this.state,
    required this.now,
    required this.settings,
  });

  final TimerState state;
  final DateTime now;
  final TimerSettings settings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final phase = state.phase;
    final colors = phaseColors(phase);
    final idle = state.isIdle;
    final remaining = idle ? settings.lengthOf(phase) : state.remaining(now);
    final fraction = idle ? 1.0 : state.remainingFraction(now);
    final cycle = state.cycleOn(state.startedAt ?? now);
    final every = settings.longBreakEvery;

    final String status;
    if (state.isPaused) {
      status = l10n.pausedLabel;
    } else if (state.isRunning) {
      status = l10n.endsAt(formatTime(context, state.endsAt!));
    } else {
      status = formatDuration(l10n, settings.lengthOf(phase));
    }
    final String set = switch (phase) {
      Phase.focus => l10n.sessionOfSet(math.min(cycle + 1, every), every),
      Phase.shortBreak => l10n.setProgress(math.min(cycle, every), every),
      Phase.longBreak => l10n.setDone,
    };

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = math.min(constraints.maxWidth * 0.84, 300.0);
        const stroke = 14.0;
        Widget glow = Container(
          width: size * 0.9,
          height: size * 0.9,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                colors.last.withValues(alpha: 0.22),
                colors.first.withValues(alpha: 0.07),
                colors.first.withValues(alpha: 0),
              ],
            ),
          ),
        );
        if (state.isRunning) {
          glow = glow
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scaleXY(
                begin: 0.94,
                end: 1.05,
                duration: 2400.ms,
                curve: Curves.easeInOut,
              );
        }
        Widget statusText = Text(
          status,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        );
        if (state.isPaused) {
          statusText = statusText
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .fade(begin: 1, end: 0.35, duration: 900.ms);
        }
        return Semantics(
          label: '${phaseName(l10n, phase)}, ${formatCountdown(remaining)}',
          child: Center(
            child: SizedBox.square(
              dimension: size,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  glow,
                  CustomPaint(
                    size: Size.square(size),
                    painter: _TicksPainter(
                      color: theme.colorScheme.onSurfaceVariant,
                      inset: stroke + 10,
                    ),
                  ),
                  AnimatedOpacity(
                    duration: Motion.normal,
                    opacity: state.isPaused ? 0.55 : 1,
                    child: ProgressRing(
                      progress: fraction,
                      size: size,
                      stroke: stroke,
                      colors: colors,
                    ),
                  ),
                  if (!idle)
                    _Spark(
                      fraction: fraction,
                      size: size,
                      stroke: stroke,
                      color: colors.last,
                    ),
                  Padding(
                    padding: const EdgeInsets.all(stroke + 26),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${phaseEmoji(phase)} ${phaseName(l10n, phase)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        ClockText(formatCountdown(remaining)),
                        statusText,
                        const Gap(Space.xxs),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: Space.sm,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: colors.first.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(Radii.pill),
                          ),
                          child: Text(
                            set,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Sixty minute ticks inside the ring, every fifth one longer.
class _TicksPainter extends CustomPainter {
  _TicksPainter({required this.color, required this.inset});

  final Color color;
  final double inset;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - inset;
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: 0.22);
    for (var i = 0; i < 60; i++) {
      final major = i % 5 == 0;
      final a = -math.pi / 2 + 2 * math.pi * i / 60;
      final dir = Offset(math.cos(a), math.sin(a));
      paint.strokeWidth = major ? 2.2 : 1.2;
      canvas.drawLine(c + dir * r, c + dir * (r - (major ? 8 : 4)), paint);
    }
  }

  @override
  bool shouldRepaint(_TicksPainter old) =>
      old.color != color || old.inset != inset;
}

/// A glowing spark at the head of the ring (follows the ring's animation).
class _Spark extends StatelessWidget {
  const _Spark({
    required this.fraction,
    required this.size,
    required this.stroke,
    required this.color,
  });

  final double fraction;
  final double size;
  final double stroke;
  final Color color;

  @override
  Widget build(BuildContext context) {
    // Same tween as ProgressRing, so the spark rides on the ring's head.
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: fraction.clamp(0.0, 1.0)),
        duration: Motion.slower,
        curve: Motion.emphasized,
        builder: (context, value, _) => CustomPaint(
          size: Size.square(size),
          painter: _SparkPainter(
            value: value,
            stroke: stroke,
            color: color,
          ),
        ),
      ),
    );
  }
}

class _SparkPainter extends CustomPainter {
  _SparkPainter({
    required this.value,
    required this.stroke,
    required this.color,
  });

  final double value;
  final double stroke;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (value <= 0.002) return;
    final r = size.width / 2 - stroke / 2 - 2;
    final a = -math.pi / 2 + 2 * math.pi * value;
    final p = size.center(Offset.zero) + Offset(math.cos(a), math.sin(a)) * r;
    canvas.drawCircle(
      p,
      stroke * 0.9,
      Paint()
        ..color = color.withValues(alpha: 0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawCircle(p, stroke * 0.34, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_SparkPainter old) =>
      old.value != value || old.color != color || old.stroke != stroke;
}
