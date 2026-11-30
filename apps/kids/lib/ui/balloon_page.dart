import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../game/audio.dart';
import '../game/catalog.dart';
import '../game/progress.dart';
import '../l10n/gen/app_localizations.dart';
import 'fx.dart';
import 'kit.dart';
import 'sky.dart';

class _Balloon {
  _Balloon({
    required this.x,
    required this.y,
    required this.speed,
    required this.size,
    required this.phase,
    required this.color,
  });

  double x; // px
  double y; // px (top of body)
  final double speed;
  final double size;
  final double phase;
  final BalloonColor color;
  double wobble = 0;

  Offset center(double t) =>
      Offset(x + math.sin(t * 1.6 + phase) * 10, y + size * 0.5);

  bool hit(Offset p, double t) {
    final c = center(t);
    final dx = (p.dx - c.dx) / (size * 0.46);
    final dy = (p.dy - c.dy) / (size * 0.56);
    return dx * dx + dy * dy <= 1.15;
  }
}

/// Balloon Pop: balloons float up, the voice asks for a color, kids pop it.
class BalloonPage extends ConsumerStatefulWidget {
  const BalloonPage({super.key, this.random});

  final math.Random? random;

  @override
  ConsumerState<BalloonPage> createState() => _BalloonPageState();
}

