// Level design helper (not part of the app): simulates levels headless.
//
//   dart run tool/levels.dart              # every level: solution + idle
//   dart run tool/levels.dart 1-3          # one level, with event log
//   dart run tool/levels.dart 1-3 --dump build/levels
//                                          # trajectories (one JSON per level)
//                                          # for tool/draw_levels.py
//   dart run tool/levels.dart 1-3 --try "cut 0 0.8; pop 1 2.0"
//                                          # try other moves
import 'dart:convert';
import 'dart:math' as math;
import 'dart:io';

import 'package:snack_app/game/level.dart';
import 'package:snack_app/game/levels.dart';
import 'package:snack_app/game/sim.dart';
import 'package:snack_app/physics/shapes.dart';
import 'package:snack_app/physics/world.dart';

void main(List<String> args) {
  final ids = args.where((a) => RegExp(r'^\d+-\d+$').hasMatch(a)).toSet();
  final dumpAt = args.indexOf('--dump');
  final tryAt = args.indexOf('--try');
  final custom = tryAt >= 0 ? _parseMoves(args[tryAt + 1]) : null;
  final scanAt = args.indexOf('--scan');
  if (scanAt >= 0) {
    // --scan <k>: vary the time of move k of the solution (or --try moves)
    // from 0 to 8 s and print what happens.
    final k = int.parse(args[scanAt + 1]);
    for (final e in allLevels()) {
      final id = levelId(e.world, e.index);
      if (!ids.contains(id)) continue;
      final base = custom ?? e.level.solution;
      final line = StringBuffer();
      for (var t = 0.0; t <= 8.0; t += 0.05) {
        final moves = [
          for (var i = 0; i < base.length; i++)
            i == k ? Move(t, base[i].act, base[i].index) : base[i],
        ]..sort((a, b) => a.t.compareTo(b.t));
        final sim = GameSim(e.level)..run(moves);
        final mark = sim.status == SimStatus.won ? '${sim.starCount}' : '.';
        line.write(mark);
        if (((t + 1e-9) * 20).round() % 20 == 19) line.write(' ');
      }
      stdout.writeln('$id move $k, 0.05 s steps (digit = won with n stars):');
      stdout.writeln(line);
    }
    return;
  }
  final gridAt = args.indexOf('--grid');
  if (gridAt >= 0) {
    // --grid <k1> <k2>: vary moves k1 (rows) and k2 (columns), 0–6 s.
    final k1 = int.parse(args[gridAt + 1]);
    final k2 = int.parse(args[gridAt + 2]);
    for (final e in allLevels()) {
      final id = levelId(e.world, e.index);
      if (!ids.contains(id)) continue;
      final base = custom ?? e.level.solution;
      stdout.writeln('$id rows: move $k1, columns: move $k2 (0.1 s steps)');
      for (var a = 0; a <= 60; a++) {
        final line = StringBuffer('${(a / 10).toStringAsFixed(1).padLeft(4)} ');
        for (var b = 0; b <= 60; b++) {
          final moves = [
            for (var i = 0; i < base.length; i++)
              i == k1
                  ? Move(a / 10, base[i].act, base[i].index)
                  : i == k2
                  ? Move(b / 10, base[i].act, base[i].index)
                  : base[i],
          ]..sort((x, y) => x.t.compareTo(y.t));
          final sim = GameSim(e.level)..run(moves);
          line.write(sim.status == SimStatus.won ? '${sim.starCount}' : '.');
          if (b % 10 == 9) line.write(' ');
        }
        stdout.writeln(line);
      }
    }
    return;
  }
  final starsAt = args.indexOf('--stars');
  if (starsAt >= 0) {
    // --stars: suggest three stars along the solution's path (between the
    // first move and the last 15 % before the mouth).
    for (final e in allLevels()) {
      final id = levelId(e.world, e.index);
      if (!ids.contains(id)) continue;
      final moves = custom ?? e.level.solution;
      final sim = GameSim(e.level);
      final pts = <List<double>>[];
      var next = 0;
      while (sim.step < 15 * kStepsPerSecond &&
          sim.status == SimStatus.playing) {
        while (next < moves.length &&
            (moves[next].t * kStepsPerSecond).round() <= sim.step) {
          sim.perform(moves[next]);
          next++;
        }
        sim.tick();
        if (sim.time >= moves.first.t) {
          pts.add([sim.snackBody.x, sim.snackBody.y]);
        }
      }
      var total = 0.0;
      final acc = <double>[0];
      for (var i = 1; i < pts.length; i++) {
        final dx = pts[i][0] - pts[i - 1][0];
        final dy = pts[i][1] - pts[i - 1][1];
        total += math.sqrt(dx * dx + dy * dy);
        acc.add(total);
      }
      final fr =
          args.length > starsAt + 1 &&
              RegExp(r'^[\d.,]+$').hasMatch(args[starsAt + 1])
          ? args[starsAt + 1].split(',').map(double.parse).toList()
          : [0.22, 0.48, 0.74];
      final out = <String>[];
      for (final f in fr) {
        final want = total * f;
        final i = acc.indexWhere((a) => a >= want);
        out.add('V(${pts[i][0].round()}, ${pts[i][1].round()})');
      }
      stdout.writeln('$id ${sim.status.name}: stars: [${out.join(', ')}],');
    }
    return;
  }
  var failures = 0;
  for (final e in allLevels()) {
    final id = levelId(e.world, e.index);
    if (ids.isNotEmpty && !ids.contains(id)) continue;
    final moves = custom ?? e.level.solution;
    // Bodies that start inside a block or the friend's perch are a
    // design mistake: report them.
    final check = GameSim(e.level, preroll: false);
    final hit = Hit();
    for (final i in [check.snack, ...check.stoneParticles]) {
      final p = check.world.particles[i];
      for (final sh in check.world.shapes) {
        if (sh.collide(p.x, p.y, p.radius, hit) && hit.depth > 2) {
          stdout.writeln(
            'WARN ${levelId(e.world, e.index)} body $i overlaps '
            '${sh.runtimeType} by ${hit.depth.toStringAsFixed(1)}',
          );
        }
      }
    }
    final sim = GameSim(e.level);
    final trace = <List<double>>[];
    final log = <String>[];
    _run(sim, moves, trace, log);
    final idle = GameSim(e.level)..run(const [], seconds: 15);
    final ok =
        sim.status == SimStatus.won &&
        sim.starCount >= e.level.solutionStars &&
        idle.status != SimStatus.won;
    if (!ok) failures++;
    stdout.writeln(
      '${ok ? 'ok  ' : 'FAIL'} $id ${sim.status.name.padRight(7)} '
      't=${sim.endedAt.toStringAsFixed(2)}s stars=${sim.starCount}/'
      '${e.level.solutionStars} idle=${idle.status.name}'
      '${idle.status == SimStatus.lost ? '@${idle.endedAt.toStringAsFixed(1)}' : ''}',
    );
    if (ids.isNotEmpty) {
      for (final l in log) {
        stdout.writeln('   $l');
      }
      final s = sim.snackBody;
      stdout.writeln(
        '   snack at (${s.x.toStringAsFixed(1)}, ${s.y.toStringAsFixed(1)})'
        ' v=(${s.vx.toStringAsFixed(0)}, ${s.vy.toStringAsFixed(0)})',
      );
      // The path every 0.1 s, to place stars on it.
      final path = StringBuffer('   path:');
      var last = '';
      for (var i = 0; i < trace.length; i += 4) {
        final at = '(${trace[i][1].round()},${trace[i][2].round()})';
        if (at == last) continue;
        last = at;
        path.write(' ${trace[i][0].toStringAsFixed(1)}:$at');
      }
      stdout.writeln(path);
    }
    if (dumpAt >= 0) {
      File('${args[dumpAt + 1]}/$id.json')
        ..createSync(recursive: true)
        ..writeAsStringSync(jsonEncode(_dump(e.level, sim, trace, id)));
    }
  }
  if (failures > 0) {
    stderr.writeln('$failures level(s) failing');
    exitCode = 1;
  }
}

