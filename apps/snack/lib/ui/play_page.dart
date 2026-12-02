import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../game/audio.dart';
import '../game/levels.dart';
import '../game/progress.dart';
import '../l10n/gen/app_localizations.dart';
import 'game/art_cache.dart';
import 'game/controller.dart';
import 'game/game_view.dart';
import 'kit.dart';
import 'parents.dart';

/// One level: the game canvas full screen, a small HUD (map, stars,
/// restart) and the munch celebration or a gentle "oops".
class PlayPage extends ConsumerStatefulWidget {
  const PlayPage({
    super.key,
    required this.world,
    required this.index,
    this.autoplay = false,
    this.skipTo = 0,
  });

  final int world;
  final int index;

  /// Plays the level's own solution (demo builds only).
  final bool autoplay;

  /// Starts this many seconds into the level (demo builds only).
  final double skipTo;

  @override
  ConsumerState<PlayPage> createState() => _PlayPageState();
}

enum _Overlay { none, won, lost }

class _PlayPageState extends ConsumerState<PlayPage> {
  GameController? _controller;
  GameController get _game => _controller!;
  final _stars = ValueNotifier<int>(0);
  final _stuck = ValueNotifier<bool>(false);
  final _overlay = ValueNotifier<_Overlay>(_Overlay.none);
  bool _ready = false;

  String get _id => levelId(widget.world, widget.index);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null) return;
    _controller =
        GameController(
            world: widget.world,
            index: widget.index,
            audio: ref.read(gameAudioProvider),
            autoplay: widget.autoplay,
            // "Reduce motion": no screen shake, no slow motion.
            reduceMotion: MediaQuery.disableAnimationsOf(context),
          )
          ..onStar = ((_) => _stars.value = _game.sim.starCount)
          ..onWin = _won
          ..onLose = () => _overlay.value = _Overlay.lost;
    _game.addListener(_watchStuck);
    if (widget.skipTo > 0) _game.fastForward(widget.skipTo);
    unawaited(
      ArtCache.instance.load(levelArt(_game.level)).then((_) {
        if (mounted) setState(() => _ready = true);
      }),
    );
  }

  void _watchStuck() {
    final stuck = !_game.sim.over && _game.sim.restingFor > 3;
    if (stuck != _stuck.value) _stuck.value = stuck;
  }

  Future<void> _won(int stars) async {
    await recordResult(ref.read(progressStoreProvider), _id, stars);
    if (mounted) _overlay.value = _Overlay.won;
  }

  void _restart() {
    _overlay.value = _Overlay.none;
    _stars.value = 0;
    _stuck.value = false;
    _game.restart();
  }

  void _toMap() => context.go('/map?world=${widget.world + 1}');

  Future<void> _next() async {
    final next = nextLevel(widget.world, widget.index);
    if (next == null) {
      _toMap();
      return;
    }
    final unlocked = ref.read(worldsUnlockedProvider);
    if (!worldOpen(next.world, unlocked: unlocked)) {
      await openParents(context);
      if (!mounted ||
          !worldOpen(next.world, unlocked: ref.read(worldsUnlockedProvider))) {
        return;
      }
    }
    if (mounted) {
      context.pushReplacement('/play/${levelId(next.world, next.index)}');
    }
  }

  @override
  void dispose() {
    _game.removeListener(_watchStuck);
    _game.dispose();
    _stars.dispose();
    _stuck.dispose();
    _overlay.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final media = MediaQuery.of(context);
    final top = media.padding.top + 70;
    return Scaffold(
      backgroundColor: const Color(0xFF8FD7FF),
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedOpacity(
              opacity: _ready ? 1 : 0,
              duration: const Duration(milliseconds: 250),
              child: GameView(
                controller: _game,
                topInset: top,
                bottomInset: media.padding.bottom,
                semanticLabel: l10n.levelN(widget.index + 1),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ArtButton(
                    art: 'house',
                    label: l10n.map,
                    onTap: _toMap,
                    size: 52,
                  ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ValueListenableBuilder<int>(
                        valueListenable: _stars,
                        builder: (context, n, _) => _StarSlots(stars: n),
                      ),
                    ),
                  ),
                  ValueListenableBuilder<bool>(
                    valueListenable: _stuck,
                    builder: (context, stuck, child) => stuck
                        ? child!
                              .animate(onPlay: (c) => c.repeat(reverse: true))
                              .scaleXY(end: 1.15, duration: 450.ms)
                        : child!,
                    child: RoundIconButton(
                      icon: Icons.replay_rounded,
                      label: l10n.tryAgain,
                      color: const Color(0xFF42A5F5),
                      size: 52,
                      onTap: _restart,
                    ),
                  ),
                ],
              ),
            ),
          ),
          ValueListenableBuilder<_Overlay>(
            valueListenable: _overlay,
            builder: (context, overlay, _) => switch (overlay) {
              _Overlay.none => const SizedBox.shrink(),
              _Overlay.lost => _Oops(onRetry: _restart),
              _Overlay.won => _Celebration(
                stars: _game.sim.starCount,
                nextLocked: _nextLocked(),
                hasNext: nextLevel(widget.world, widget.index) != null,
                onAgain: _restart,
                onMap: _toMap,
                onNext: _next,
              ),
            },
          ),
        ],
      ),
    );
  }

  bool _nextLocked() {
    final next = nextLevel(widget.world, widget.index);
    if (next == null) return false;
    return !worldOpen(next.world, unlocked: ref.read(worldsUnlockedProvider));
  }
}

/// Three star slots at the top; a slot fills with a pop as a star is caught.
class _StarSlots extends StatelessWidget {
  const _StarSlots({required this.stars});

