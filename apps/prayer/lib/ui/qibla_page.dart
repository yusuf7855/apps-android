import 'dart:async';
import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'format.dart';
import 'widgets.dart';

/// The Qibla bearing from the chosen place and the distance to the Kaaba.
/// (A live compass needs the magnetometer: a later version.)
class QiblaPage extends ConsumerStatefulWidget {
  const QiblaPage({super.key});

  @override
  ConsumerState<QiblaPage> createState() => _QiblaPageState();
}

class _QiblaPageState extends ConsumerState<QiblaPage> {
  @override
  void initState() {
    super.initState();
    unawaited(ref.read(analyticsProvider).log('qibla_open', const {}));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final calc = ref.watch(calculatorProvider);
    final place = ref.watch(placeNameProvider) ?? '';
    if (calc == null) {
      return SecondaryPage(title: l10n.qiblaTitle, slivers: const []);
    }
    final bearing = calc.qibla;
    final km = NumberFormat.decimalPattern(localeTag(context))
        .format(calc.kaabaKm.round());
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
                child: SizedBox.square(
                  dimension: 280,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: bearing),
                    duration: Motion.slower,
                    curve: Motion.emphasized,
                    builder: (context, b, _) => CustomPaint(
                      painter: _CompassPainter(
                        bearing: b,
                        ring: theme.colorScheme.outlineVariant,
                        text: theme.colorScheme.onSurfaceVariant,
                        north: theme.colorScheme.error,
                        labels: l10n.compassPoints.split('|'),
                      ),
                    ),
                  ),
                ),
              ),
              const Gap(Space.lg),
              Text(
                '${bearing.toStringAsFixed(0)}° ${compassPoint(l10n, bearing)}',
                textAlign: TextAlign.center,
                style: theme.textTheme.displaySmall,
              ),
              Text(
                l10n.qiblaDistance(km),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const Gap(Space.lg),
              AppCard(
                child: Text(l10n.qiblaHowTo, style: theme.textTheme.bodyMedium),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CompassPainter extends CustomPainter {
  _CompassPainter({
    required this.bearing,
    required this.ring,
    required this.text,
    required this.north,
    required this.labels,
  });

  final double bearing;
  final Color ring;
  final Color text;
  final Color north;
  final List<String> labels;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 8;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = ring,
    );
    for (var deg = 0; deg < 360; deg += 15) {
      final a = (deg - 90) * math.pi / 180;
      final long = deg % 45 == 0;
      final p1 = c + Offset(math.cos(a), math.sin(a)) * (r - (long ? 14 : 7));
      final p2 = c + Offset(math.cos(a), math.sin(a)) * r;
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..strokeWidth = long ? 2 : 1
          ..color = ring,
      );
    }
    for (var i = 0; i < 8; i += 2) {
      final a = (i * 45 - 90) * math.pi / 180;
      final pos = c + Offset(math.cos(a), math.sin(a)) * (r - 30);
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
      tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
    }
    // The Qibla needle with the Kaaba at its tip.
    final a = (bearing - 90) * math.pi / 180;
    final dir = Offset(math.cos(a), math.sin(a));
    final tip = c + dir * (r - 44);
    final needle = Paint()
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..color = kGoldDeep;
    canvas.drawLine(c - dir * 24, tip, needle);
    canvas.drawCircle(c, 7, Paint()..color = kGoldDeep);
    final cube = Rect.fromCenter(center: tip + dir * 18, width: 22, height: 22);
    canvas.drawRRect(
      RRect.fromRectAndRadius(cube, const Radius.circular(3)),
      Paint()..color = const Color(0xFF1F2937),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(cube, const Radius.circular(3)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = kGold,
    );
    canvas.drawRect(
      Rect.fromLTWH(cube.left, cube.top + 6, cube.width, 3),
      Paint()..color = kGold,
    );
  }

  @override
  bool shouldRepaint(_CompassPainter old) =>
      old.bearing != bearing || old.ring != ring || old.text != text;
}
