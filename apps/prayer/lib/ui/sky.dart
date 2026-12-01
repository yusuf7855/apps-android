import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/calc/prayer_times.dart';

/// Colours of the sky through the day, as keyframes on a 0–1 "solar clock"
/// (see [skyPhase]): deep night, dawn, the bright day, a golden afternoon,
/// dusk, night again. White text stays readable on every one of them.
const _keys = <(double, List<Color>)>[
  (0.00, [Color(0xFF0B1230), Color(0xFF1B2556), Color(0xFF2A2F6E)]),
  (0.16, [Color(0xFF1E2A68), Color(0xFF6B4C8C), Color(0xFFD9867A)]),
  (0.22, [Color(0xFF2B5B9C), Color(0xFFDB8E73), Color(0xFFF3BD7E)]),
  (0.32, [Color(0xFF13568F), Color(0xFF2287B6), Color(0xFF4FB3CF)]),
  (0.55, [Color(0xFF0E5E86), Color(0xFF1C84A8), Color(0xFF3FA5B8)]),
  (0.70, [Color(0xFF1D4E7E), Color(0xFFB07A49), Color(0xFFE3A452)]),
  (0.78, [Color(0xFF2C2A66), Color(0xFFA2506E), Color(0xFFE5824E)]),
  (0.86, [Color(0xFF181D4E), Color(0xFF3B2C6A), Color(0xFF6B3E78)]),
  (1.00, [Color(0xFF0B1230), Color(0xFF1B2556), Color(0xFF2A2F6E)]),
];

/// Where [now] is in the day's light, 0–1: night until Fajr (0–0.16),
/// dawn to sunrise (0.16–0.22), the day to Asr (0.32–0.55), the
/// afternoon to Maghrib (0.70–0.78), dusk to Isha (0.86) and night.
double skyPhase(PrayerDay day, DateTime now) {
  double lerpBetween(DateTime a, DateTime b, double from, double to) {
    final total = b.difference(a).inSeconds;
    if (total <= 0) return to;
    final t = now.difference(a).inSeconds / total;
    return from + (to - from) * t.clamp(0.0, 1.0);
  }

  final fajr = day[Prayer.fajr];
  final sunrise = day[Prayer.sunrise];
  final dhuhr = day[Prayer.dhuhr];
  final asr = day[Prayer.asr];
  final maghrib = day[Prayer.maghrib];
  final isha = day[Prayer.isha];
  if (now.isBefore(fajr)) {
    final midnight = fajr.subtract(const Duration(hours: 5));
    return lerpBetween(midnight, fajr, 0, 0.16);
  }
  if (now.isBefore(sunrise)) return lerpBetween(fajr, sunrise, 0.16, 0.22);
  if (now.isBefore(dhuhr)) return lerpBetween(sunrise, dhuhr, 0.22, 0.40);
  if (now.isBefore(asr)) return lerpBetween(dhuhr, asr, 0.40, 0.58);
  if (now.isBefore(maghrib)) return lerpBetween(asr, maghrib, 0.58, 0.78);
  if (now.isBefore(isha)) return lerpBetween(maghrib, isha, 0.78, 0.86);
  return lerpBetween(isha, isha.add(const Duration(hours: 4)), 0.86, 1);
}

List<Color> skyColors(double phase) {
  for (var i = 1; i < _keys.length; i++) {
    final (b, cb) = _keys[i];
    final (a, ca) = _keys[i - 1];
    if (phase <= b) {
      final t = b == a ? 1.0 : (phase - a) / (b - a);
      return [for (var j = 0; j < 3; j++) Color.lerp(ca[j], cb[j], t)!];
    }
  }
  return _keys.last.$2;
}

/// The sky behind the countdown: gradient, the sun (or moon) on its arc,
/// a few stars at night.
class SkyBackground extends StatelessWidget {
  const SkyBackground({
    super.key,
    required this.phase,
    required this.child,
    this.showSunAndMoon = true,
  });

  final double phase;
  final Widget child;

  /// The sun/moon arc is laid out beside the home countdown; headers with
  /// a full-width paragraph (the setup screen) turn it off so it never sits
  /// on the text.
  final bool showSunAndMoon;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: phase),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, p, child) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              for (final c in skyColors(p))
                dark ? Color.lerp(c, Colors.black, 0.18)! : c,
            ],
          ),
        ),
        child: CustomPaint(
          painter: _SkyPainter(p, showSunAndMoon: showSunAndMoon),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

class _SkyPainter extends CustomPainter {
  _SkyPainter(this.phase, {this.showSunAndMoon = true});

  final double phase;
  final bool showSunAndMoon;

  static final _stars = [
    for (var i = 0; i < 26; i++)
      Offset(
        (math.sin(i * 12.9898) * 43758.5453).abs() % 1,
        ((math.sin(i * 78.233) * 12345.678).abs() % 1) * 0.7,
      ),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    // Night strength: 1 at midnight, 0 in the day.
    final night = phase < 0.22
        ? (1 - (phase / 0.22)).clamp(0.0, 1.0)
        : phase > 0.8
        ? ((phase - 0.8) / 0.2).clamp(0.0, 1.0)
        : 0.0;
    if (night > 0) {
      final star = Paint()
        ..color = Colors.white.withValues(alpha: 0.55 * night);
      for (final (i, s) in _stars.indexed) {
        canvas.drawCircle(
          Offset(s.dx * size.width, s.dy * size.height),
          i % 5 == 0 ? 1.4 : 0.9,
          star,
        );
      }
    }
    if (!showSunAndMoon) return;
    // The sun rises at 0.2 and sets at 0.8 along an arc; the moon is up
    // the other way round.
    final isDay = phase >= 0.2 && phase <= 0.8;
    final t = isDay
        ? (phase - 0.2) / 0.6
        : ((phase > 0.8 ? phase - 0.8 : phase + 0.2) / 0.4).clamp(0.0, 1.0);
    // Along a small arc on the right, beside the countdown and below the
    // date, clear of the text.
    final x = size.width * (0.72 + 0.17 * t);
    final y = size.height * (0.74 - 0.3 * math.sin(math.pi * t));
    final center = Offset(x, y);
    if (isDay) {
      canvas.drawCircle(
        center,
        48,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white.withValues(alpha: 0.38),
              Colors.white.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: 48)),
      );
      canvas.drawCircle(
        center,
        13,
        Paint()..color = const Color(0xFFFFF4D6).withValues(alpha: 0.9),
      );
    } else {
      final moon = Paint()
        ..color = const Color(0xFFF7EBC6).withValues(alpha: 0.9);
      final path = Path.combine(
        PathOperation.difference,
        Path()..addOval(Rect.fromCircle(center: center, radius: 12)),
        Path()..addOval(
          Rect.fromCircle(center: center + const Offset(5, -4), radius: 10.5),
        ),
      );
      canvas.drawPath(path, moon);
    }
  }

  @override
  bool shouldRepaint(_SkyPainter old) =>
      old.phase != phase || old.showSunAndMoon != showSunAndMoon;
}
