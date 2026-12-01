import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../game/catalog.dart';

/// What the friend is doing right now; the game and the screens animate
/// these values, [paintFriend] draws them.
class FriendPose {
  /// Seconds since the friend appeared (idle breathing, blinking).
  double t = 0;

  /// Where the eyes look: a direction, length up to 1.
  double lookX = 0;
  double lookY = 0.2;

  /// 0 = closed smile, 1 = wide open (the snack is close).
  double open = 0;

  /// Chewing, 0 = not eating; counts up while munching.
  double chew = 0;

  /// 0–1: happy (eyes closed in a smile, little hop).
  double joy = 0;

  /// 0–1: a little sad ("oh no") after a miss.
  double sad = 0;

  /// Extra squash from the munch (bounces back).
  double squash = 0;

  void lookAt(double dx, double dy) {
    final l = math.sqrt(dx * dx + dy * dy);
    if (l < 1e-6) return;
    final k = math.min(1.0, l / 120);
    lookX = dx / l * k;
    lookY = dy / l * k;
  }

  /// Eyelids, from the idle blink cycle (0 open … 1 shut).
  double get blink {
    final phase = (t + 0.7) % 3.6;
    if (phase > 0.16) return 0;
    return math.sin(phase / 0.16 * math.pi);
  }
}

/// Body colours of each species.
class _Look {
  const _Look({
    required this.fur,
    required this.furDark,
    required this.face,
    required this.belly,
    required this.inner,
    required this.nose,
  });
  final Color fur;
  final Color furDark;
  final Color face;
  final Color belly;
  final Color inner;
  final Color nose;
}

const _looks = {
  Species.hamster: _Look(
    fur: Color(0xFFF6A64F),
    furDark: Color(0xFFD9772F),
    face: Color(0xFFFFEBCD),
    belly: Color(0xFFFFF1DC),
    inner: Color(0xFFFF9EAA),
    nose: Color(0xFFFF8FA0),
  ),
  Species.lamb: _Look(
    fur: Color(0xFFFFFFFF),
    furDark: Color(0xFFDCD3F2),
    face: Color(0xFFFFE3CF),
    belly: Color(0xFFFFFFFF),
    inner: Color(0xFFFFB3C6),
    nose: Color(0xFF8A5A67),
  ),
  Species.seal: _Look(
    fur: Color(0xFFB9C9DC),
    furDark: Color(0xFF8197B3),
    face: Color(0xFFF4F8FC),
    belly: Color(0xFFE9F0F8),
    inner: Color(0xFFFFB3C6),
    nose: Color(0xFF3A3346),
  ),
};

const _ink = Color(0xFF2E2238);
const _mouthDark = Color(0xFF8E2442);
const _tongue = Color(0xFFFF7B93);

final _paint = Paint()..isAntiAlias = true;
final _stroke = Paint()
  ..isAntiAlias = true
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round;

