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

/// Let's Count: count the things (tap each one to count along) and pick
/// the right number.
class CountPage extends ConsumerStatefulWidget {
  const CountPage({super.key, this.random});

  final math.Random? random;

  @override
  ConsumerState<CountPage> createState() => _CountPageState();
}

class _CountPageState extends ConsumerState<CountPage> {
  static const rounds = 5;

  late final math.Random _random = widget.random ?? math.Random();
  final _bursts = BurstController();
  late List<GlobalKey> _answerKeys;
  int _round = 0;
  int _count = 1;
  String _item = 'apple';
  List<int> _answers = const [];
  final List<int> _tapOrder = [];
  int? _wrong;
  int _wrongTick = 0;
  bool _busy = false;

  int get _max => ref.read(unlockedProvider) ? kFullCountMax : kFreeCountMax;

  @override
  void initState() {
    super.initState();
    _next(first: true);
  }

  @override
  void dispose() {
    _bursts.dispose();
    super.dispose();
  }

  void _next({bool first = false}) {
    final previous = _count;
    var n = 1 + _random.nextInt(_max);
    if (!first && n == previous) n = n % _max + 1;
    final options = <int>{n};
    while (options.length < 3) {
      final d = n + (_random.nextBool() ? 1 : -1) * (1 + _random.nextInt(2));
      if (d >= 1 && d <= _max) options.add(d);
      if (_max < 3) break;
    }
    setState(() {
      _count = n;
      _item = kCountItems[_random.nextInt(kCountItems.length)];
      _answers = options.toList()..shuffle(_random);
      _answerKeys = List.generate(_answers.length, (_) => GlobalKey());
      _tapOrder.clear();
      _wrong = null;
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
          l10n.countPrompt(countItemName(l10n, _item)),
          ttsLanguageOf(context),
        );
  }

  /// Counting along: each tapped item gets the next number.
  void _tapItem(int i) {
    if (_tapOrder.contains(i)) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _tapOrder.add(i));
    final audio = ref.read(gameAudioProvider);
    audio.play(Sfx.tap);
    audio.say(numberWord(l10n, _tapOrder.length), ttsLanguageOf(context));
    Haptics.selection();
  }

