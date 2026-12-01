import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../game/audio.dart';
import '../../game/catalog.dart';
import '../../game/level.dart';
import '../../game/levels.dart';
import '../../game/sim.dart';
import '../../physics/world.dart';
import 'friend.dart';
import 'particles.dart';

/// One play of a level on screen: steps the deterministic simulation at its
/// fixed rate from real time (with slow motion on the final approach),
/// turns its events into sounds, haptics and particles, animates the friend
/// and handles touches (swipes cut vines, taps pop, puff and remove).
class GameController extends ChangeNotifier {
  GameController({
    required this.world,
    required this.index,
    required this.audio,
    this.reduceMotion = false,
    this.autoplay = false,
  }) {
    _start();
  }

  final int world;
  final int index;
  final GameAudio audio;
  final bool reduceMotion;

  /// Replays the level's scripted solution (demo builds, store shots).
  final bool autoplay;

  LevelDef get level => kWorlds[world].levels[index];
  WorldTheme get theme => kWorlds[world].theme;
  WorldStyle get style => styleOf(world);

  late GameSim sim;
  final particles = Particles();
  final friend = FriendPose();

  /// Seconds since the level (re)started, in real time.
  double time = 0;

  /// Interpolation between the last two simulation steps (0–1).
  double alpha = 0;
  double timeScale = 1;
  double _acc = 0;

  /// Screen shake in world units (decays).
  double shake = 0;
  double _shakeT = 0;
  Offset get shakeOffset => shake <= 0
      ? Offset.zero
      : Offset(math.sin(_shakeT * 61) * shake, math.cos(_shakeT * 47) * shake);

  // Cosmetic per-object animation.
  late List<double> mushroomSquash;
  late List<double> pufferPuff;
  late List<double> starPop;
  double snackAngle = 0;
  double _snackSpin = 0;
  double snackSquash = 0;
  double plankGlow = 0;

  /// The pointing hand shows until the player first does something.
  bool interacted = false;

  /// Seconds the round has been over (won or lost).
  double overFor = 0;
  bool _reported = false;
  int _nextMove = 0;

  /// The swipe trail: recent points (world units) with their age.
  final trail = <({double x, double y, double t})>[];
  final _pointers =
      <int, ({double x, double y, double t, double sx, double sy})>{};

  void Function(int stars)? onWin;
  void Function()? onLose;
  void Function(int starIndex)? onStar;

  void _start() {
    sim = GameSim(level);
    mushroomSquash = List.filled(level.mushrooms.length, 0);
    pufferPuff = List.filled(level.puffers.length, 0);
    starPop = List.filled(level.stars.length, 0);
    time = 0;
    alpha = 0;
    _acc = 0;
    timeScale = 1;
    shake = 0;
    snackAngle = 0;
    _snackSpin = 0;
    snackSquash = 0;
    overFor = 0;
    _reported = false;
    _nextMove = 0;
    interacted = autoplay;
    trail.clear();
    _pointers.clear();
    particles.clear();
    friend
      ..open = 0
      ..chew = 0
      ..joy = 0
      ..sad = 0
      ..squash = 0;
  }

  /// Starts the level over (one tap, instant).
  void restart() {
    _start();
    notifyListeners();
  }

  /// Advances by [dt] seconds of real time.
  void advance(double dt) {
    dt = dt.clamp(0.0, 0.05);
    time += dt;
    _updateTimeScale(dt);
    _acc += dt * timeScale;
    var steps = 0;
    while (_acc >= kStep && steps < 8) {
      _autoplay();
      sim.tick();
      _acc -= kStep;
      steps++;
      _handleEvents();
    }
    if (steps == 8) _acc = 0;
    alpha = (_acc / kStep).clamp(0.0, 1.0);
    _animate(dt);
    notifyListeners();
  }