/// Draws a friend whose head (radius [r]) is centred at [c]; the body sits
/// below it, its bottom at `c.dy + 1.6 r`.
void paintFriend(
  Canvas canvas,
  Offset c,
  double r,
  Species species,
  FriendPose p,
) {
  final look = _looks[species]!;
  final breathe = math.sin(p.t * math.pi * 2 / 2.4);
  final hop = p.joy > 0 ? (math.sin(p.t * 9).abs() * 0.12 * r * p.joy) : 0.0;
  final chewing = p.chew > 0;
  final jaw = chewing ? (math.sin(p.chew * math.pi * 2 * 2.6) * 0.5 + 0.5) : 0;

  canvas.save();
  canvas.translate(c.dx, c.dy - hop);

  // Soft shadow on the perch.
  _paint
    ..shader = null
    ..color = Colors.black.withValues(alpha: 0.16);
  canvas.drawOval(
    Rect.fromCenter(
      center: Offset(0, 1.6 * r + hop),
      width: 1.7 * r - hop * 2,
      height: 0.28 * r,
    ),
    _paint,
  );

  // Body (breathing).
  final bodyH = 1.08 * r * (1 + 0.025 * breathe - 0.08 * p.squash);
  final bodyW = 1.55 * r * (1 + 0.06 * p.squash);
  final body = Rect.fromLTWH(-bodyW / 2, 1.6 * r - bodyH, bodyW, bodyH);
  _shade(body, look.fur, look.furDark);
  canvas.drawOval(body, _paint);
  _outline(canvas, Path()..addOval(body), look, r);
  _paint
    ..shader = null
    ..color = look.belly;
  canvas.drawOval(
    Rect.fromCenter(
      center: Offset(0, body.center.dy + 0.12 * r),
      width: bodyW * 0.62,
      height: bodyH * 0.7,
    ),
    _paint,
  );

  // Paws: up and waving when the snack is near or after the munch.
  final excited = math.max(p.open, p.joy);
  for (final side in const [-1.0, 1.0]) {
    final wave = math.sin(p.t * 10 + side) * 0.12 * r * excited;
    final pawC = Offset(
      side * (0.55 * r - 0.1 * r * excited),
      body.center.dy - 0.05 * r - 0.45 * r * excited + wave,
    );
    _paint
      ..shader = null
      ..color = species == Species.lamb ? look.face : look.furDark;
    canvas.drawOval(
      Rect.fromCenter(center: pawC, width: 0.32 * r, height: 0.38 * r),
      _paint,
    );
  }
  // Feet.
  for (final side in const [-1.0, 1.0]) {
    _paint
      ..shader = null
      ..color = species == Species.lamb ? look.face : look.furDark;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(side * 0.36 * r, 1.55 * r),
        width: 0.42 * r,
        height: 0.22 * r,
      ),
      _paint,
    );
  }

  // Head (a slight bob with the breath).
  canvas.translate(0, -0.03 * r * breathe);
  switch (species) {
    case Species.hamster:
      _hamsterHead(canvas, r, look, p, jaw.toDouble());
    case Species.lamb:
      _lambHead(canvas, r, look, p);
    case Species.seal:
      _sealHead(canvas, r, look, p);
  }
  _face(canvas, r, look, species, p, jaw.toDouble());
  canvas.restore();
}

/// A thin darker rim so the friend reads on any background (a white lamb
/// on white clouds).
void _outline(Canvas canvas, Path path, _Look look, double r) {
  _stroke
    ..color = Color.lerp(look.furDark, _ink, 0.35)!.withValues(alpha: 0.55)
    ..strokeWidth = 0.045 * r;
  canvas.drawPath(path, _stroke);
}

void _shade(Rect rect, Color light, Color dark) {
  // A shader is still modulated by the paint's alpha: make it opaque.
  _paint.color = const Color(0xFFFFFFFF);
  _paint.shader = RadialGradient(
    center: const Alignment(-0.35, -0.45),
    radius: 0.95,
    colors: [Color.lerp(light, Colors.white, 0.25)!, light, dark],
    stops: const [0, 0.55, 1],
  ).createShader(rect);
}

void _hamsterHead(
  Canvas canvas,
  double r,
  _Look look,
  FriendPose p,
  double jaw,
) {
  // Ears.
  for (final side in const [-1.0, 1.0]) {
    final e = Offset(side * 0.68 * r, -0.72 * r);
    _paint
      ..shader = null
      ..color = look.furDark;
    canvas.drawCircle(e, 0.27 * r, _paint);
    _paint.color = look.inner;
    canvas.drawCircle(e + Offset(0, 0.02 * r), 0.16 * r, _paint);
  }
  final head = Rect.fromCenter(
    center: Offset.zero,
    width: 2.16 * r,
    height: 1.9 * r,
  );
  _shade(head, look.fur, look.furDark);
  canvas.drawOval(head, _paint);
  _outline(canvas, Path()..addOval(head), look, r);
  // Cream face with cheek pouches that puff while chewing.
  final puff = p.chew > 0 ? 0.1 * r + 0.06 * r * jaw : 0.0;
  _paint
    ..shader = null
    ..color = look.face;
  for (final side in const [-1.0, 1.0]) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(side * 0.48 * r, 0.32 * r),
        width: 0.88 * r + puff * 2,
        height: 0.74 * r + puff * 1.4,
      ),
      _paint,
    );
  }
  canvas.drawOval(
    Rect.fromCenter(
      center: Offset(0, 0.38 * r),
      width: 0.8 * r,
      height: 0.72 * r,
    ),
    _paint,
  );
  // A darker stripe on the forehead.
  _paint.color = look.furDark.withValues(alpha: 0.5);
  canvas.drawOval(
    Rect.fromCenter(
      center: Offset(0, -0.62 * r),
      width: 0.22 * r,
      height: 0.42 * r,
    ),
    _paint,
  );
}

