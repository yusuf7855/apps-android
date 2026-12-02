import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../game/catalog.dart';
import '../../game/level.dart';
import '../../game/levels.dart';
import '../../game/sim.dart';
import 'art_cache.dart';
import 'controller.dart';
import 'friend.dart';
import 'props.dart';
import 'scenery.dart';

/// Where the 360 × 640 world sits on screen: uniformly scaled to fit the
/// space between [top] and [bottom] insets, its bottom on the bottom inset
/// (taller screens show more sky).
@immutable
class GameLayout {
  const GameLayout(this.size, this.scale, this.offset);

  factory GameLayout.fit(Size size, {double top = 0, double bottom = 0}) {
    final h = math.max(1.0, size.height - top - bottom);
    final s = math.min(size.width / kWorldWidth, h / kWorldHeight);
    final ox = (size.width - kWorldWidth * s) / 2;
    final oy = size.height - bottom - kWorldHeight * s;
    return GameLayout(size, s, Offset(ox, oy));
  }

  final Size size;
  final double scale;
  final Offset offset;

  Offset toWorld(Offset screen) => (screen - offset) / scale;
  Offset toScreen(double x, double y) => offset + Offset(x, y) * scale;

  /// The part of the world visible on screen (beyond 360 × 640).
  Rect get view => Rect.fromLTRB(
    -offset.dx / scale,
    -offset.dy / scale,
    (size.width - offset.dx) / scale,
    (size.height - offset.dy) / scale,
  );

  @override
  bool operator ==(Object other) =>
      other is GameLayout &&
      other.size == size &&
      other.scale == scale &&
      other.offset == offset;

  @override
  int get hashCode => Object.hash(size, scale, offset);
}

/// Art every level needs.
const kGameArt = ['glowing_star', 'hand'];

/// The game canvas: drives [controller] from a ticker and turns touches
/// into world coordinates.
class GameView extends StatefulWidget {
  const GameView({
    super.key,
    required this.controller,
    this.topInset = 0,
    this.bottomInset = 0,
    this.semanticLabel,
  });

  final GameController controller;
  final double topInset;
  final double bottomInset;
  final String? semanticLabel;

  @override
  State<GameView> createState() => _GameViewState();
}