List<Move> _parseMoves(String spec) => [
  for (final part in spec.split(';'))
    if (part.trim().isNotEmpty)
      () {
        final f = part.trim().split(RegExp(r'\s+'));
        return Move(
          double.parse(f[2]),
          Act.values.byName(f[0]),
          int.parse(f[1]),
        );
      }(),
]..sort((a, b) => a.t.compareTo(b.t));

void _run(
  GameSim sim,
  List<Move> moves,
  List<List<double>> trace,
  List<String> log,
) {
  var next = 0;
  final limit = 15 * kStepsPerSecond;
  while (sim.step < limit && sim.status == SimStatus.playing) {
    while (next < moves.length &&
        (moves[next].t * kStepsPerSecond).round() <= sim.step) {
      sim.perform(moves[next]);
      next++;
    }
    sim.tick();
    final s = sim.snackBody;
    if (sim.step % 3 == 0) {
      trace.add([
        sim.time,
        s.x,
        s.y,
        for (final i in sim.stoneParticles) ...[
          sim.world.particles[i].x,
          sim.world.particles[i].y,
        ],
      ]);
    }
    for (final e in sim.events) {
      if (e.kind == Ev.bounce && e.strength < 200) continue;
      log.add(
        '${sim.time.toStringAsFixed(2)}s ${e.kind.name}'
        '${e.index >= 0 ? '#${e.index}' : ''} at '
        '(${e.x.toStringAsFixed(0)}, ${e.y.toStringAsFixed(0)})'
        '${e.strength > 0 ? ' v=${e.strength.toStringAsFixed(0)}' : ''}',
      );
    }
    sim.events.clear();
  }
}

