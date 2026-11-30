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
import 'parents.dart';
import 'sky.dart';

class MemoryPage extends ConsumerStatefulWidget {
  const MemoryPage({super.key, this.random});

  /// Injectable for deterministic tests.
  final math.Random? random;

  @override
  ConsumerState<MemoryPage> createState() => _MemoryPageState();
}

class _MemoryPageState extends ConsumerState<MemoryPage> {
  final _bursts = BurstController();
  late final math.Random _random = widget.random ?? math.Random();
  late int _level;
  List<String> _cards = const [];
  List<GlobalKey> _keys = const [];
  final Set<int> _faceUp = {};
  final Set<int> _matched = {};
  int? _first;
  bool _busy = false;
  int _mistakes = 0;

  @override
  void initState() {
    super.initState();
    final unlocked = ref.read(unlockedProvider);
    final maxPlayable = unlocked
        ? kMemoryLevels.length - 1
        : kFreeMemoryLevels - 1;
    _level = math.min(ref.read(progressProvider).memoryLevel, maxPlayable);
    _deal();
  }

  @override
  void dispose() {
    _bursts.dispose();
    super.dispose();
  }

  void _deal() {
    final level = kMemoryLevels[_level];
    final animals = ([...kMemoryAnimals]..shuffle(_random)).take(level.pairs);
    setState(() {
      _cards = [...animals, ...animals]..shuffle(_random);
      _keys = List.generate(_cards.length, (_) => GlobalKey());
      _faceUp.clear();
      _matched.clear();
      _first = null;
      _busy = false;
      _mistakes = 0;
    });
  }

  Offset? _centerOf(int i) {
    final box = _keys[i].currentContext?.findRenderObject() as RenderBox?;
    return box?.localToGlobal(box.size.center(Offset.zero));
  }

  void _tap(int i) {
    if (_busy || _faceUp.contains(i) || _matched.contains(i)) return;
    final audio = ref.read(gameAudioProvider);
    final l10n = AppLocalizations.of(context);
    final lang = ttsLanguageOf(context);
    audio.play(Sfx.flip);
    Haptics.selection();
    setState(() => _faceUp.add(i));
    final first = _first;
    if (first == null) {
      _first = i;
      audio.say(animalName(l10n, _cards[i]), lang);
      return;
    }
    _first = null;
    _busy = true;
    if (_cards[first] == _cards[i]) {
      Timer(const Duration(milliseconds: 380), () {
        if (!mounted) return;
        setState(() => _matched.addAll([first, i]));
        audio.play(Sfx.ding);
        audio.say(animalName(l10n, _cards[i]), lang);
        Haptics.medium();
        for (final c in [_centerOf(first), _centerOf(i)]) {
          if (c != null) _bursts.burst(c, art: 'sparkles', count: 14);
        }
        _busy = false;
        if (_matched.length == _cards.length) _finish();
      });
    } else {
      _mistakes++;
      Timer(const Duration(milliseconds: 950), () {
        if (!mounted) return;
        setState(() => _faceUp.removeAll([first, i]));
        _busy = false;
      });
    }
  }