class _GameViewState extends State<GameView>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  late Scenery _scenery = Scenery(widget.controller.theme);
  GameLayout? _layout;

  @override
  void initState() {
    super.initState();
    _ticker.start();
  }

  @override
  void didUpdateWidget(GameView old) {
    super.didUpdateWidget(old);
    if (old.controller.theme != widget.controller.theme) {
      _scenery.dispose();
      _scenery = Scenery(widget.controller.theme);
    }
  }

  void _tick(Duration elapsed) {
    final dt = _last == Duration.zero
        ? 1 / 60
        : (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    widget.controller.advance(dt);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _scenery.dispose();
    super.dispose();
  }

  Offset _world(Offset local) => _layout?.toWorld(local) ?? local;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = GameLayout.fit(
          constraints.biggest,
          top: widget.topInset,
          bottom: widget.bottomInset,
        );
        _layout = layout;
        final c = widget.controller;
        return Semantics(
          label: widget.semanticLabel,
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (e) {
              final p = _world(e.localPosition);
              c.pointerDown(e.pointer, p.dx, p.dy);
            },
            onPointerMove: (e) {
              final p = _world(e.localPosition);
              c.pointerMove(e.pointer, p.dx, p.dy);
            },
            onPointerUp: (e) {
              final p = _world(e.localPosition);
              c.pointerUp(e.pointer, p.dx, p.dy);
            },
            onPointerCancel: (e) => c.pointerCancel(e.pointer),
            child: RepaintBoundary(
              child: CustomPaint(
                painter: GamePainter(c, _scenery, layout),
                size: Size.infinite,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Draws one frame of the game.
class GamePainter extends CustomPainter {
  GamePainter(this.c, this.scenery, this.layout) : super(repaint: c);

  final GameController c;
  final Scenery scenery;
  final GameLayout layout;

  static final _img = Paint()
    ..isAntiAlias = true
    ..filterQuality = FilterQuality.medium;
  static final _fill = Paint()..isAntiAlias = true;
  static final _line = Paint()
    ..isAntiAlias = true
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  static final _vinePath = Path();
  static final _pts = <double>[];

  double _lerp(double a, double b) => a + (b - a) * c.alpha;

  @override
  void paint(Canvas canvas, Size size) {
    final sim = c.sim;
    final level = c.level;
    final style = c.style;
    final theme = c.theme;
    final view = layout.view;
    final t = c.time;

    canvas.save();
    canvas.translate(layout.offset.dx, layout.offset.dy);
    canvas.scale(layout.scale);
    final shake = c.shakeOffset;
    canvas.translate(shake.dx, shake.dy);

    scenery.paint(canvas, view.inflate(8), t);

    // Blocks (removed planks fall away and fade).
    for (var i = 0; i < sim.blocks.length; i++) {
      final b = sim.blocks[i];
      final d = b.def;
      var fade = 1.0;
      if (b.removed) {
        final age = sim.time - b.removedAt;
        if (age > 0.45) continue;
        fade = 1 - age / 0.45;
        canvas.save();
        canvas.translate(0, 300 * age * age);
      }
      paintBlock(
        canvas,
        d,
        theme,
        style,
        extendLeft: d.x - d.w / 2 <= 0.5 ? (d.x - d.w / 2) - view.left + 8 : 0,
        extendRight: d.x + d.w / 2 >= kWorldWidth - 0.5
            ? view.right - (d.x + d.w / 2) + 8
            : 0,
        glow: d.removable && !b.removed ? c.plankGlow : 0,
        fade: fade,
        seed: i,
      );
      if (b.removed) canvas.restore();
    }
    for (var i = 0; i < level.mushrooms.length; i++) {
      paintMushroom(
        canvas,
        level.mushrooms[i],
        theme,
        squash: c.mushroomSquash[i],
      );
    }
    for (var i = 0; i < sim.world.levers.length; i++) {
      final l = sim.world.levers[i];
      paintSeesaw(canvas, l.cx, l.cy, l.hw, l.hh, l.offset, l.ux, l.uy, style);
    }

    _perch(canvas, theme, style);
    final species = style.species;
    final f = level.friend;
    paintFriend(canvas, Offset(f.x, f.y - 14.6), 38.5, species, c.friend);

    _vines(canvas, style);
    _stars(canvas, t);
    for (var i = 0; i < level.puffers.length; i++) {
      paintPuffer(canvas, level.puffers[i], t, c.pufferPuff[i]);
    }
    for (var i = 0; i < sim.stoneParticles.length; i++) {
      final p = sim.world.particles[sim.stoneParticles[i]];
      final x = _lerp(p.px, p.x);
      final y = _lerp(p.py, p.y);
      paintStone(canvas, x, y, p.radius, x / p.radius);
    }
    _balloons(canvas, t);
    for (final b in sim.bubbles) {
      if (b.burst || b.holding) continue;
      paintBubble(canvas, b.x, b.y, b.def.r, t);
    }
    _snack(canvas, t);
    c.particles.paint(canvas);
    _trail(canvas);
    _hint(canvas, t);
    canvas.restore();
  }

  void _perch(Canvas canvas, WorldTheme theme, WorldStyle style) {
    final p = c.sim.perch;
    final rect = Rect.fromCenter(
      center: Offset(p.cx, p.cy),
      width: p.hw * 2,
      height: p.hh * 2,
    );
    switch (theme) {
      case WorldTheme.meadow:
        // A tree stump with rings.
        final rr = RRect.fromRectAndRadius(rect, const Radius.circular(8));
        _fill.color = const Color(0xFFFFFFFF);
        _fill.shader = const LinearGradient(
          colors: [Color(0xFFC8874A), Color(0xFF9A5E2E)],
        ).createShader(rect);
        canvas.drawRRect(rr, _fill);
        _fill.shader = null;
        _fill.color = const Color(0xFFF2C98C);
        final top = Rect.fromLTWH(rect.left, rect.top - 5, rect.width, 10);
        canvas.drawOval(top, _fill);
        _line
          ..color = const Color(0xFFC8874A)
          ..strokeWidth = 1.4;
        canvas.drawOval(top.deflate(4), _line);
        canvas.drawOval(top.deflate(8), _line);
      case WorldTheme.clouds:
        // A puffy pink cushion.
        _fill.color = const Color(0xFFFFC2E2);
        final path = Path()
          ..addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(11)))
          ..addOval(
            Rect.fromCircle(
              center: rect.centerLeft + const Offset(8, -2),
              radius: 11,
            ),
          )
          ..addOval(
            Rect.fromCircle(
              center: rect.centerRight + const Offset(-8, -2),
              radius: 11,
            ),
          );
        canvas.drawShadow(path, const Color(0xFF8E5BC9), 3, false);
        canvas.drawPath(path, _fill);
        _line
          ..color = Colors.white.withValues(alpha: 0.7)
          ..strokeWidth = 2;
        canvas.drawLine(
          rect.topLeft + const Offset(10, 3),
          rect.topRight + const Offset(-10, 3),
          _line,
        );
      case WorldTheme.beach:
        // A striped beach towel on a rock.
        paintBlock(
          canvas,
          BlockDef(
            rect.center.dx,
            rect.center.dy,
            rect.width,
            rect.height,
            kind: BlockKind.rock,
          ),
          theme,
          style,
        );
        _fill.color = const Color(0xFFFF6F91);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(rect.left + 6, rect.top - 3, rect.width - 12, 6),
            const Radius.circular(3),
          ),
          _fill,
        );
        _fill.color = Colors.white;
        for (var x = rect.left + 12; x < rect.right - 10; x += 12) {
          canvas.drawRect(Rect.fromLTWH(x, rect.top - 3, 4, 6), _fill);
        }
    }
  }

  void _vines(Canvas canvas, WorldStyle style) {
    final sim = c.sim;
    final ps = sim.world.particles;
    for (final r in sim.ropes) {
      void draw(int from, int to, bool withHolder, double fade) {
        _pts.clear();
        for (var k = from; k <= to && k < r.points.length; k++) {
          final p = ps[r.points[k]];
          _pts
            ..add(_lerp(p.px, p.x))
            ..add(_lerp(p.py, p.y));
        }
        if (withHolder) {
          final h = ps[r.holder];
          _pts
            ..add(_lerp(h.px, h.x))
            ..add(_lerp(h.py, h.y));
        }
        if (_pts.length >= 4) {
          paintVine(canvas, _pts, style, fade: fade, path: _vinePath);
        }
      }

      final holderActive = ps[r.holder].active;
      if (r.intact) {
        draw(0, r.points.length - 1, holderActive, 1);
      } else {
        draw(0, r.cutLink, false, 1);
        // The cut end trails behind the snack, then falls away.
        final age = sim.time - r.cutTime;
        final fade = holderActive
            ? 1.0
            : (1 - (sim.time - sim.endedAt)).clamp(0.0, 1.0);
        if (fade > 0 && age >= 0) {
          draw(r.cutLink + 1, r.points.length - 1, holderActive, fade);
        }
      }
      paintPin(canvas, r.def.anchor.x, r.def.anchor.y);
    }
  }

  void _stars(Canvas canvas, double t) {
    final img = ArtCache.instance['glowing_star'];
    final sim = c.sim;
    for (var i = 0; i < sim.stars.length; i++) {
      final s = sim.stars[i];
      final pop = c.starPop[i];
      if (s.taken && pop >= 1) continue;
      final bob = math.sin(t * 2.6 + i * 1.3) * 3;
      final x = s.pos.x;
      final y = s.pos.y + bob;
      final scale = s.taken ? 1 + 0.8 * pop : 1 + 0.05 * math.sin(t * 4 + i);
      final alpha = s.taken ? 1 - pop : 1.0;
      paintHalo(
        canvas,
        x,
        y,
        30 * scale,
        alpha * (0.7 + 0.3 * math.sin(t * 3 + i)),
      );
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(math.sin(t * 1.7 + i) * 0.15);
      final half = 17 * scale;
      if (img != null) {
        _img.color = Colors.white.withValues(alpha: alpha);
        canvas.drawImageRect(
          img,
          Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
          Rect.fromLTRB(-half, -half, half, half),
          _img,
        );
      } else {
        _fill.color = const Color(0xFFFFC83D).withValues(alpha: alpha);
        canvas.drawCircle(Offset.zero, half * 0.7, _fill);
      }
      canvas.restore();
    }
  }

  void _balloons(Canvas canvas, double t) {
    final sim = c.sim;
    final ps = sim.world.particles;
    for (final b in sim.balloons) {
      if (b.popped) continue;
      final p = ps[b.particle];
      final x = _lerp(p.px, p.x);
      final y = _lerp(p.py, p.y);
      final h = ps[b.holder];
      double sx;
      double sy;
      if (b.released || !h.active) {
        sx = x + math.sin(t * 3) * 6;
        sy = y + b.def.length * 0.8;
      } else {
        sx = _lerp(h.px, h.x);
        sy = _lerp(h.py, h.y) - h.radius * 0.7;
      }
      final dist = math.sqrt((x - sx) * (x - sx) + (y - sy) * (y - sy));
      paintBalloon(
        canvas,
        x,
        y,
        p.radius,
        b.def.color,
        sx,
        sy,
        math.max(0, b.def.length - dist),
        t,
      );
    }
  }

  void _snack(Canvas canvas, double t) {
    final sim = c.sim;
    final s = sim.snackBody;
    var x = _lerp(s.px, s.x);
    var y = _lerp(s.py, s.y);
    var size = 50.0;
    if (sim.status == SimStatus.won) {
      // Slurped into the mouth.
      final k = (c.overFor / 0.18).clamp(0.0, 1.0);
      if (k >= 1) return;
      final f = c.level.friend;
      x += (f.x - x) * k;
      y += (f.y - y) * k;
      size *= 1 - 0.7 * k;
    }
    final img = ArtCache.instance[c.level.snack.name];
    canvas.save();
    canvas.translate(x, y);
    final sq = c.snackSquash;
    canvas.scale(1 + 0.16 * sq, 1 - 0.16 * sq);
    canvas.rotate(c.snackAngle);
    final half = size / 2;
    if (img != null) {
      _img.color = Colors.white;
      canvas.drawImageRect(
        img,
        Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
        Rect.fromLTRB(-half, -half, half, half),
        _img,
      );
    } else {
      _fill.color = const Color(0xFFFF5A5A);
      canvas.drawCircle(Offset.zero, kSnackRadius, _fill);
    }
    canvas.restore();
    final bubble = sim.caughtIn;
    if (bubble != null) {
      paintBubble(canvas, x, y, bubble.def.r, t);
    }
  }

  void _trail(Canvas canvas) {
    final pts = c.trail;
    if (pts.length < 2) return;
    for (var i = 1; i < pts.length; i++) {
      final a = pts[i - 1];
      final b = pts[i];
      final age = (c.time - b.t) / 0.3;
      final k = (1 - age).clamp(0.0, 1.0) * (i / pts.length);
      _line
        ..color = Colors.white.withValues(alpha: 0.85 * k)
        ..strokeWidth = 2 + 6 * k;
      canvas.drawLine(Offset(a.x, a.y), Offset(b.x, b.y), _line);
    }
  }

  /// The pointing hand of tutorial levels, following its target.
  void _hint(Canvas canvas, double t) {
    final hint = c.level.hint;
    if (hint == null || c.interacted || c.sim.over || t < 1.0) return;
    final target = hintTarget(c, hint);
    if (target == null) return;
    final img = ArtCache.instance['hand'];
    final appear = ((t - 1.0) * 3).clamp(0.0, 1.0);
    double hx;
    double hy;
    var press = 0.0;
    if (hint.act == Act.cut) {
      // Swipe across the vine, again and again.
      final phase = (t * 0.8) % 1.0;
      final k = Curves.easeInOut.transform((phase / 0.75).clamp(0.0, 1.0));
      hx = target.from.dx + (target.to.dx - target.from.dx) * k;
      hy = target.from.dy + (target.to.dy - target.from.dy) * k;
      if (phase < 0.75) {
        _line
          ..color = Colors.white.withValues(alpha: 0.7 * appear)
          ..strokeWidth = 4;
        canvas.drawLine(target.from, Offset(hx, hy), _line);
      }
    } else {
      final phase = (t * 1.1) % 1.0;
      press = phase < 0.2 ? math.sin(phase / 0.2 * math.pi) : 0;
      hx = target.from.dx;
      hy = target.from.dy;
      if (phase < 0.45) {
        _line
          ..color = Colors.white.withValues(alpha: (0.45 - phase) * 2 * appear)
          ..strokeWidth = 3;
        canvas.drawCircle(Offset(hx, hy), 10 + phase * 50, _line);
      }
    }
    // A soft glow so the hand reads on any scenery.
    paintGlow(canvas, hx + 6, hy + 22, 30, appear);
    canvas.save();
    canvas.translate(hx, hy);
    canvas.scale(1 - 0.12 * press);
    const w = 48.0;
    if (img != null) {
      _img.color = Colors.white.withValues(alpha: appear);
      canvas.drawImageRect(
        img,
        Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
        const Rect.fromLTWH(-w * 0.42, -2, w, w),
        _img,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(GamePainter old) =>
      old.c != c || old.layout != layout || old.scenery != scenery;
}

/// Where the hand points for [hint]: a swipe from [from] to [to] across a
/// vine, or a tap on [from].
({Offset from, Offset to})? hintTarget(GameController c, Hint hint) {
  final sim = c.sim;
  final ps = sim.world.particles;
  switch (hint.act) {
    case Act.cut:
      final r = sim.ropes[hint.index];
      if (!r.intact) return null;
      final mid = r.points.length ~/ 2;
      final a = ps[r.points[mid]];
      final b = ps[mid + 1 < r.points.length ? r.points[mid + 1] : r.holder];
      final dx = b.x - a.x;
      final dy = b.y - a.y;
      final l = math.max(1e-6, math.sqrt(dx * dx + dy * dy));
      final nx = -dy / l * 44;
      final ny = dx / l * 44;
      return (from: Offset(a.x - nx, a.y - ny), to: Offset(a.x + nx, a.y + ny));
    case Act.pop:
      final b = sim.balloons[hint.index];
      if (b.popped) return null;
      final p = ps[b.particle];
      return (from: Offset(p.x, p.y), to: Offset(p.x, p.y));
    case Act.remove:
      final b = sim.blocks[hint.index];
      if (b.removed) return null;
      return (from: Offset(b.def.x, b.def.y), to: Offset(b.def.x, b.def.y));
    case Act.puff:
      final p = c.level.puffers[hint.index];
      return (from: Offset(p.x, p.y), to: Offset(p.x, p.y));
    case Act.burst:
      final b = sim.bubbles[hint.index];
      if (b.burst) return null;
      return (from: Offset(b.x, b.y), to: Offset(b.x, b.y));
  }
}

/// Snack and level art to decode before a level starts.
Iterable<String> levelArt(LevelDef level) => [...kGameArt, level.snack.name];