  /// Plays [seconds] of the level at once (demo builds: a store shot of a
  /// level in mid-play or right after the munch, whatever the frame rate).
  void fastForward(double seconds) {
    while (time < seconds) {
      advance(1 / 60);
    }
  }

  void _autoplay() {
    if (!autoplay) return;
    final moves = level.solution;
    while (_nextMove < moves.length &&
        (moves[_nextMove].t * kStepsPerSecond).round() <= sim.step) {
      sim.perform(moves[_nextMove]);
      _nextMove++;
    }
  }

  void _updateTimeScale(double dt) {
    var target = 1.0;
    if (!sim.over && !reduceMotion) {
      final s = sim.snackBody;
      final dx = level.friend.x - s.x;
      final dy = level.friend.y - s.y;
      final d = math.sqrt(dx * dx + dy * dy);
      final approaching = s.vx * dx + s.vy * dy > 0;
      final speed = math.sqrt(s.vx * s.vx + s.vy * s.vy);
      if (d < 130 && approaching && speed > 120) target = 0.4;
    }
    timeScale += (target - timeScale) * math.min(1, dt * 8);
  }

  void _animate(double dt) {
    particles.update(dt);
    if (shake > 0) {
      _shakeT += dt;
      shake = math.max(0, shake - dt * 18);
    }
    for (var i = 0; i < mushroomSquash.length; i++) {
      mushroomSquash[i] = math.max(0, mushroomSquash[i] - dt * 4);
    }
    for (var i = 0; i < pufferPuff.length; i++) {
      pufferPuff[i] = math.max(0, pufferPuff[i] - dt * 3);
    }
    for (var i = 0; i < starPop.length; i++) {
      if (sim.stars[i].taken) starPop[i] = math.min(1, starPop[i] + dt * 3);
    }
    snackSquash = math.max(0, snackSquash - dt * 5);
    plankGlow = 0.5 + 0.5 * math.sin(time * 3.2);
    // Trail fades out over a third of a second.
    trail.removeWhere((p) => time - p.t > 0.3);

    final s = sim.snackBody;
    if (s.active) {
      if (s.touching) {
        _snackSpin = s.vx / s.radius;
      } else {
        _snackSpin *= 1 - math.min(1, dt * 0.8);
      }
      snackAngle += _snackSpin * dt * timeScale;
    }

    // The friend.
    friend.t += dt;
    if (sim.status == SimStatus.won) {
      overFor += dt;
      friend
        ..open = 0
        ..chew = overFor < 1.5 ? overFor : 0
        ..joy = overFor < 1.5 ? 0 : 1
        ..squash = math.max(0, 0.6 - overFor) * 0.6;
      if (overFor > 1.5 && overFor - dt <= 1.5) {
        audio.play(Sfx.cheer);
      }
      if (!_reported && overFor > 1.6) {
        _reported = true;
        onWin?.call(sim.starCount);
      }
    } else if (sim.status == SimStatus.lost) {
      overFor += dt;
      friend
        ..open = math.max(0, friend.open - dt * 4)
        ..sad = math.min(1, friend.sad + dt * 3);
      if (!_reported && overFor > 0.7) {
        _reported = true;
        onLose?.call();
      }
    } else {
      final mx = level.friend.x;
      final my = level.friend.y - 14;
      final dx = s.x - mx;
      final dy = s.y - my;
      friend.lookAt(dx, dy);
      final d = math.sqrt(dx * dx + dy * dy);
      final target = ((190 - d) / 130).clamp(0.0, 1.0);
      friend.open += (target - friend.open) * math.min(1, dt * 9);
      // Looks a little worried when the snack lies somewhere for long.
      friend.sad = sim.restingFor > 3 && d > 90
          ? math.min(0.6, friend.sad + dt)
          : math.max(0, friend.sad - dt * 2);
    }
  }