  void _answer(int index) {
    if (_busy) return;
    final value = _answers[index];
    final l10n = AppLocalizations.of(context);
    final audio = ref.read(gameAudioProvider);
    final lang = ttsLanguageOf(context);
    if (value != _count) {
      audio.play(Sfx.wrong);
      audio.say(l10n.countAgain, lang);
      setState(() {
        _wrong = index;
        _wrongTick++;
        _tapOrder.clear();
      });
      return;
    }
    _busy = true;
    audio.play(Sfx.ding);
    final word = numberWord(l10n, value);
    audio.say('${word[0].toUpperCase()}${word.substring(1)}!', lang);
    Haptics.medium();
    final box =
        _answerKeys[index].currentContext?.findRenderObject() as RenderBox?;
    if (box != null) {
      _bursts.burst(
        box.localToGlobal(box.size.center(Offset.zero)),
        art: 'star',
      );
    }
    setState(() {
      _tapOrder
        ..clear()
        ..addAll(List.generate(_count, (i) => i));
    });
    Timer(const Duration(milliseconds: 1500), () async {
      if (!mounted) return;
      if (_round + 1 < rounds) {
        _round++;
        _next();
        return;
      }
      await ref.read(progressProvider.notifier).addStars(3);
      if (!mounted) return;
      await showCelebration(
        context,
        stars: 3,
        title: l10n.amazing,
        onAgain: () {
          _round = 0;
          _next();
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BurstLayer(
      controller: _bursts,
      child: GameScaffold(
        background: const SkyBackground(palette: SkyPalette.day),
        title: l10n.gameCount,
        child: Column(
          children: [
            const SizedBox(height: 4),
            ProgressDots(total: rounds, done: _round + (_busy ? 1 : 0)),
            const SizedBox(height: 8),
            GestureDetector(
                  onTap: _announce,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: KidText(
                      l10n.countPrompt(countItemName(l10n, _item)),
                      size: 30,
                      stroke: const Color(0xFF1565C0),
                    ),
                  ),
                )
                .animate(key: ValueKey('q$_round'))
                .fadeIn()
                .slideY(begin: -0.3, curve: Curves.easeOutBack),
            Text(
              l10n.countHint,
              style: const TextStyle(
                fontFamily: kKidsFont,
                fontWeight: FontWeight.w700,
                fontSize: 17,
                color: kInk,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
                child: _Mat(
                  key: ValueKey('mat$_round'),
                  count: _count,
                  item: _item,
                  tapOrder: _tapOrder,
                  onTap: _tapItem,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (var i = 0; i < _answers.length; i++)
                    Builder(
                      builder: (context) {
                        Widget button = BubblyButton(
                          key: _answerKeys[i],
                          color: const [
                            Color(0xFFFF7043),
                            Color(0xFF42A5F5),
                            Color(0xFFAB47BC),
                          ][i % 3],
                          radius: 60,
                          semanticLabel: numberWord(l10n, _answers[i]),
                          sound: null,
                          padding: const EdgeInsets.all(4),
                          onTap: () => _answer(i),
                          child: SizedBox.square(
                            dimension: 76,
                            child: Center(
                              child: KidText('${_answers[i]}', size: 46),
                            ),
                          ),
                        );
                        if (_wrong == i) {
                          button = button
                              .animate(key: ValueKey('w$_wrongTick'))
                              .shake(hz: 6, duration: 500.ms);
                        }
                        return button
                            .animate(key: ValueKey('a$_round$i'))
                            .scaleXY(
                              begin: 0,
                              delay: (300 + i * 100).ms,
                              duration: 550.ms,
                              curve: Curves.elasticOut,
                            );
                      },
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

/// Soft play mat with the items laid out in tidy rows of up to five.
class _Mat extends StatelessWidget {
  const _Mat({
    super.key,
    required this.count,
    required this.item,
    required this.tapOrder,
    required this.onTap,
  });

  final int count;
  final String item;
  final List<int> tapOrder;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(36),
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1565C0).withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final perRow = count <= 3 ? count : (count <= 6 ? 3 : 5);
          final rows = (count / perRow).ceil();
          final size = math
              .min(
                (box.maxWidth - 40) / perRow - 10,
                (box.maxHeight - 40) / rows - 14,
              )
              .clamp(40.0, 110.0);
          return Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 14,
              children: [
                for (var i = 0; i < count; i++)
                  GestureDetector(
                        onTap: () => onTap(i),
                        child: SizedBox.square(
                          dimension: size,
                          child: Stack(
                            clipBehavior: Clip.none,
                            alignment: Alignment.center,
                            children: [
                              AnimatedScale(
                                scale: tapOrder.contains(i) ? 1.12 : 1,
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.elasticOut,
                                child: Art(item, size: size),
                              ),
                              if (tapOrder.contains(i))
                                Positioned(
                                  top: -6,
                                  right: -6,
                                  child:
                                      Container(
                                        width: size * 0.42,
                                        height: size * 0.42,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: const Color(0xFFFFC107),
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 3,
                                          ),
                                        ),
                                        child: FittedBox(
                                          child: Padding(
                                            padding: const EdgeInsets.all(3),
                                            child: KidText(
                                              '${tapOrder.indexOf(i) + 1}',
                                              size: 22,
                                            ),
                                          ),
                                        ),
                                      ).animate().scaleXY(
                                        begin: 0,
                                        duration: 350.ms,
                                        curve: Curves.elasticOut,
                                      ),
                                ),
                            ],
                          ),
                        ),
                      )
                      .animate()
                      .scaleXY(
                        begin: 0,
                        delay: (i * 90).ms,
                        duration: 500.ms,
                        curve: Curves.elasticOut,
                      )
                      .then()
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .moveY(
                        begin: 0,
                        end: -4,
                        duration: (900 + i * 60).ms,
                        curve: Curves.easeInOut,
                      ),
              ],
            ),
          );
        },
      ),
    );
  }
}