  final int stars;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: l10n.starsOf(stars),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: i < stars
                    ? const Art('glowing_star', size: 38)
                          .animate(key: ValueKey('star$i'))
                          .scaleXY(
                            begin: 1.8,
                            end: 1,
                            duration: 450.ms,
                            curve: Curves.elasticOut,
                          )
                    : Opacity(
                        opacity: 0.3,
                        child: ColorFiltered(
                          colorFilter: const ColorFilter.mode(
                            Color(0xFF6E6A86),
                            BlendMode.srcIn,
                          ),
                          child: const Art('glowing_star', size: 34),
                        ),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A gentle miss: a small card, one big retry button, no penalty.
class _Oops extends StatelessWidget {
  const _Oops({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Positioned.fill(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onRetry,
        child: Container(
          color: const Color(0xFF2A1B5C).withValues(alpha: 0.18),
          alignment: Alignment.center,
          child:
              Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      KidText(l10n.oops, size: 48),
                      const SizedBox(height: 16),
                      RoundIconButton(
                        icon: Icons.replay_rounded,
                        label: l10n.tryAgain,
                        color: const Color(0xFFFF9F1C),
                        size: 96,
                        onTap: onRetry,
                      ),
                    ],
                  )
                  .animate()
                  .fadeIn(duration: 200.ms)
                  .scaleXY(
                    begin: 0.7,
                    duration: 450.ms,
                    curve: Curves.elasticOut,
                  ),
        ),
      ),
    );
  }
}

/// The win card: a title by stars, the stars popping in one by one, then
/// again / map / next.
class _Celebration extends ConsumerStatefulWidget {
  const _Celebration({
    required this.stars,
    required this.nextLocked,
    required this.hasNext,
    required this.onAgain,
    required this.onMap,
    required this.onNext,
  });

  final int stars;
  final bool nextLocked;
  final bool hasNext;
  final VoidCallback onAgain;
  final VoidCallback onMap;
  final VoidCallback onNext;

  @override
  ConsumerState<_Celebration> createState() => _CelebrationState();
}

class _CelebrationState extends ConsumerState<_Celebration> {
  final _confetti = ConfettiController();
  final _timers = <Timer>[];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _confetti.burst();
    });
    final audio = ref.read(gameAudioProvider);
    for (var i = 0; i < widget.stars; i++) {
      _timers.add(
        Timer(Duration(milliseconds: 450 + i * 260), () {
          if (mounted) {
            audio.play(const [Sfx.star1, Sfx.star2, Sfx.star3][i]);
          }
        }),
      );
    }
  }

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = switch (widget.stars) {
      3 => l10n.win3,
      2 => l10n.win2,
      _ => l10n.win1,
    };
    return Positioned.fill(
      child: ConfettiOverlay(
        controller: _confetti,
        child: Container(
          color: const Color(0xFF2A1B5C).withValues(alpha: 0.3),
          alignment: Alignment.center,
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child:
                Container(
                      constraints: const BoxConstraints(maxWidth: 360),
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFFFFFDF5), Color(0xFFFFF1C9)],
                        ),
                        borderRadius: BorderRadius.circular(36),
                        border: Border.all(
                          color: const Color(0xFFFFC94A),
                          width: 6,
                        ),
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
                          KidText(title, size: 44, maxLines: 1),
                          const SizedBox(height: 12),
                          Semantics(
                            label: l10n.starsOf(widget.stars),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (var i = 0; i < 3; i++)
                                    Padding(
                                      padding: EdgeInsets.only(
                                        left: 6,
                                        right: 6,
                                        bottom: i == 1 ? 16 : 0,
                                      ),
                                      child:
                                          Opacity(
                                                opacity: i < widget.stars
                                                    ? 1
                                                    : 0.22,
                                                child: Art(
                                                  'glowing_star',
                                                  size: i == 1 ? 76 : 60,
                                                ),
                                              )
                                              .animate(
                                                delay: (450 + i * 260).ms,
                                              )
                                              .scaleXY(
                                                begin: 0,
                                                end: 1,
                                                duration: 520.ms,
                                                curve: Curves.elasticOut,
                                              ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 14,
                            runSpacing: 12,
                            children: [
                              RoundIconButton(
                                icon: Icons.replay_rounded,
                                label: l10n.again,
                                color: const Color(0xFF42A5F5),
                                size: 64,
                                onTap: widget.onAgain,
                              ),
                              RoundIconButton(
                                icon: Icons.grid_view_rounded,
                                label: l10n.map,
                                color: const Color(0xFFB07CFF),
                                size: 64,
                                onTap: widget.onMap,
                              ),
                              if (widget.hasNext)
                                _NextButton(
                                  locked: widget.nextLocked,
                                  onTap: widget.onNext,
                                ),
                            ],
                          ),
                        ],
                      ),
                    )
                    .animate()
                    .fadeIn(duration: 200.ms)
                    .scaleXY(
                      begin: 0.6,
                      duration: 600.ms,
                      curve: Curves.elasticOut,
                    ),
          ),
        ),
      ),
    );
  }
}

class _NextButton extends StatelessWidget {
  const _NextButton({required this.locked, required this.onTap});

  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BubblyButton(
          color: locked ? const Color(0xFFB0A8C8) : const Color(0xFF4CC36B),
          radius: 64,
          depth: 5,
          semanticLabel: locked ? l10n.askGrownUp : l10n.next,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          onTap: onTap,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (locked) ...[
                const Art('lock', size: 32),
                const SizedBox(width: 4),
              ],
              const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white,
                size: 40,
              ),
            ],
          ),
        )
        .animate(onPlay: (c) => c.repeat(reverse: true), delay: 1200.ms)
        .scaleXY(end: 1.08, duration: 600.ms, curve: Curves.easeInOut);
  }
}