  void _handleEvents() {
    final st = style;
    for (final e in sim.events) {
      switch (e.kind) {
        case Ev.cut:
          audio.play(Sfx.snip);
          Haptics.light();
          particles.burst(
            e.x,
            e.y,
            colors: [st.vine, st.vineDark],
            bit: Bit.leaf,
            count: 8,
            speed: 90,
            up: 20,
            minSize: 3,
            maxSize: 5,
            grav: 160,
          );
        case Ev.pop:
          audio.play(Sfx.pop);
          Haptics.medium();
          final (c, l) =
              kBalloonColors[level.balloons[e.index].color %
                  kBalloonColors.length];
          particles
            ..burst(
              e.x,
              e.y,
              colors: [c, l],
              bit: Bit.confetti,
              count: 16,
              speed: 220,
              minSize: 4,
              maxSize: 7,
            )
            ..burst(
              e.x,
              e.y,
              colors: [Colors.white],
              bit: Bit.ring,
              count: 1,
              speed: 0,
              up: 0,
              minSize: 22,
              maxSize: 22,
              grav: 0,
              lifeSpan: 0.35,
            );
        case Ev.remove:
          audio.play(Sfx.poof);
          Haptics.light();
          particles
            ..burst(
              e.x,
              e.y,
              colors: const [Color(0xFFE3AA6B), Color(0xFFB0733C)],
              bit: Bit.chip,
              count: 12,
              speed: 150,
              minSize: 4,
              maxSize: 7,
            )
            ..burst(
              e.x,
              e.y,
              colors: [Colors.white.withValues(alpha: 0.8)],
              count: 8,
              speed: 70,
              up: 10,
              minSize: 5,
              maxSize: 9,
              grav: -40,
            );
        case Ev.puff:
          audio.play(Sfx.whoosh);
          Haptics.light();
          pufferPuff[e.index] = 1;
          final p = level.puffers[e.index];
          particles.burst(
            p.x + p.dx * 18,
            p.y + p.dy * 18,
            colors: [Colors.white.withValues(alpha: 0.95)],
            bit: Bit.gust,
            count: 9,
            speed: 380,
            up: 0,
            minSize: 5,
            maxSize: 8,
            grav: 0,
            spread: 0.7,
            direction: math.atan2(p.dy, p.dx),
            lifeSpan: 0.55,
          );
        case Ev.bounce:
          final v = (e.strength / 900).clamp(0.2, 1.0);
          audio.play(Sfx.thud, volume: v);
          snackSquash = math.max(snackSquash, v);
          particles.burst(
            e.x,
            e.y + 16,
            colors: [st.groundEdge.withValues(alpha: 0.8), Colors.white],
            count: 5,
            speed: 80,
            up: 20,
            minSize: 2,
            maxSize: 4,
          );
        case Ev.boing:
          audio.play(Sfx.boing);
          Haptics.light();
          if (e.index >= 0) mushroomSquash[e.index] = 1;
          snackSquash = 1;
          particles.burst(
            e.x,
            e.y + 10,
            colors: const [Color(0xFFFFF59D), Colors.white],
            bit: Bit.star,
            count: 6,
            speed: 120,
            minSize: 3,
            maxSize: 5,
            grav: 200,
          );
        case Ev.thud:
          final v = (e.strength / 900).clamp(0.2, 1.0);
          audio.play(Sfx.thud, volume: v);
          if (e.strength > 450 && !reduceMotion) shake = 3;
        case Ev.slam:
          audio.play(Sfx.clack);
          Haptics.medium();
          if (!reduceMotion) shake = 4;
        case Ev.star:
          final n = sim.starCount;
          audio.play(n <= 1 ? Sfx.star1 : (n == 2 ? Sfx.star2 : Sfx.star3));
          Haptics.selection();
          particles
            ..burst(
              e.x,
              e.y,
              colors: const [
                Color(0xFFFFE066),
                Color(0xFFFFB300),
                Colors.white,
              ],
              bit: Bit.star,
              count: 12,
              speed: 170,
              minSize: 3,
              maxSize: 6,
              grav: 150,
            )
            ..burst(
              e.x,
              e.y,
              colors: const [Color(0xFFFFF3A6)],
              bit: Bit.ring,
              count: 1,
              speed: 0,
              up: 0,
              minSize: 20,
              maxSize: 20,
              grav: 0,
              lifeSpan: 0.4,
            );
          onStar?.call(e.index);
        case Ev.bubble:
          audio.play(Sfx.bloop);
          Haptics.light();
        case Ev.burst:
          audio.play(Sfx.burst);
          Haptics.light();
          particles
            ..burst(
              e.x,
              e.y,
              colors: const [Color(0xFFB8F1FF), Colors.white],
              count: 12,
              speed: 160,
              minSize: 2,
              maxSize: 4,
            )
            ..burst(
              e.x,
              e.y,
              colors: [Colors.white],
              bit: Bit.ring,
              count: 1,
              speed: 0,
              up: 0,
              minSize: 26,
              maxSize: 26,
              grav: 0,
              lifeSpan: 0.3,
            );
        case Ev.eaten:
          audio.play(Sfx.munch);
          Haptics.success();
          final m = level.friend;
          particles
            ..burst(
              m.x,
              m.y,
              colors: const [
                Color(0xFFFFD08A),
                Color(0xFFE59A4B),
                Color(0xFFFFF1C9),
              ],
              bit: Bit.chip,
              count: 14,
              speed: 130,
              up: 80,
              minSize: 3,
              maxSize: 5,
              grav: 600,
            )
            ..burst(
              m.x,
              m.y - 40,
              colors: const [
                Color(0xFFFF6B9A),
                Color(0xFFFFD54F),
                Color(0xFF64B5F6),
                Color(0xFF81C784),
              ],
              bit: Bit.confetti,
              count: 26,
              speed: 260,
              up: 160,
              minSize: 4,
              maxSize: 7,
              grav: 420,
              lifeSpan: 1.4,
            )
            ..burst(
              m.x,
              m.y - 20,
              colors: const [Color(0xFFFF8FB1)],
              bit: Bit.star,
              count: 5,
              speed: 90,
              up: 120,
              minSize: 5,
              maxSize: 7,
              grav: -40,
              lifeSpan: 1.2,
            );
        case Ev.lost:
          audio.play(Sfx.oops);
      }
    }
    sim.events.clear();
  }

