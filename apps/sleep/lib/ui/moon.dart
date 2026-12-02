import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import 'format.dart';

/// Moon color per quality: a dim slate moon for a terrible night, through
/// cool blue and silver, warming up to a golden full moon for a great one
/// (neighbours blend cleanly for averages).
const kQualityColors = <Color>[
  Color(0xFF7A84AD), // terrible
  Color(0xFF7FA6E6), // poor
  Color(0xFFAFC0EE), // okay
  Color(0xFFF4D27A), // good
  Color(0xFFFFC93C), // great
];

Color qualityColor(SleepQuality q) => kQualityColors[q.value - 1];

/// Smooth color for a fractional quality (averages, animations).
Color qualityColorAt(double value) {
  final v = value.clamp(1.0, 5.0) - 1;
  final i = v.floor().clamp(0, 3);
  return Color.lerp(kQualityColors[i], kQualityColors[i + 1], v - i)!;
}

/// Night quality as a moon phase: a thin crescent for a terrible night, a
/// glowing full moon for a great one. Accepts fractional values (averages)
/// and animates between them.
class QualityMoon extends StatelessWidget {
  const QualityMoon({
    super.key,
    required this.quality,
    this.size = 40,
    this.muted = 0,
    this.glow = true,
  });

  /// 1 … 5 (fractions allowed).
  final double quality;
  final double size;

  /// 0 = full color, 1 = grey (unselected choices).
  final double muted;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: quality.clamp(1.0, 5.0)),
      duration: Motion.slow,
      curve: Motion.standard,
      builder: (context, q, _) => CustomPaint(
        size: Size.square(size),
        painter: _MoonPainter(
          quality: q,
          muted: muted,
          glow: glow,
          shadow: dark ? const Color(0xFF2A3150) : const Color(0xFFD9DDEC),
        ),
      ),
    );
  }
}

class _MoonPainter extends CustomPainter {
  _MoonPainter({
    required this.quality,
    required this.muted,
    required this.glow,
    required this.shadow,
  });

  final double quality;
  final double muted;
  final bool glow;
  final Color shadow;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2 * 0.86;
    final c = size.center(Offset.zero);
    var lit = qualityColorAt(quality);
    if (muted > 0) {
      final grey = Color.lerp(lit, const Color(0xFFB4B8C5), 0.8)!;
      lit = Color.lerp(lit, grey, muted)!;
    }
    // Lit share of the disk: 0.2 (terrible) … 1.0 (great).
    final fraction = (quality.clamp(1.0, 5.0) / 5).clamp(0.0, 1.0);
    final disk = Rect.fromCircle(center: c, radius: r);

    if (glow && quality > 3.5 && muted < 0.5) {
      final strength = ((quality - 3.5) / 1.5).clamp(0.0, 1.0);
      canvas.drawCircle(
        c,
        r * 1.05,
        Paint()
          ..color = lit.withValues(alpha: 0.45 * strength)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.35),
      );
    }
    // The unlit part of the moon.
    canvas.drawCircle(c, r, Paint()..color = shadow);

    // Lit part: the right half-disk plus/minus the terminator ellipse.
    final rx = r * (1 - 2 * fraction).abs();
    final terminator = Rect.fromCenter(center: c, width: 2 * rx, height: 2 * r);
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..arcTo(disk, -math.pi / 2, math.pi, false)
      ..arcTo(
        terminator,
        math.pi / 2,
        fraction < 0.5 ? -math.pi : math.pi,
        false,
      )
      ..close();
    canvas.save();
    // Tilted a little, like a moon low in the sky.
    canvas.translate(c.dx, c.dy);
    canvas.rotate(-0.35);
    canvas.translate(-c.dx, -c.dy);
    canvas.drawPath(
      path,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.3, -0.3),
          colors: [Color.lerp(lit, Colors.white, 0.35)!, lit],
        ).createShader(disk),
    );
    // Two soft craters on the lit side.
    canvas.clipPath(path);
    final crater = Paint()..color = Colors.black.withValues(alpha: 0.07);
    canvas.drawCircle(c + Offset(r * 0.45, -r * 0.2), r * 0.16, crater);
    canvas.drawCircle(c + Offset(r * 0.25, r * 0.42), r * 0.1, crater);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MoonPainter old) =>
      old.quality != quality ||
      old.muted != muted ||
      old.glow != glow ||
      old.shadow != shadow;
}

/// Five tappable moons, terrible → great. The chosen one springs up and
/// sends out a ring; the others fade to grey.
class QualityPicker extends StatelessWidget {
  const QualityPicker({
    super.key,
    required this.selected,
    required this.onSelected,
    this.moonSize = 42,
    this.pulseKey,
  });

  /// 1–5, or null before a choice.
  final int? selected;
  final ValueChanged<SleepQuality> onSelected;
  final double moonSize;

