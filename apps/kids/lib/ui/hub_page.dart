import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../game/audio.dart';
import '../game/catalog.dart';
import '../game/progress.dart';
import '../l10n/gen/app_localizations.dart';
import 'fx.dart';
import 'kit.dart';
import 'parents.dart';
import 'sky.dart';

class HubPage extends ConsumerStatefulWidget {
  const HubPage({super.key});

  @override
  ConsumerState<HubPage> createState() => _HubPageState();
}

class _HubPageState extends ConsumerState<HubPage> {
  bool _greeted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_greeted) {
      // Decode reward art up front so celebrations appear instantly.
      for (final name in const [
        'trophy',
        'star',
        'sparkles',
        'heart',
        'lock',
      ]) {
        precacheImage(AssetImage(art(name)), context);
      }
      _greeted = true;
      final text = AppLocalizations.of(context).hubGreeting;
      final lang = ttsLanguageOf(context);
      Future<void>.delayed(const Duration(milliseconds: 700), () {
        if (mounted) ref.read(gameAudioProvider).say(text, lang);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final progress = ref.watch(progressProvider);
    final games = [
      _GameInfo(
        title: l10n.gameMemory,
        subtitle: l10n.gameMemorySub,
        art: 'puzzle',
        friend: 'lion',
        colors: const [Color(0xFF9C6BFF), Color(0xFFE86BD7)],
        route: '/memory',
      ),
      _GameInfo(
        title: l10n.gameBalloons,
        subtitle: l10n.gameBalloonsSub,
        art: 'balloon',
        friend: 'bear',
        colors: const [Color(0xFFFF9F43), Color(0xFFFFCB3D)],
        route: '/balloons',
      ),
      _GameInfo(
        title: l10n.gameCount,
        subtitle: l10n.gameCountSub,
        art: 'numbers',
        friend: 'chick',
        colors: const [Color(0xFF4F8DFF), Color(0xFF7C5CFF)],
        route: '/count',
      ),
      _GameInfo(
        title: l10n.gameFeed,
        subtitle: l10n.gameFeedSub,
        art: 'carrot',
        friend: 'rabbit',
        colors: const [Color(0xFF2FCB8F), Color(0xFF4FC3F7)],
        route: '/feed',
      ),
    ];

    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: SkyBackground()),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
                  child: Row(
                    children: [
                      StarPill(stars: progress.stars),
                      const Spacer(),
                      ArtButton(
                        art: 'gear',
                        label: l10n.parentsTitle,
                        onTap: () => openParents(context, ref),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Art('bear', size: 104)
                        .animate(onPlay: (c) => c.repeat(reverse: true))
                        .moveY(
                          begin: 0,
                          end: -10,
                          duration: 900.ms,
                          curve: Curves.easeInOut,
                        )
                        .scaleXY(begin: 1, end: 1.04, duration: 900.ms),
                    const SizedBox(width: 6),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 52),
                      child:
                          SpeechBubble(
                            child: Text(
                              l10n.hubGreeting,
                              style: const TextStyle(
                                fontFamily: kKidsFont,
                                fontWeight: FontWeight.w800,
                                fontSize: 20,
                                color: kInk,
                              ),
                            ),
                          ).animate().scaleXY(
                            begin: 0,
                            delay: 400.ms,
                            duration: 600.ms,
                            curve: Curves.elasticOut,
                            alignment: Alignment.bottomLeft,
                          ),
                    ),
                  ],
                ),
                KidText(
                  l10n.appTitle,
                  size: 52,
                  stroke: const Color(0xFF5B2DB8),
                ).animate().scaleXY(
                  begin: 0.6,
                  duration: 700.ms,
                  curve: Curves.elasticOut,
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 110),
                    itemCount: games.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 16),
                    itemBuilder: (context, i) =>
                        _GameCard(game: games[i], index: i)
                            .animate(delay: (250 + i * 120).ms)
                            .slideY(
                              begin: 0.6,
                              duration: 650.ms,
                              curve: Curves.elasticOut,
                            )
                            .fadeIn(duration: 250.ms),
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

class _GameInfo {
  const _GameInfo({
    required this.title,
    required this.subtitle,
    required this.art,
    required this.friend,
    required this.colors,
    required this.route,
  });

  final String title;
  final String subtitle;
  final String art;
  final String friend;
  final List<Color> colors;
  final String route;
}

class _GameCard extends ConsumerStatefulWidget {
  const _GameCard({required this.game, required this.index});

  final _GameInfo game;
  final int index;

  @override
  ConsumerState<_GameCard> createState() => _GameCardState();
}

class _GameCardState extends ConsumerState<_GameCard> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final g = widget.game;
    final edge = HSLColor.fromColor(g.colors.first);
    final edgeColor = edge
        .withLightness((edge.lightness - 0.2).clamp(0, 1))
        .toColor();
    return Semantics(
      button: true,
      label: g.title,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: () {
          ref.read(gameAudioProvider).play(Sfx.pop);
          context.push(g.route);
        },
        child: AnimatedScale(
          scale: _down ? 0.95 : 1,
          duration: const Duration(milliseconds: 120),
          child: Container(
            height: 132,
            padding: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: edgeColor,
              borderRadius: BorderRadius.circular(34),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 16,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(34),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: g.colors,
                ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.6),
                  width: 3,
                ),
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Glossy highlight
                  Positioned(
                    left: 16,
                    right: 90,
                    top: 8,
                    child: Container(
                      height: 18,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 22,
                    top: 0,
                    bottom: 0,
                    right: 150,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: KidText(
                            g.title,
                            size: 32,
                            align: TextAlign.left,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          g.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: kKidsFont,
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    right: 70,
                    bottom: 6,
                    child: Art(g.friend, size: 72)
                        .animate(onPlay: (c) => c.repeat(reverse: true))
                        .rotate(
                          begin: -0.03,
                          end: 0.03,
                          duration: (1400 + widget.index * 200).ms,
                          curve: Curves.easeInOut,
                        ),
                  ),
                  Positioned(
                    right: 6,
                    top: -18,
                    child: Art(g.art, size: 96)
                        .animate(onPlay: (c) => c.repeat(reverse: true))
                        .moveY(
                          begin: 0,
                          end: -8,
                          duration: (1100 + widget.index * 150).ms,
                          curve: Curves.easeInOut,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
