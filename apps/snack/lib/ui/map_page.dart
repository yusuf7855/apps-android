import 'dart:math' as math;

import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../game/audio.dart';
import '../game/catalog.dart';
import '../game/levels.dart';
import '../game/progress.dart';
import '../l10n/gen/app_localizations.dart';
import 'game/friend.dart';
import 'game/scenery.dart';
import 'kit.dart';
import 'parents.dart';

String worldName(AppLocalizations l10n, int world) =>
    switch (kWorlds[world].theme) {
      WorldTheme.meadow => l10n.worldMeadow,
      WorldTheme.clouds => l10n.worldClouds,
      WorldTheme.beach => l10n.worldBeach,
    };

/// Level select: one page per world (swipe or tap the world badges), each a
/// winding path of twelve snack badges with their stars, the next level
/// bouncing, the world's friend waiting at the end.
class MapPage extends ConsumerStatefulWidget {
  const MapPage({super.key, this.world});

  /// World to open on (0-based); null = where the player is.
  final int? world;

  @override
  ConsumerState<MapPage> createState() => _MapPageState();
}

class _MapPageState extends ConsumerState<MapPage> {
  PageController? _pages;
  int _world = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_pages != null) return;
    final best = ref.read(progressProvider).value ?? const {};
    _world =
        widget.world ??
        currentWorld(best, unlocked: ref.read(worldsUnlockedProvider));
    _pages = PageController(initialPage: _world);
  }

  @override
  void didUpdateWidget(MapPage old) {
    super.didUpdateWidget(old);
    // Same page, new ?world= (e.g. back from a level of another world).
    final w = widget.world;
    if (w != null && w != old.world && _pages!.hasClients) {
      _pages!.jumpToPage(w);
      _world = w;
    }
  }

  @override
  void dispose() {
    _pages?.dispose();
    super.dispose();
  }

  void _goTo(int world) {
    ref.read(gameAudioProvider).play(Sfx.tap);
    _pages!.animateToPage(
      world,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final best = ref.watch(progressProvider).value ?? const <String, int>{};
    final unlocked = ref.watch(worldsUnlockedProvider);
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              child: SceneryView(
                key: ValueKey(_world),
                theme: kWorlds[_world].theme,
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: Row(
                    children: [
                      ArtButton(
                        art: 'house',
                        label: l10n.back,
                        size: 52,
                        onTap: () => context.go('/'),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: KidText(
                          worldName(l10n, _world),
                          size: 30,
                          maxLines: 1,
                        ),
                      ),
                      const SizedBox(width: 8),
                      StarPill(
                        stars: totalStars(best),
                        label: l10n.totalStars(totalStars(best)),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pages,
                    itemCount: kWorlds.length,
                    onPageChanged: (w) => setState(() => _world = w),
                    itemBuilder: (context, w) =>
                        _WorldPage(world: w, best: best, unlocked: unlocked),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 10, top: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var w = 0; w < kWorlds.length; w++)
                        _WorldBadge(
                          world: w,
                          selected: w == _world,
                          locked: !worldOpen(w, unlocked: unlocked),
                          label: worldName(l10n, w),
                          onTap: () => _goTo(w),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WorldBadge extends StatelessWidget {
  const _WorldBadge({
    required this.world,
    required this.selected,
    required this.locked,
    required this.label,
    required this.onTap,
  });

  final int world;
  final bool selected;
  final bool locked;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = styleOf(world);
    final size = selected ? 66.0 : 52.0;
    return Semantics(
      button: true,
      selected: selected,
      excludeSemantics: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutBack,
          width: size,
          height: size,
          margin: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            border: Border.all(
              color: selected ? style.accent : Colors.white,
              width: 4,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Art(style.badge, size: size * 0.62),
              if (locked)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Art('lock', size: size * 0.38),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Twelve levels on a snaking path: four rows of three.
class _WorldPage extends ConsumerWidget {
  const _WorldPage({
    required this.world,
    required this.best,
    required this.unlocked,
  });

  final int world;
  final Map<String, int> best;
  final bool unlocked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final levels = kWorlds[world].levels;
    final open = worldOpen(world, unlocked: unlocked);
    final current = currentLevel(best, world);
    final style = styleOf(world);
    return LayoutBuilder(
      builder: (context, box) {
        final w = math.min(box.maxWidth, 460.0);
        final h = box.maxHeight;
        const cols = 3;
        final node = math.min(80.0, math.min(w / 4.2, h / 6.2));
        final left = (box.maxWidth - w) / 2;
        Offset pos(int i) {
          final row = i ~/ cols;
          var col = i % cols;
          if (row.isOdd) col = cols - 1 - col;
          final x = left + w * (0.2 + 0.3 * col);
          final y = h * (0.1 + 0.2 * row);
          return Offset(x, y);
        }

        final points = [for (var i = 0; i < levels.length; i++) pos(i)];
        // The path ends at the world's friend, waiting below the last row.
        final friendAt = Offset(box.maxWidth / 2, h * 0.87);
        final friendSize = math.min(node * 1.15, h * 0.2);
        return Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _PathPainter([...points, friendAt], style.accent),
              ),
            ),
            for (var i = 0; i < levels.length; i++)
              Positioned(
                left: points[i].dx - node / 2,
                top: points[i].dy - node / 2,
                child: _LevelNode(
                  world: world,
                  index: i,
                  size: node,
                  stars: best[levelId(world, i)],
                  open: levelOpen(best, world, i, unlocked: unlocked),
                  current:
                      open &&
                      i == current &&
                      !best.containsKey(levelId(world, i)),
                  label: l10n.levelN(i + 1),
                ),
              ),
            Positioned(
              left: friendAt.dx - friendSize / 2,
              top: friendAt.dy - friendSize * 0.62,
              child: FriendView(
                species: style.species,
                size: friendSize,
                hungry: true,
              ),
            ),
            if (!open) Positioned.fill(child: _LockedWorld(world: world)),
          ],
        );
      },
    );
  }
}

class _PathPainter extends CustomPainter {
  _PathPainter(this.points, this.color);

  final List<Offset> points;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final a = points[i - 1];
      final b = points[i];
      if ((a.dy - b.dy).abs() < 1) {
        path.lineTo(b.dx, b.dy);
      } else {
        // Round the turn at the end of a row.
        final side = a.dx > size.width / 2 ? 1.0 : -1.0;
        final bulge = 46 * side;
        path.cubicTo(a.dx + bulge, a.dy, b.dx + bulge, b.dy, b.dx, b.dy);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 22
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.55),
    );
    // Dotted footsteps.
    final dots = Paint()..color = color.withValues(alpha: 0.75);
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 18) {
        final t = metric.getTangentForOffset(d);
        if (t != null) canvas.drawCircle(t.position, 3.2, dots);
      }
    }
  }

  @override
  bool shouldRepaint(_PathPainter old) =>
      old.points != points || old.color != color;
}