  /// Changes on every tap to replay the ring.
  final Object? pulseKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Row(
      children: [
        for (final q in SleepQuality.values)
          Expanded(
            child: Semantics(
              selected: selected == q.value,
              child: Pressable(
                onTap: () => onSelected(q),
                semanticLabel: qualityLabel(l10n, q),
                scale: 0.9,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: Space.xxs),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox.square(
                        dimension: moonSize * 1.25,
                        child: Stack(
                          alignment: Alignment.center,
                          clipBehavior: Clip.none,
                          children: [
                            if (selected == q.value)
                              Container(
                                    width: moonSize,
                                    height: moonSize,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: qualityColor(q),
                                        width: 3,
                                      ),
                                    ),
                                  )
                                  .animate(key: ValueKey(pulseKey))
                                  .scaleXY(
                                    begin: 0.9,
                                    end: 1.7,
                                    duration: 650.ms,
                                    curve: Curves.easeOutCubic,
                                  )
                                  .fadeOut(duration: 650.ms),
                            AnimatedScale(
                              scale: selected == null
                                  ? 1
                                  : selected == q.value
                                  ? 1.2
                                  : 0.88,
                              duration: Motion.slow,
                              curve: Motion.spring,
                              child: TweenAnimationBuilder<double>(
                                tween: Tween(
                                  end: selected == null || selected == q.value
                                      ? 0
                                      : 0.75,
                                ),
                                duration: Motion.normal,
                                builder: (context, muted, _) => QualityMoon(
                                  quality: q.value.toDouble(),
                                  size: moonSize,
                                  muted: muted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Gap(Space.xxs),
                      AnimatedDefaultTextStyle(
                        duration: Motion.normal,
                        style:
                            (theme.textTheme.labelMedium ?? const TextStyle())
                                .copyWith(
                                  fontWeight: selected == q.value
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                  color: selected == q.value
                                      ? theme.colorScheme.onSurface
                                      : theme.colorScheme.onSurfaceVariant,
                                ),
                        // Long words shrink a little instead of being cut.
                        // A little air on both sides: shrunk to the full
                        // width, neighbours ran together ("FurchtbarSchlecht").
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(qualityLabel(l10n, q), maxLines: 1),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Colors of the night sky behind the hero (dark in both themes).
const kSkyColors = [Color(0xFF1B1F4B), Color(0xFF2E2A78), Color(0xFF4338CA)];

/// A small night sky: deep gradient, twinkling stars and a glowing
/// crescent, with [child] laid over it.
class NightSky extends StatefulWidget {
  const NightSky({super.key, required this.child, this.moonSize = 84});

  final Widget child;
  final double moonSize;

  @override
  State<NightSky> createState() => _NightSkyState();
}

class _NightSkyState extends State<NightSky>
    with SingleTickerProviderStateMixin {
  late final AnimationController _twinkle = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );

  static final _stars = () {
    final random = math.Random(7);
    return [
      for (var i = 0; i < 26; i++)
        (
          Offset(random.nextDouble(), random.nextDouble()),
          0.6 + random.nextDouble() * 1.4,
          random.nextDouble(),
        ),
    ];
  }();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _twinkle.stop();
    } else if (!_twinkle.isAnimating) {
      _twinkle.repeat();
    }
  }

  @override
  void dispose() {
    _twinkle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: Radii.lgAll,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: kSkyColors,
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(painter: _StarsPainter(_stars, _twinkle)),
              ),
            ),
            Positioned(
              right: Space.lg,
              top: Space.lg,
              child: ExcludeSemantics(
                child: _Crescent(size: widget.moonSize)
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .moveY(
                      begin: -3,
                      end: 3,
                      duration: 3200.ms,
                      curve: Curves.easeInOut,
                    ),
              ),
            ),
            widget.child,
          ],
        ),
      ),
    );
  }
}

class _StarsPainter extends CustomPainter {
  _StarsPainter(this.stars, this.t) : super(repaint: t);

  final List<(Offset, double, double)> stars;
  final Animation<double> t;

  @override
  void paint(Canvas canvas, Size size) {
    for (final (pos, radius, phase) in stars) {
      final twinkle = 0.5 + 0.5 * math.sin(2 * math.pi * (t.value + phase));
      canvas.drawCircle(
        Offset(pos.dx * size.width, pos.dy * size.height),
        radius,
        Paint()..color = Colors.white.withValues(alpha: 0.25 + 0.6 * twinkle),
      );
    }
  }

  @override
  bool shouldRepaint(_StarsPainter old) => old.stars != stars;
}

/// The app's crescent with a warm glow.
class _Crescent extends StatelessWidget {
  const _Crescent({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _CrescentPainter());
}

class _CrescentPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide * 0.42;
    final c = size.center(Offset.zero);
    const warm = Color(0xFFFFE08A);
    canvas.drawCircle(
      c,
      r * 1.1,
      Paint()
        ..color = warm.withValues(alpha: 0.35)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.5),
    );
    final moon = Path()..addOval(Rect.fromCircle(center: c, radius: r));
    final bite = Path()
      ..addOval(
        Rect.fromCircle(
          center: c + Offset(r * 0.48, -r * 0.36),
          radius: r * 0.84,
        ),
      );
    canvas.drawPath(
      Path.combine(PathOperation.difference, moon, bite),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [Color(0xFFFFF3C4), warm],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
  }

  @override
  bool shouldRepaint(_CrescentPainter old) => false;
}
