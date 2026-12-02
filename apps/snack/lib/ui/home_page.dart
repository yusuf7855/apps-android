import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../game/audio.dart';
import '../game/catalog.dart';
import '../game/level.dart';
import '../game/levels.dart';
import '../game/progress.dart';
import '../l10n/gen/app_localizations.dart';
import 'game/art_cache.dart';
import 'game/friend.dart';
import 'game/scenery.dart';
import 'kit.dart';
import 'parents.dart';

/// Title screen: the meadow, the hamster catching snacks that drop from the
/// sky (a little attract loop that shows the idea), the name and a big
/// play button.
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  void initState() {
    super.initState();
    // Decode the first world's art early, so level 1 opens instantly.
    ArtCache.instance.load([
      'glowing_star',
      'hand',
      for (final l in kWorlds.first.levels) l.snack.name,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final best = ref.watch(progressProvider).value ?? const <String, int>{};
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: SceneryView(theme: WorldTheme.meadow)),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: Row(
                    children: [
                      StarPill(
                        stars: totalStars(best),
                        label: l10n.totalStars(totalStars(best)),
                      ),
                      const Spacer(),
                      ArtButton(
                        art: 'gear',
                        label: l10n.parentsTitle,
                        size: 52,
                        onTap: () => openParents(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child:
                      KidText(
                        l10n.appTitle,
                        size: 60,
                        stroke: const Color(0xFF7A3B12),
                        maxLines: 1,
                      ).animate().scaleXY(
                        begin: 0.5,
                        duration: 800.ms,
                        curve: Curves.elasticOut,
                      ),
                ),
                const Expanded(child: _Catcher()),
                BubblyButton(
                      color: const Color(0xFF3CC46A),
                      radius: 40,
                      depth: 9,
                      semanticLabel: l10n.play,
                      sound: Sfx.pop,
                      padding: const EdgeInsets.fromLTRB(28, 12, 36, 12),
                      onTap: () => context.push('/map'),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 56,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: KidText(l10n.play, size: 40, maxLines: 1),
                          ),
                        ],
                      ),
                    )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .scaleXY(
                      end: 1.06,
                      duration: 900.ms,
                      curve: Curves.easeInOut,
                    ),
                const SizedBox(height: 34),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The hamster catching snacks that fall one after another.
class _Catcher extends StatefulWidget {
  const _Catcher();

  @override
  State<_Catcher> createState() => _CatcherState();
}

class _CatcherState extends State<_Catcher>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final _time = ValueNotifier<double>(0);
  final _pose = FriendPose();

  static const _snacks = [
    Snack.apple,
    Snack.strawberry,
    Snack.cookie,
    Snack.banana,
    Snack.donut,
    Snack.cherries,
  ];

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
    _time.value = t;
    // A 3.4 s cycle: the snack falls for 1.1 s, the friend munches.
    final phase = t % 3.4;
    _pose.t = t;
    if (phase < 1.1) {
      _pose
        ..open = (phase / 0.8).clamp(0.0, 1.0)
        ..chew = 0
        ..joy = 0;
      _pose.lookAt(0, -120 + phase * 100);
    } else if (phase < 2.4) {
      _pose
        ..open = 0
        ..chew = phase - 1.1
        ..joy = 0;
    } else {
      _pose
        ..chew = 0
        ..joy = 1;
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LayoutBuilder(
      builder: (context, box) {
        final r = math.min(box.maxWidth * 0.2, box.maxHeight * 0.2);
        return ValueListenableBuilder<double>(
          valueListenable: _time,
          builder: (context, t, _) {
            final cycle = (t / 3.4).floor();
            final phase = t % 3.4;
            final snack = _snacks[cycle % _snacks.length];
            final mouth = Offset(box.maxWidth / 2, box.maxHeight - r * 1.95);
            final fall = (phase / 1.1).clamp(0.0, 1.0);
            final y = -r + (mouth.dy + r) * fall * fall;
            return Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: _CatcherPainter(_pose, mouth, r)),
                ),
                if (phase < 1.1)
                  Positioned(
                    left: mouth.dx - r * 0.55,
                    top: y - r * 0.55,
                    child: Transform.rotate(
                      angle: phase * 3,
                      child: Art(snack.name, size: r * 1.1),
                    ),
                  ),
              ],
            );
          },
        );
      },
    ),
  );
}

class _CatcherPainter extends CustomPainter {
  _CatcherPainter(this.pose, this.mouth, this.r);

  final FriendPose pose;
  final Offset mouth;
  final double r;

  @override
  void paint(Canvas canvas, Size size) {
    paintFriend(canvas, mouth - Offset(0, r * 0.38), r, Species.hamster, pose);
  }

  @override
  bool shouldRepaint(_CatcherPainter old) => true;
}