class _BalloonPageState extends ConsumerState<BalloonPage>
    with SingleTickerProviderStateMixin {
  static const perRound = 5;
  static const rounds = 3;

  late final math.Random _random = widget.random ?? math.Random();
  late final Ticker _ticker = createTicker(_tick);
  final _bursts = BurstController();
  final _areaKey = GlobalKey();
  final _balloons = <_Balloon>[];
  late List<BalloonColor> _available;
  late List<BalloonColor> _targets;
  int _round = 0;
  int _popped = 0;
  double _time = 0;
  double _spawnIn = 0;
  Duration _last = Duration.zero;
  Size _area = Size.zero;
  bool _between = false;

  BalloonColor get _target => _targets[_round];

  @override
  void initState() {
    super.initState();
    _available = ref.read(unlockedProvider)
        ? kBalloonColors
        : kBalloonColors.take(kFreeBalloonColors).toList();
    _newGame();
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _bursts.dispose();
    super.dispose();
  }

  void _newGame() {
    _targets = ([..._available]..shuffle(_random)).take(rounds).toList();
    _round = 0;
    _popped = 0;
    _between = false;
    _balloons.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) => _announce());
  }

  void _announce() {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    ref
        .read(gameAudioProvider)
        .say(
          l10n.popColor(colorName(l10n, _target.id)),
          ttsLanguageOf(context),
        );
  }

  void _tick(Duration elapsed) {
    final dt = _last == Duration.zero
        ? 1 / 60
        : math.min(0.05, (elapsed - _last).inMicroseconds / 1e6);
    _last = elapsed;
    _time += dt;
    if (_area.isEmpty) return;
    final scale = (_area.width / 400).clamp(0.85, 1.35);

    _spawnIn -= dt;
    if (_spawnIn <= 0 && _balloons.length < 8 && !_between) {
      _spawnIn = 0.7 + _random.nextDouble() * 0.5;
      final wantTarget =
          _random.nextDouble() < 0.45 ||
          !_balloons.any((b) => b.color == _target);
      final others = _available.where((c) => c != _target).toList();
      final color = wantTarget || others.isEmpty
          ? _target
          : others[_random.nextInt(others.length)];
      final size = (84 + _random.nextDouble() * 22) * scale;
      _balloons.add(
        _Balloon(
          x: size * 0.6 + _random.nextDouble() * (_area.width - size * 1.2),
          y: _area.height + size * 0.2,
          speed: (70 + _random.nextDouble() * 45 + _round * 12) * scale,
          size: size,
          phase: _random.nextDouble() * math.pi * 2,
          color: color,
        ),
      );
    }
    for (final b in _balloons) {
      b.y -= b.speed * dt;
      if (b.wobble > 0) b.wobble = math.max(0, b.wobble - dt);
    }
    _balloons.removeWhere((b) => b.y < -b.size * 2);
    setState(() {});
  }

  void _tapDown(TapDownDetails d) {
    if (_between) return;
    final t = _time;
    for (final b in _balloons.reversed) {
      if (!b.hit(d.localPosition, t)) continue;
      final audio = ref.read(gameAudioProvider);
      final l10n = AppLocalizations.of(context);
      if (b.color == _target) {
        _balloons.remove(b);
        audio.play(Sfx.pop);
        Haptics.light();
        final box = _areaKey.currentContext?.findRenderObject() as RenderBox?;
        if (box != null) {
          _bursts.burst(
            box.localToGlobal(b.center(t)),
            colors: [b.color.color, b.color.light, Colors.white],
            count: 24,
          );
        }
        _popped++;
        if (_popped >= perRound) _roundDone();
      } else {
        b.wobble = 0.5;
        audio.play(Sfx.wrong);
        audio.say(
          l10n.thisIsColor(colorName(l10n, b.color.id).toLowerCase()),
          ttsLanguageOf(context),
        );
      }
      return;
    }
  }

  Future<void> _roundDone() async {
    _between = true;
    final audio = ref.read(gameAudioProvider);
    final l10n = AppLocalizations.of(context);
    audio.play(Sfx.ding);
    audio.say(l10n.wellDone, ttsLanguageOf(context));
    await Future<void>.delayed(const Duration(milliseconds: 1300));
    if (!mounted) return;
    if (_round + 1 < rounds) {
      setState(() {
        _round++;
        _popped = 0;
        _between = false;
      });
      _announce();
      return;
    }
    await ref.read(progressProvider.notifier).addStars(3);
    if (!mounted) return;
    await showCelebration(
      context,
      stars: 3,
      title: l10n.amazing,
      onAgain: () => setState(_newGame),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BurstLayer(
      controller: _bursts,
      child: GameScaffold(
        background: const SkyBackground(),
        title: l10n.gameBalloons,
        child: Column(
          children: [
            const SizedBox(height: 8),
            GestureDetector(
                  onTap: _announce,
                  child: _PromptBanner(
                    color: _target,
                    text: l10n.popColor(colorName(l10n, _target.id)),
                    done: _popped,
                    total: perRound,
                  ),
                )
                .animate(key: ValueKey(_round))
                .scaleXY(
                  begin: 0.7,
                  duration: 500.ms,
                  curve: Curves.elasticOut,
                ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) {
                  _area = box.biggest;
                  return GestureDetector(
                    key: _areaKey,
                    behavior: HitTestBehavior.opaque,
                    onTapDown: _tapDown,
                    child: CustomPaint(
                      size: box.biggest,
                      painter: _BalloonPainter(List.of(_balloons), _time),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PromptBanner extends StatelessWidget {
  const _PromptBanner({
    required this.color,
    required this.text,
    required this.done,
    required this.total,
  });

  final BalloonColor color;
  final String text;
  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 18),
      padding: const EdgeInsets.fromLTRB(12, 8, 18, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: color.color, width: 4),
        boxShadow: [
          BoxShadow(
            color: color.color.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomPaint(
            size: const Size(40, 56),
            painter: _BalloonPainter.single(color),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: kKidsFont,
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                    height: 1.1,
                    color: kInk,
                  ),
                ),
                const SizedBox(height: 6),
                ProgressDots(total: total, done: done, color: color.color),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BalloonPainter extends CustomPainter {
  _BalloonPainter(this.balloons, this.t) : _single = null;

  _BalloonPainter.single(BalloonColor color)
    : balloons = const [],
      t = 0,
      _single = color;

  final List<_Balloon> balloons;
  final double t;
  final BalloonColor? _single;

  @override
  void paint(Canvas canvas, Size size) {
    final single = _single;
    if (single != null) {
      _draw(
        canvas,
        Offset(size.width / 2, size.height * 0.38),
        size.height * 0.62,
        single,
        0,
        0,
        0.4,
      );
      return;
    }
    for (final b in balloons) {
      final c = b.center(t);
      final rot = b.wobble > 0
          ? math.sin(b.wobble * 40) * 0.18 * (b.wobble / 0.5)
          : math.sin(t * 1.6 + b.phase) * 0.06;
      _draw(canvas, c, b.size, b.color, rot, b.phase, 1.1);
    }
  }

  void _draw(
    Canvas canvas,
    Offset c,
    double s,
    BalloonColor color,
    double rot,
    double phase,
    double stringLength,
  ) {
    final w = s * 0.46;
    final h = s * 0.56;
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(rot);

    // String with a gentle wave
    final string = Path()..moveTo(0, h + s * 0.06);
    final sway = math.sin(t * 3 + phase) * s * 0.08;
    string.cubicTo(
      sway,
      h + s * 0.35 * stringLength,
      -sway,
      h + s * 0.65 * stringLength,
      sway * 0.5,
      h + s * stringLength,
    );
    canvas.drawPath(
      string,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.5, s * 0.022)
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.9),
    );

    // Body: rounder at the top, tapered towards the knot
    final body = Path()
      ..moveTo(0, -h)
      ..cubicTo(w * 1.12, -h, w * 1.18, h * 0.25, 0, h)
      ..cubicTo(-w * 1.18, h * 0.25, -w * 1.12, -h, 0, -h)
      ..close();
    canvas.drawShadow(body, Colors.black, 4, false);
    final dark = HSLColor.fromColor(color.color);
    final edge = dark
        .withLightness((dark.lightness - 0.15).clamp(0, 1))
        .toColor();
    canvas.drawPath(
      body,
      Paint()
        ..shader =
            RadialGradient(
              center: const Alignment(-0.35, -0.45),
              radius: 0.95,
              colors: [color.light, color.color, edge],
              stops: const [0, 0.55, 1],
            ).createShader(
              Rect.fromCenter(
                center: Offset.zero,
                width: w * 2.2,
                height: h * 2,
              ),
            ),
    );

    // Knot
    final knot = Path()
      ..moveTo(-s * 0.05, h + s * 0.06)
      ..lineTo(s * 0.05, h + s * 0.06)
      ..lineTo(0, h - s * 0.01)
      ..close();
    canvas.drawPath(knot, Paint()..color = edge);

    // Glossy highlights
    canvas.save();
    canvas.translate(-w * 0.42, -h * 0.45);
    canvas.rotate(-0.5);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: w * 0.45, height: h * 0.32),
      Paint()..color = Colors.white.withValues(alpha: 0.55),
    );
    canvas.restore();
    canvas.drawCircle(
      Offset(-w * 0.12, -h * 0.72),
      s * 0.035,
      Paint()..color = Colors.white.withValues(alpha: 0.7),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BalloonPainter old) => true;
}
