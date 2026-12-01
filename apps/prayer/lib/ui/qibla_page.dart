import 'dart:async';
import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../data/compass.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/compass.dart';
import '../state/providers.dart';
import 'format.dart';
import 'widgets.dart';

/// The Qibla: a live compass where the phone has one (magnetometer and
/// accelerometer, tilt-compensated, to true north), else the bearing on a
/// still dial; and the distance to the Kaaba.
class QiblaPage extends ConsumerStatefulWidget {
  const QiblaPage({super.key});

  /// Within this many degrees the phone faces the Qibla.
  static const alignedWithin = 3.0;

  @override
  ConsumerState<QiblaPage> createState() => _QiblaPageState();
}

class _QiblaPageState extends ConsumerState<QiblaPage> {
  bool _aligned = false;

  /// The dial's angle without jumps at north (359° → 1° turns 2°).
  double _unwrapped = 0;
  double? _lastHeading;

  @override
  void initState() {
    super.initState();
    unawaited(ref.read(analyticsProvider).log('qibla_open', const {}));
  }

  double _dialAngle(double heading) {
    final last = _lastHeading;
    _unwrapped = last == null ? heading : _unwrapped + turnTo(last, heading);
    _lastHeading = heading;
    return _unwrapped;
  }

  void _checkAligned(double delta) {
    if (!_aligned && delta.abs() <= QiblaPage.alignedWithin) {
      _aligned = true;
      Haptics.success();
      ref.track('qibla_aligned');
    } else if (_aligned && delta.abs() > QiblaPage.alignedWithin * 2.5) {
      _aligned = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    final calc = ref.watch(calculatorProvider);
    final place = ref.watch(placeNameProvider) ?? '';
    if (calc == null) {
      return SecondaryPage(title: l10n.qiblaTitle, slivers: const []);
    }
    final bearing = calc.qibla;
    // A gentle tap when the phone comes to face the Qibla.
    ref.listen(compassProvider, (_, next) {
      if (next.live) _checkAligned(turnTo(next.heading!, bearing));
    });
    final compass = ref.watch(compassProvider);
    final tag = localeTag(context);
    final km = NumberFormat.decimalPattern(tag).format(calc.kaabaKm.round());
    final live = compass.live;
    final heading = live ? compass.heading! : 0.0;
    final delta = turnTo(heading, bearing);
    final aligned = live && _aligned;
    final angle = live ? _dialAngle(heading) : 0.0;

    final String headline;
    if (live) {
      final d = delta.abs().round();
      headline = aligned
          ? l10n.qiblaAligned
          : delta > 0
          ? l10n.qiblaTurnRight(d)
          : l10n.qiblaTurnLeft(d);
    } else if (compass.status == CompassStatus.waiting) {
      headline = l10n.qiblaWaiting;
    } else {
      headline = '${bearing.round()}° ${compassPoint(l10n, bearing)}';
    }
    final hints = [
      if (live && compass.calibrate)
        (Icons.screen_rotation_alt_rounded, l10n.qiblaCalibrate),
      if (live && compass.disturbed)
        (Icons.warning_amber_rounded, l10n.qiblaDisturbed),
      if (live && compass.tilted)
        (Icons.stay_current_portrait_rounded, l10n.qiblaHoldFlat),
    ];
    final declination = compass.declination;
    final declinationText =
        '${declination >= 0 ? '+' : '−'}'
        '${NumberFormat('0.0', tag).format(declination.abs())}';

    return SecondaryPage(
      title: l10n.qiblaTitle,
      overline: place,
      placement: 'qibla',
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          sliver: SliverList.list(
            children: [
              const Gap(Space.md),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 300),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: TweenAnimationBuilder<double>(
                      key: const ValueKey('qibla-dial'),
                      tween: Tween(end: angle),
                      duration: live
                          ? const Duration(milliseconds: 140)
                          : Motion.slower,
                      curve: live ? Curves.linear : Motion.emphasized,
                      builder: (context, a, _) => CustomPaint(
                        painter: _CompassPainter(
                          heading: a,
                          bearing: bearing,
                          live: live,
                          aligned: aligned,
                          ring: theme.colorScheme.outlineVariant,
                          text: theme.colorScheme.onSurfaceVariant,
                          north: theme.colorScheme.error,
                          pointer: aligned
                              ? brand.success
                              : theme.colorScheme.onSurface,
                          glow: brand.success,
                          labels: l10n.compassPoints.split('|'),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const Gap(Space.lg),
              AnimatedSwitcher(
                duration: Motion.fast,
                child: Text(
                  headline,
                  key: ValueKey(headline),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: aligned ? brand.success : null,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const Gap(Space.xxs),
              Text(
                live
                    ? '${l10n.qiblaAngle(bearing.round(), compassPoint(l10n, bearing))} · ${l10n.qiblaDistance(km)}'
                    : l10n.qiblaDistance(km),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              for (final (icon, text) in hints) ...[
                const Gap(Space.sm),
                AppCard(
                  color: brand.warning.withValues(alpha: 0.1),
                  child: Row(
                    children: [
                      Icon(icon, color: brand.warning),
                      const Gap(Space.sm),
                      Expanded(
                        child: Text(text, style: theme.textTheme.bodyMedium),
                      ),
                    ],
                  ),
                ),
              ],
              const Gap(Space.lg),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      compass.status == CompassStatus.unavailable
                          ? l10n.qiblaHowTo
                          : l10n.qiblaLiveHowTo,
                      style: theme.textTheme.bodyMedium,
                    ),
                    if (compass.status != CompassStatus.unavailable) ...[
                      const Gap(Space.xs),
                      Text(
                        l10n.qiblaDeclination(declinationText),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The dial turns with the phone (north stays north); the Kaaba sits on
/// the ring at its bearing; a fixed marker at the top is where the phone
/// points. Without a compass the dial stands still, north up.
class _CompassPainter extends CustomPainter {
  _CompassPainter({
    required this.heading,
    required this.bearing,
    required this.live,
    required this.aligned,
    required this.ring,
    required this.text,
    required this.north,
    required this.pointer,
    required this.glow,
    required this.labels,
  });

  final double heading;
  final double bearing;
  final bool live;
  final bool aligned;
  final Color ring;
  final Color text;
  final Color north;
  final Color pointer;
  final Color glow;
  final List<String> labels;

  Offset _at(Offset c, double degrees, double radius) {
    final a = (degrees - 90) * math.pi / 180;
    return c + Offset(math.cos(a), math.sin(a)) * radius;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 14;
    if (aligned) {
      canvas.drawCircle(
        c,
        r + 6,
        Paint()
          ..color = glow.withValues(alpha: 0.18)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
      );
    }
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = aligned ? glow : ring,
    );
    // The dial: rotated so that north points to magnetic-corrected north.
    final dial = -heading;
    for (var deg = 0; deg < 360; deg += 10) {
      final long = deg % 30 == 0;
      canvas.drawLine(
        _at(c, deg + dial, r - (long ? 14 : 7)),
        _at(c, deg + dial, r),
        Paint()
          ..strokeWidth = long ? 2 : 1
          ..color = ring,
      );
    }
    for (var i = 0; i < 8; i += 2) {
      final tp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: TextStyle(
            color: i == 0 ? north : text,
            fontWeight: FontWeight.w800,
            fontSize: 16,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        _at(c, i * 45 + dial, r - 30) - Offset(tp.width / 2, tp.height / 2),
      );
    }
    // The Qibla needle with the Kaaba at its tip, on the dial.
    final qibla = bearing + dial;
    final tip = _at(c, qibla, r - 44);
    final back = _at(c, qibla + 180, 24);
    canvas.drawLine(
      back,
      tip,
      Paint()
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..color = aligned ? glow : kGoldDeep,
    );
    canvas.drawCircle(c, 7, Paint()..color = aligned ? glow : kGoldDeep);
    final cubeCentre = _at(c, qibla, r - 26);
    canvas.save();
    canvas.translate(cubeCentre.dx, cubeCentre.dy);
    canvas.rotate(qibla * math.pi / 180);
    final cube = Rect.fromCenter(center: Offset.zero, width: 22, height: 22);
    final rr = RRect.fromRectAndRadius(cube, const Radius.circular(3));
    canvas.drawRRect(rr, Paint()..color = const Color(0xFF1F2937));
    canvas.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = kGold,
    );
    canvas.drawRect(
      Rect.fromLTWH(cube.left, cube.top + 6, cube.width, 3),
      Paint()..color = kGold,
    );
    canvas.restore();
    // Where the phone points (live only): a fixed marker at the top.
    if (live) {
      final top = Offset(c.dx, c.dy - r - 2);
      final path = Path()
        ..moveTo(top.dx, top.dy + 14)
        ..lineTo(top.dx - 10, top.dy - 6)
        ..lineTo(top.dx + 10, top.dy - 6)
        ..close();
      canvas.drawPath(path, Paint()..color = pointer);
    }
  }

  @override
  bool shouldRepaint(_CompassPainter old) =>
      old.heading != heading ||
      old.bearing != bearing ||
      old.live != live ||
      old.aligned != aligned ||
      old.ring != ring ||
      old.text != text;
}