  Future<void> _finish() async {
    final pairs = kMemoryLevels[_level].pairs;
    final stars = _mistakes <= pairs ~/ 2
        ? 3
        : _mistakes <= pairs
        ? 2
        : 1;
    final progress = ref.read(progressProvider.notifier);
    await progress.addStars(stars);
    final next = _level + 1;
    final hasNext = next < kMemoryLevels.length;
    final unlocked = ref.read(unlockedProvider);
    final nextLocked = hasNext && next >= kFreeMemoryLevels && !unlocked;
    if (hasNext && !nextLocked) await progress.reachMemoryLevel(next);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    await showCelebration(
      context,
      stars: stars,
      title: stars == 3 ? l10n.amazing : l10n.great,
      onAgain: _deal,
      nextLocked: nextLocked,
      onNext: !hasNext
          ? null
          : () {
              if (nextLocked) {
                openParents(context, ref);
                return;
              }
              _level = next;
              _deal();
            },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final level = kMemoryLevels[_level];
    return BurstLayer(
      controller: _bursts,
      child: GameScaffold(
        background: const SkyBackground(palette: SkyPalette.candy),
        title: l10n.level(_level + 1),
        child: Column(
          children: [
            const SizedBox(height: 6),
            ProgressDots(total: level.pairs, done: _matched.length ~/ 2),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                child: LayoutBuilder(
                  builder: (context, box) {
                    const gap = 12.0;
                    final byWidth =
                        (box.maxWidth - gap * (level.columns - 1)) /
                        level.columns;
                    final byHeight =
                        (box.maxHeight - gap * (level.rows - 1)) /
                        level.rows *
                        0.8;
                    final w = math.min(byWidth, byHeight).clamp(40.0, 170.0);
                    return Center(
                      child: Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        alignment: WrapAlignment.center,
                        children: [
                          for (var i = 0; i < _cards.length; i++)
                            SizedBox(
                                  key: _keys[i],
                                  width: w,
                                  height: w / 0.8,
                                  child: _MemoryCard(
                                    animal: _cards[i],
                                    faceUp:
                                        _faceUp.contains(i) ||
                                        _matched.contains(i),
                                    matched: _matched.contains(i),
                                    label: animalName(l10n, _cards[i]),
                                    onTap: () => _tap(i),
                                  ),
                                )
                                .animate(
                                  key: ValueKey(
                                    '${_level}_${_cards.length}_$i',
                                  ),
                                )
                                .scaleXY(
                                  begin: 0,
                                  delay: (i * 45).ms,
                                  duration: 500.ms,
                                  curve: Curves.elasticOut,
                                ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MemoryCard extends StatelessWidget {
  const _MemoryCard({
    required this.animal,
    required this.faceUp,
    required this.matched,
    required this.label,
    required this.onTap,
  });

  final String animal;
  final bool faceUp;
  final bool matched;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: faceUp ? label : null,
      child: GestureDetector(
        onTap: onTap,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: faceUp ? 1 : 0),
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeInOutBack,
          builder: (context, v, _) {
            final showFront = v >= 0.5;
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0015)
                ..rotateY(v * math.pi),
              child: showFront
                  ? Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()..rotateY(math.pi),
                      child: _front(context),
                    )
                  : _back(),
            );
          },
        ),
      ),
    );
  }

  Widget _back() => LayoutBuilder(
    builder: (context, box) => Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(box.maxWidth * 0.18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF8C5CFF), Color(0xFFE46CFF)],
        ),
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4A1F9C).withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(size: Size.infinite, painter: _DotsPainter()),
          Art('star', size: box.maxWidth * 0.5),
        ],
      ),
    ),
  );

  Widget _front(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final card = Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(box.maxWidth * 0.18),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFFFF), Color(0xFFFFF4D6)],
          ),
          border: Border.all(
            color: matched ? const Color(0xFF4CD964) : const Color(0xFFFFD54F),
            width: matched ? 6 : 4,
          ),
          boxShadow: [
            BoxShadow(
              color: (matched ? const Color(0xFF4CD964) : Colors.black)
                  .withValues(alpha: matched ? 0.45 : 0.15),
              blurRadius: matched ? 18 : 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Art(animal, size: math.min(box.maxWidth * 0.72, 128)),
      );
      return matched
          ? card
                .animate()
                .scaleXY(end: 1.08, duration: 180.ms, curve: Curves.easeOut)
                .then()
                .scaleXY(
                  end: 1 / 1.08,
                  duration: 260.ms,
                  curve: Curves.elasticOut,
                )
          : card;
    },
  );
}

class _DotsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.16);
    const step = 18.0;
    for (var y = step / 2; y < size.height; y += step) {
      for (
        var x = (y ~/ step).isEven ? step / 2 : step;
        x < size.width;
        x += step
      ) {
        canvas.drawCircle(Offset(x, y), 3, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) => false;
}