Map<String, Object?> _dump(
  LevelDef l,
  GameSim sim,
  List<List<double>> trace,
  String id,
) {
  List<double> box(Box b) {
    final out = <double>[];
    for (final (sx, sy) in [(-1, -1), (1, -1), (1, 1), (-1, 1)]) {
      final lx = sx * b.hw;
      final ly = sy * b.hh;
      out
        ..add(b.cx + lx * b.ux - ly * b.uy)
        ..add(b.cy + lx * b.uy + ly * b.ux);
    }
    return out;
  }

  final start = GameSim(l);
  return {
    'id': id,
    'status': sim.status.name,
    'starCount': sim.starCount,
    'blocks': [
      for (final b in start.blocks)
        {
          'poly': box(b.shape),
          'kind': b.def.kind.name,
          'removable': b.def.removable,
        },
      {'poly': box(start.perch), 'kind': 'perch', 'removable': false},
    ],
    'mushrooms': [
      for (final m in l.mushrooms) [m.x, m.y, m.r],
    ],
    'seesaws': [
      for (final lv in start.world.levers) [lv.mx, lv.my, lv.hw, lv.ux, lv.uy],
    ],
    'ropes': [
      for (final r in start.ropes)
        [
          for (final p in [...r.points, r.holder]) ...[
            start.world.particles[p].x,
            start.world.particles[p].y,
          ],
        ],
    ],
    'balloons': [
      for (final b in start.balloons)
        [
          start.world.particles[b.particle].x,
          start.world.particles[b.particle].y,
        ],
    ],
    'stones': [
      for (final s in l.stones) [s.x, s.y, s.r],
    ],
    'puffers': [
      for (final p in l.puffers) [p.x, p.y, p.dx, p.dy, p.range],
    ],
    'bubbles': [
      for (final b in l.bubbles) [b.x, b.y, b.r],
    ],
    'stars': [
      for (final s in l.stars) [s.x, s.y],
    ],
    'friend': [l.friend.x, l.friend.y],
    'start': [l.start.x, l.start.y],
    'trace': trace,
  };
}