  // ------------------------------------------------------------------
  // Touch, in world units.

  void pointerDown(int pointer, double x, double y) {
    if (autoplay) return;
    interacted = true;
    _pointers[pointer] = (x: x, y: y, t: time, sx: x, sy: y);
    trail.add((x: x, y: y, t: time));
  }

  void pointerMove(int pointer, double x, double y) {
    final p = _pointers[pointer];
    if (p == null) return;
    if (sim.swipe(p.x, p.y, x, y) > 0) _handleEvents();
    _pointers[pointer] = (x: x, y: y, t: p.t, sx: p.sx, sy: p.sy);
    trail.add((x: x, y: y, t: time));
    if (trail.length > 24) trail.removeAt(0);
  }

  void pointerUp(int pointer, double x, double y) {
    final p = _pointers.remove(pointer);
    if (p == null) return;
    final dx = x - p.sx;
    final dy = y - p.sy;
    if (dx * dx + dy * dy < 16 * 16 && time - p.t < 0.6) {
      final acted = sim.tap(x, y);
      _handleEvents();
      if (acted == null) {
        // A little ripple: the tap was seen, nothing there to tap.
        particles.burst(
          x,
          y,
          colors: [Colors.white.withValues(alpha: 0.8)],
          bit: Bit.ring,
          count: 1,
          speed: 0,
          up: 0,
          minSize: 12,
          maxSize: 12,
          grav: 0,
          lifeSpan: 0.3,
        );
      }
    }
  }

  void pointerCancel(int pointer) => _pointers.remove(pointer);
}