/// The lamb's wool outline per head size (path unions are not free).
final _woolCache = <double, Path>{};

void _lambHead(Canvas canvas, double r, _Look look, FriendPose p) {
  // Floppy ears out to the sides.
  for (final side in const [-1.0, 1.0]) {
    canvas.save();
    canvas.translate(side * 0.86 * r, -0.12 * r);
    canvas.rotate(side * (0.35 + 0.08 * math.sin(p.t * 2)));
    _paint
      ..shader = null
      ..color = const Color(0xFFF2C9B3);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 0.6 * r, height: 0.3 * r),
      _paint,
    );
    _paint.color = look.inner;
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 0.38 * r, height: 0.15 * r),
      _paint,
    );
    canvas.restore();
  }
  // Wool: a ring of puffs (outlined as one shape), then the face.
  const puffs = 11;
  final wool = _woolCache.putIfAbsent(r, () {
    var path = Path();
    for (var i = 0; i < puffs; i++) {
      final a = -math.pi / 2 + (i - puffs / 2) * 0.42;
      final o = Offset(
        math.cos(a) * 0.78 * r,
        math.sin(a) * 0.68 * r - 0.08 * r,
      );
      path = Path.combine(
        PathOperation.union,
        path,
        Path()..addOval(Rect.fromCircle(center: o, radius: 0.34 * r)),
      );
    }
    return path;
  });
  _outline(canvas, wool, look, r);
  for (var i = 0; i < puffs; i++) {
    final a = -math.pi / 2 + (i - puffs / 2) * 0.42;
    final o = Offset(math.cos(a) * 0.78 * r, math.sin(a) * 0.68 * r - 0.08 * r);
    final rect = Rect.fromCircle(center: o, radius: 0.34 * r);
    _shade(rect, look.fur, look.furDark);
    canvas.drawCircle(o, 0.34 * r, _paint);
  }
  final face = Rect.fromCenter(
    center: Offset(0, 0.12 * r),
    width: 1.5 * r,
    height: 1.56 * r,
  );
  _shade(face, look.face, const Color(0xFFE9B99E));
  canvas.drawOval(face, _paint);
  // Wool fringe on top.
  for (final (dx, dy, s) in const [
    (-0.32, -0.6, 0.27),
    (0.0, -0.72, 0.3),
    (0.32, -0.6, 0.27),
  ]) {
    final o = Offset(dx * r, dy * r);
    _shade(Rect.fromCircle(center: o, radius: s * r), look.fur, look.furDark);
    canvas.drawCircle(o, s * r, _paint);
  }
}

void _sealHead(Canvas canvas, double r, _Look look, FriendPose p) {
  final head = Rect.fromCenter(
    center: Offset.zero,
    width: 2.0 * r,
    height: 1.86 * r,
  );
  _shade(head, look.fur, look.furDark);
  canvas.drawOval(head, _paint);
  _outline(canvas, Path()..addOval(head), look, r);
  // A few darker spots.
  _paint
    ..shader = null
    ..color = look.furDark.withValues(alpha: 0.45);
  for (final (dx, dy, s) in const [
    (-0.5, -0.55, 0.07),
    (-0.32, -0.7, 0.05),
    (0.55, -0.48, 0.06),
  ]) {
    canvas.drawCircle(Offset(dx * r, dy * r), s * r, _paint);
  }
  // White muzzle puffs.
  _paint.color = look.face;
  for (final side in const [-1.0, 1.0]) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(side * 0.2 * r, 0.32 * r),
        width: 0.5 * r,
        height: 0.4 * r,
      ),
      _paint,
    );
  }
}