class _LevelNode extends ConsumerWidget {
  const _LevelNode({
    required this.world,
    required this.index,
    required this.size,
    required this.stars,
    required this.open,
    required this.current,
    required this.label,
  });

  final int world;
  final int index;
  final double size;
  final int? stars;
  final bool open;
  final bool current;
  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = styleOf(world);
    final level = kWorlds[world].levels[index];
    final done = stars != null;
    final l10n = AppLocalizations.of(context);
    Widget badge = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: open
            ? RadialGradient(
                center: const Alignment(-0.3, -0.4),
                colors: [
                  Color.lerp(style.accent, Colors.white, 0.45)!,
                  style.accent,
                ],
              )
            : const RadialGradient(
                colors: [Color(0xFFE7E3F0), Color(0xFFB9B3CC)],
              ),
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          if (open)
            Art(level.snack.name, size: size * 0.62)
          else
            Art('lock', size: size * 0.5),
          Positioned(
            top: -6,
            left: -6,
            child: Container(
              width: size * 0.4,
              height: size * 0.4,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: style.accent, width: 2.5),
              ),
              child: FittedBox(
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      fontFamily: kKidsFont,
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                      color: kInk,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -size * 0.22,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var s = 0; s < 3; s++)
                  Opacity(
                    opacity: done && s < stars! ? 1 : (done ? 0.3 : 0),
                    child: Art(
                      'glowing_star',
                      size: size * (s == 1 ? 0.34 : 0.28),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    if (current) {
      badge = badge
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .scaleXY(end: 1.1, duration: 700.ms, curve: Curves.easeInOut);
    }
    return Semantics(
      button: true,
      enabled: open,
      excludeSemantics: true,
      label: done
          ? '$label, ${l10n.starsOf(stars!)}'
          : (open ? label : '$label, ${l10n.locked}'),
      child: GestureDetector(
        onTap: () async {
          if (!open) {
            ref.read(gameAudioProvider).play(Sfx.oops, volume: 0.5);
            if (!worldOpen(world, unlocked: ref.read(worldsUnlockedProvider))) {
              await openParents(context);
            }
            return;
          }
          ref.read(gameAudioProvider).play(Sfx.tap);
          await context.push('/play/${levelId(world, index)}');
        },
        child: badge,
      ),
    );
  }
}

/// Worlds after the first: a friendly lock and a grown-up button.
class _LockedWorld extends ConsumerWidget {
  const _LockedWorld({required this.world});

  final int world;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Container(
      color: Colors.white.withValues(alpha: 0.35),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 320),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FriendView(species: styleOf(world).species, size: 84),
                const Art('lock', size: 52)
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .rotate(begin: -0.04, end: 0.04, duration: 900.ms),
              ],
            ),
            const SizedBox(height: 12),
            BubblyButton(
              color: styleOf(world).accent,
              semanticLabel: l10n.askGrownUp,
              onTap: () => openParents(context),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Art('gift', size: 34),
                  const SizedBox(width: 8),
                  Flexible(
                    child: KidText(l10n.askGrownUp, size: 22, maxLines: 1),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
