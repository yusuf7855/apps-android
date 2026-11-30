import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../game/audio.dart';
import '../l10n/gen/app_localizations.dart';
import 'kit.dart';

class BurstController extends ChangeNotifier {
  final _pending = <_BurstRequest>[];

  /// Spawns particles at [position] (global coordinates).
  void burst(
    Offset position, {
    List<Color> colors = const [
      Color(0xFFFFD54F),
      Color(0xFFFF6B9A),
      Color(0xFF64B5F6),
      Color(0xFF81C784),
    ],
    String? art,
    int count = 18,
  }) {
    _pending.add(_BurstRequest(position, colors, art, count));
    notifyListeners();
  }
}

class _BurstRequest {
  _BurstRequest(this.position, this.colors, this.art, this.count);
  final Offset position;
  final List<Color> colors;
  final String? art;
  final int count;
}

class _Particle {
  _Particle({
    required this.pos,
    required this.vel,
    required this.color,
    required this.size,
    required this.spin,
    required this.shape,
    this.art,
  });

  Offset pos;
  Offset vel;
  final Color color;
  final double size;
  final double spin;
  final int shape; // 0 circle, 1 star, 2 confetti strip
  final String? art;
  double rot = 0;
  double age = 0;
}

/// Overlay layer that renders bursts of stars, confetti and art particles.
class BurstLayer extends StatefulWidget {
  const BurstLayer({super.key, required this.controller, required this.child});

  final BurstController controller;
  final Widget child;

  @override
  State<BurstLayer> createState() => _BurstLayerState();
}

class _BurstLayerState extends State<BurstLayer>
    with SingleTickerProviderStateMixin {
  static const _life = 1.1;
  final _random = math.Random();
  final _particles = <_Particle>[];
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  final _key = GlobalKey();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_spawn);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_spawn);
    _ticker.dispose();
    super.dispose();
  }

  void _spawn() {
    final box = _key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || MediaQuery.disableAnimationsOf(context)) {
      widget.controller._pending.clear();
      return;
    }
    for (final req in widget.controller._pending) {
      final origin = box.globalToLocal(req.position);
      for (var i = 0; i < req.count; i++) {
        final a = _random.nextDouble() * math.pi * 2;
        final speed = 160 + _random.nextDouble() * 320;
        final isArt = req.art != null && i < 6;
        _particles.add(
          _Particle(
            pos: origin,
            vel: Offset(
              math.cos(a) * speed,
              math.sin(a) * speed - (isArt ? 200 : 120),
            ),
            color: req.colors[_random.nextInt(req.colors.length)],
            size: isArt
                ? 26 + _random.nextDouble() * 14
                : 6 + _random.nextDouble() * 8,
            spin: (_random.nextDouble() - 0.5) * 10,
            shape: _random.nextInt(3),
            art: isArt ? req.art : null,
          ),
        );
      }
    }
    widget.controller._pending.clear();
    _last = Duration.zero;
    if (!_ticker.isActive) _ticker.start();
  }

  void _tick(Duration elapsed) {
    final dt = _last == Duration.zero
        ? 1 / 60
        : (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    for (final p in _particles) {
      p.age += dt;
      p.vel = Offset(
        p.vel.dx * 0.97,
        p.vel.dy * 0.97 + (p.art != null ? 300 : 700) * dt,
      );
      p.pos += p.vel * dt;
      p.rot += p.spin * dt;
    }
    _particles.removeWhere((p) => p.age > _life);
    if (_particles.isEmpty) _ticker.stop();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      key: _key,
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: _ParticlePainter(_particles, _life)),
          ),
        ),
        for (final p in _particles.where((p) => p.art != null))
          Positioned(
            left: p.pos.dx - p.size / 2,
            top: p.pos.dy - p.size / 2,
            child: IgnorePointer(
              child: Opacity(
                opacity: (1 - p.age / _life).clamp(0.0, 1.0),
                child: Transform.rotate(
                  angle: p.rot * 0.3,
                  child: Art(p.art!, size: p.size),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ParticlePainter extends CustomPainter {
  _ParticlePainter(this.particles, this.life);

  final List<_Particle> particles;
  final double life;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in particles) {
      if (p.art != null) continue;
      paint.color = p.color.withValues(
        alpha: (1 - p.age / life).clamp(0.0, 1.0),
      );
      canvas.save();
      canvas.translate(p.pos.dx, p.pos.dy);
      canvas.rotate(p.rot);
      switch (p.shape) {
        case 0:
          canvas.drawCircle(Offset.zero, p.size / 2, paint);
        case 1:
          canvas.drawPath(_star(p.size * 0.7), paint);
        default:
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset.zero,
                width: p.size * 0.5,
                height: p.size * 1.3,
              ),
              const Radius.circular(2),
            ),
            paint,
          );
      }
      canvas.restore();
    }
  }

  Path _star(double r) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final rad = i.isEven ? r : r * 0.45;
      final a = -math.pi / 2 + i * math.pi / 5;
      final o = Offset(math.cos(a) * rad, math.sin(a) * rad);
      if (i == 0) {
        path.moveTo(o.dx, o.dy);
      } else {
        path.lineTo(o.dx, o.dy);
      }
    }
    return path..close();
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => true;
}