void _face(
  Canvas canvas,
  double r,
  _Look look,
  Species species,
  FriendPose p,
  double jaw,
) {
  // Eyes: white, big pupils that follow the snack, closed in a smile when
  // happy, slanted brows when sad.
  final happy = p.joy > 0.3 || p.chew > 0;
  final eyeY = -0.12 * r;
  for (final side in const [-1.0, 1.0]) {
    final e = Offset(side * 0.36 * r, eyeY);
    if (happy) {
      _stroke
        ..color = _ink
        ..strokeWidth = 0.075 * r;
      canvas.drawArc(
        Rect.fromCenter(center: e, width: 0.34 * r, height: 0.3 * r),
        math.pi * 1.1,
        math.pi * 0.8,
        false,
        _stroke,
      );
      continue;
    }
    final lid = p.blink;
    final eye = Rect.fromCenter(
      center: e,
      width: 0.4 * r,
      height: 0.48 * r * (1 - 0.92 * lid),
    );
    _paint
      ..shader = null
      ..color = Colors.white;
    canvas.drawOval(eye, _paint);
    _stroke
      ..color = _ink.withValues(alpha: 0.25)
      ..strokeWidth = 0.025 * r;
    canvas.drawOval(eye, _stroke);
    if (lid < 0.6) {
      final pupil = e + Offset(p.lookX * 0.08 * r, p.lookY * 0.1 * r);
      final pr = 0.15 * r * (1 + 0.15 * p.open);
      canvas.save();
      canvas.clipPath(Path()..addOval(eye));
      _paint.color = _ink;
      canvas.drawCircle(pupil, pr, _paint);
      _paint.color = Colors.white;
      canvas.drawCircle(pupil + Offset(0.05 * r, -0.06 * r), 0.055 * r, _paint);
      canvas.drawCircle(pupil + Offset(-0.05 * r, 0.05 * r), 0.025 * r, _paint);
      canvas.restore();
    }
    if (p.sad > 0) {
      _stroke
        ..color = _ink.withValues(alpha: p.sad)
        ..strokeWidth = 0.06 * r;
      // Inner ends raised: worried, never cross.
      canvas.drawLine(
        e + Offset(-side * 0.16 * r, -0.36 * r - 0.08 * r * p.sad),
        e + Offset(side * 0.14 * r, -0.27 * r),
        _stroke,
      );
    }
  }

  // Blush.
  _paint
    ..shader = null
    ..color = const Color(0xFFFF8F9E).withValues(alpha: 0.55);
  for (final side in const [-1.0, 1.0]) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(side * 0.64 * r, 0.16 * r),
        width: 0.3 * r,
        height: 0.17 * r,
      ),
      _paint,
    );
  }

  // Nose.
  final noseY = species == Species.lamb ? 0.2 * r : 0.18 * r;
  _paint.color = look.nose;
  canvas.drawOval(
    Rect.fromCenter(
      center: Offset(0, noseY),
      width: (species == Species.seal ? 0.2 : 0.16) * r,
      height: 0.11 * r,
    ),
    _paint,
  );
  if (species == Species.seal) {
    // Whisker dots.
    _paint.color = look.furDark;
    for (final side in const [-1.0, 1.0]) {
      for (final (dx, dy) in const [(0.16, 0.3), (0.26, 0.36), (0.2, 0.42)]) {
        canvas.drawCircle(Offset(side * dx * r, dy * r), 0.022 * r, _paint);
      }
    }
  }

  // Mouth.
  final mouth = Offset(0, 0.4 * r);
  final open = p.chew > 0 ? 0.12 * jaw : p.open;
  if (open < 0.08) {
    // A closed smile ("ω"), a little wobble when sad.
    _stroke
      ..color = _ink
      ..strokeWidth = 0.06 * r;
    final path = Path()
      ..moveTo(mouth.dx - 0.2 * r, mouth.dy - 0.02 * r)
      ..quadraticBezierTo(
        mouth.dx - 0.1 * r,
        mouth.dy + (p.sad > 0 ? -0.04 : 0.12) * r,
        mouth.dx,
        mouth.dy,
      )
      ..quadraticBezierTo(
        mouth.dx + 0.1 * r,
        mouth.dy + (p.sad > 0 ? -0.04 : 0.12) * r,
        mouth.dx + 0.2 * r,
        mouth.dy - 0.02 * r,
      );
    canvas.drawPath(path, _stroke);
    return;
  }
  final w = (0.26 + 0.2 * open) * r;
  final h = (0.1 + 0.42 * open) * r;
  final rect = Rect.fromCenter(
    center: mouth + Offset(0, h * 0.35),
    width: w,
    height: h,
  );
  _paint.color = _mouthDark;
  canvas.drawOval(rect, _paint);
  canvas.save();
  canvas.clipPath(Path()..addOval(rect));
  _paint.color = _tongue;
  canvas.drawOval(
    Rect.fromCenter(
      center: Offset(rect.center.dx, rect.bottom - h * 0.12),
      width: w * 0.7,
      height: h * 0.55,
    ),
    _paint,
  );
  if (species == Species.hamster) {
    _paint.color = Colors.white;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          rect.center.dx - 0.08 * r,
          rect.top - 0.01 * r,
          0.075 * r,
          0.11 * r,
        ),
        Radius.circular(0.02 * r),
      ),
      _paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          rect.center.dx + 0.005 * r,
          rect.top - 0.01 * r,
          0.075 * r,
          0.11 * r,
        ),
        Radius.circular(0.02 * r),
      ),
      _paint,
    );
  }
  canvas.restore();
}

