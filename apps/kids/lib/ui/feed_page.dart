import 'dart:async';
import 'dart:math' as math;

import 'package:app_core/app_core.dart';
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

enum _Mood { idle, happy, no }

/// Feed the Animals: drag (or tap) the food each animal likes.
class FeedPage extends ConsumerStatefulWidget {
  const FeedPage({super.key, this.random});

  final math.Random? random;

  @override
  ConsumerState<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends ConsumerState<FeedPage> {
  static const perRound = 5;

  late final math.Random _random = widget.random ?? math.Random();
  final _bursts = BurstController();
  final _stageKey = GlobalKey();
  List<FeedPair> _queue = const [];
  List<String> _options = const [];
  int _index = 0;
  _Mood _mood = _Mood.idle;
  int _moodTick = 0;
  bool _busy = false;

  FeedPair get _current => _queue[_index];

  @override
  void initState() {
    super.initState();
    _newGame();
  }

  @override
  void dispose() {
    _bursts.dispose();
    super.dispose();
  }

  void _newGame() {
    final pool = ref.read(unlockedProvider)
        ? kFeedPairs
        : kFeedPairs.take(kFreeFeedPairs).toList();
    _queue = ([
      ...pool,
    ]..shuffle(_random)).take(math.min(perRound, pool.length)).toList();
    _index = 0;
    _prepare();
  }

  void _prepare() {
    final others = kFeedPairs.where((p) => p != _current).toList()
      ..shuffle(_random);
    setState(() {
      _options = [_current.food, others[0].food, others[1].food]
        ..shuffle(_random);
      _mood = _Mood.idle;
      _busy = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _announce());
  }

  void _announce() {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    ref
        .read(gameAudioProvider)
        .say(
          l10n.feedPrompt(animalName(l10n, _current.animal)),
          ttsLanguageOf(context),
        );
  }

  void _feed(String food) {
    if (_busy) return;
    final audio = ref.read(gameAudioProvider);
    final l10n = AppLocalizations.of(context);
    final lang = ttsLanguageOf(context);
    if (food != _current.food) {
      audio.play(Sfx.wrong);
      audio.say(l10n.notThat, lang);
      Haptics.light();
      setState(() {
        _mood = _Mood.no;
        _moodTick++;
      });
      return;
    }
    _busy = true;
    audio.play(Sfx.yum);
    audio.say(l10n.yum, lang);
    Haptics.medium();
    final box = _stageKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null) {
      _bursts.burst(
        box.localToGlobal(box.size.center(Offset.zero)),
        art: 'heart',
        colors: const [Color(0xFFFF6B9A), Color(0xFFFFD54F), Colors.white],
        count: 16,
      );
    }
    setState(() {
      _mood = _Mood.happy;
      _moodTick++;
    });
    Timer(const Duration(milliseconds: 1500), () async {
      if (!mounted) return;
      if (_index + 1 < _queue.length) {
        _index++;
        _prepare();
        return;
      }
      await ref.read(progressProvider.notifier).addStars(3);
      if (!mounted) return;
      await showCelebration(
        context,
        stars: 3,
        title: l10n.great,
        onAgain: () => setState(_newGame),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final animal = _current.animal;
    return BurstLayer(
      controller: _bursts,
      child: GameScaffold(
        background: const SkyBackground(palette: SkyPalette.meadow),
        title: l10n.gameFeed,
        child: Column(
          children: [
            const SizedBox(height: 4),
            ProgressDots(
              total: _queue.length,
              done: _index + (_mood == _Mood.happy ? 1 : 0),
            ),
            const SizedBox(height: 10),
            GestureDetector(
                  onTap: _announce,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: KidText(
                      l10n.feedPrompt(animalName(l10n, animal)),
                      size: 32,
                      stroke: const Color(0xFF1E7D4F),
                    ),
                  ),
                )
                .animate(key: ValueKey('p$_index'))
                .fadeIn()
                .slideY(begin: -0.3, curve: Curves.easeOutBack),
            Expanded(
              child: Center(
                child: DragTarget<String>(
                  onAcceptWithDetails: (d) => _feed(d.data),
                  builder: (context, candidates, _) => AnimatedScale(
                    scale: candidates.isNotEmpty ? 1.08 : 1,
                    duration: const Duration(milliseconds: 160),
                    child: _Stage(
                      key: _stageKey,
                      animal: animal,
                      mood: _mood,
                      moodTick: _moodTick,
                      glowing: candidates.isNotEmpty,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 86),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(34),
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (var i = 0; i < _options.length; i++)
                      _FoodTile(
                        key: ValueKey('$_index-${_options[i]}'),
                        food: _options[i],
                        onTap: () => _feed(_options[i]),
                      ).animate().scaleXY(
                        begin: 0,
                        delay: (150 + i * 90).ms,
                        duration: 500.ms,
                        curve: Curves.elasticOut,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stage extends StatelessWidget {
  const _Stage({
    super.key,
    required this.animal,
    required this.mood,
    required this.moodTick,
    required this.glowing,
  });

  final String animal;
  final _Mood mood;
  final int moodTick;
  final bool glowing;

  @override
  Widget build(BuildContext context) {
    Widget creature = Art(animal, size: 128)
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .scaleXY(
          begin: 1,
          end: 1.04,
          duration: 1100.ms,
          curve: Curves.easeInOut,
        );
    creature = switch (mood) {
      _Mood.happy =>
        creature
            .animate(key: ValueKey('h$moodTick'))
            .moveY(begin: 0, end: -36, duration: 220.ms, curve: Curves.easeOut)
            .then()
            .moveY(
              begin: 0,
              end: 36,
              duration: 420.ms,
              curve: Curves.bounceOut,
            ),
      _Mood.no =>
        creature
            .animate(key: ValueKey('n$moodTick'))
            .shake(hz: 5, rotation: 0.12, duration: 600.ms),
      _Mood.idle => creature,
    };
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 450),
      transitionBuilder: (child, anim) => ScaleTransition(
        scale: CurvedAnimation(parent: anim, curve: Curves.elasticOut),
        child: child,
      ),
      child: Container(
        key: ValueKey(animal),
        width: 210,
        height: 210,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const RadialGradient(
            colors: [Color(0xFFFFFFFF), Color(0xFFFFF1BF)],
          ),
          border: Border.all(color: Colors.white, width: 7),
          boxShadow: [
            BoxShadow(
              color:
                  (glowing ? const Color(0xFFFFD54F) : const Color(0xFF1E7D4F))
                      .withValues(alpha: glowing ? 0.8 : 0.25),
              blurRadius: glowing ? 40 : 24,
              spreadRadius: glowing ? 6 : 0,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: creature,
      ),
    );
  }
}

class _FoodTile extends StatelessWidget {
  const _FoodTile({super.key, required this.food, required this.onTap});

  final String food;
  final VoidCallback onTap;

  Widget _tile({double opacity = 1}) => Opacity(
    opacity: opacity,
    child: Container(
      width: 92,
      height: 92,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFFFD54F), width: 4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 8,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Art(food, size: 70),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: food,
      child: Draggable<String>(
        data: food,
        onDragStarted: Haptics.selection,
        feedback: Material(
          type: MaterialType.transparency,
          child: Transform.scale(
            scale: 1.25,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 18,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Art(food, size: 96),
            ),
          ),
        ),
        childWhenDragging: _tile(opacity: 0.35),
        child: GestureDetector(onTap: onTap, child: _tile()),
      ),
    );
  }
}