/// End-of-round celebration: confetti, three popping stars and big buttons.
Future<void> showCelebration(
  BuildContext context, {
  required int stars,
  required String title,
  required VoidCallback onAgain,
  VoidCallback? onNext,
  bool nextLocked = false,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: const Color(0xFF2A1B5C).withValues(alpha: 0.45),
    transitionDuration: const Duration(milliseconds: 450),
    transitionBuilder: (context, anim, _, child) => ScaleTransition(
      scale: CurvedAnimation(parent: anim, curve: Curves.elasticOut),
      child: FadeTransition(opacity: anim, child: child),
    ),
    pageBuilder: (context, _, _) => _Celebration(
      stars: stars,
      title: title,
      onAgain: onAgain,
      onNext: onNext,
      nextLocked: nextLocked,
    ),
  );
}

class _Celebration extends ConsumerStatefulWidget {
  const _Celebration({
    required this.stars,
    required this.title,
    required this.onAgain,
    required this.nextLocked,
    this.onNext,
  });

  final int stars;
  final String title;
  final VoidCallback onAgain;
  final VoidCallback? onNext;
  final bool nextLocked;

  @override
  ConsumerState<_Celebration> createState() => _CelebrationState();
}

class _CelebrationState extends ConsumerState<_Celebration> {
  final _confetti = ConfettiController();

  @override
  void initState() {
    super.initState();
    final audio = ref.read(gameAudioProvider);
    audio.play(Sfx.success);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _confetti.burst();
      audio.say(widget.title, ttsLanguageOf(context));
    });
    for (var i = 0; i < widget.stars; i++) {
      Future<void>.delayed(Duration(milliseconds: 500 + i * 280), () {
        if (mounted) audio.play(Sfx.sparkle);
      });
    }
    Haptics.success();
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ConfettiOverlay(
      controller: _confetti,
      child: Center(
        child: Material(
          type: MaterialType.transparency,
          child: Container(
            margin: const EdgeInsets.all(28),
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFFDF5), Color(0xFFFFF1C9)],
              ),
              borderRadius: BorderRadius.circular(36),
              border: Border.all(color: const Color(0xFFFFC94A), width: 6),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 30,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Art('trophy', size: 96)
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .moveY(
                      begin: -4,
                      end: 4,
                      duration: 1200.ms,
                      curve: Curves.easeInOut,
                    ),
                const SizedBox(height: 4),
                KidText(widget.title, size: 40),
                const SizedBox(height: 10),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < 3; i++)
                      Padding(
                        padding: EdgeInsets.only(
                          left: 6,
                          right: 6,
                          bottom: i == 1 ? 14 : 0,
                        ),
                        child:
                            Opacity(
                                  opacity: i < widget.stars ? 1 : 0.25,
                                  child: Art('star', size: i == 1 ? 70 : 56),
                                )
                                .animate(delay: (500 + i * 280).ms)
                                .scaleXY(
                                  begin: 0,
                                  end: 1,
                                  duration: 500.ms,
                                  curve: Curves.elasticOut,
                                ),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    BubblyButton(
                      color: const Color(0xFF42A5F5),
                      semanticLabel: l10n.playAgain,
                      onTap: () {
                        Navigator.of(context).pop();
                        widget.onAgain();
                      },
                      child: const Icon(
                        Icons.replay_rounded,
                        color: Colors.white,
                        size: 40,
                      ),
                    ),
                    if (widget.onNext != null) ...[
                      const SizedBox(width: 16),
                      BubblyButton(
                        color: widget.nextLocked
                            ? const Color(0xFFB0A8C8)
                            : const Color(0xFF66BB6A),
                        semanticLabel: l10n.next,
                        onTap: () {
                          Navigator.of(context).pop();
                          widget.onNext!();
                        },
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (widget.nextLocked) ...[
                              const Art('lock', size: 30),
                              const SizedBox(width: 4),
                            ],
                            const Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: 40,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Picks the TTS language from the widget tree.
/// Text-to-speech voice for the app's language.
String ttsLanguageOf(BuildContext context) =>
    switch (Localizations.localeOf(context).languageCode) {
      'tr' => 'tr-TR',
      'de' => 'de-DE',
      'es' => 'es-ES',
      'fr' => 'fr-FR',
      'pt' => 'pt-BR',
      'id' => 'id-ID',
      _ => 'en-US',
    };