/// A friend as a widget: idle breathing and blinking, eyes that wander,
/// optional periodic "yum" (mouth opens and munches), for the title screen,
/// the map and the celebration card.
class FriendView extends StatefulWidget {
  const FriendView({
    super.key,
    required this.species,
    this.size = 120,
    this.happy = false,
    this.hungry = false,
  });

  final Species species;
  final double size;

  /// Eyes closed in a smile, little hops.
  final bool happy;

  /// Mouth opens and closes every few seconds, eyes look up.
  final bool hungry;

  @override
  State<FriendView> createState() => _FriendViewState();
}

class _FriendViewState extends State<FriendView>
    with SingleTickerProviderStateMixin {
  final _pose = FriendPose();
  late final Ticker _ticker = createTicker(_tick);
  final _repaint = ValueNotifier<int>(0);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _ticker.stop();
    } else if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  void _tick(Duration elapsed) {
    final t = elapsed.inMicroseconds / 1e6;
    _pose.t = t;
    _pose.joy = widget.happy ? 1 : 0;
    if (widget.hungry) {
      final phase = t % 4.0;
      _pose.open = phase < 1.2 ? math.sin(phase / 1.2 * math.pi) : 0;
      _pose.lookAt(math.sin(t * 0.7) * 60, -80);
    } else {
      _pose.lookAt(math.sin(t * 0.5) * 80, math.cos(t * 0.37) * 40 + 20);
    }
    _repaint.value++;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _repaint.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: widget.size,
      height: widget.size * 1.18,
      child: CustomPaint(
        painter: _FriendPainter(widget.species, _pose, _repaint),
      ),
    ),
  );
}

class _FriendPainter extends CustomPainter {
  _FriendPainter(this.species, this.pose, Listenable repaint)
    : super(repaint: repaint);

  final Species species;
  final FriendPose pose;

  @override
  void paint(Canvas canvas, Size size) {
    // Head radius so that ears/wool and feet fit the box.
    final r = size.width / 2.5;
    paintFriend(canvas, Offset(size.width / 2, r * 1.05), r, species, pose);
  }

  @override
  bool shouldRepaint(_FriendPainter old) => old.species != species;
}
