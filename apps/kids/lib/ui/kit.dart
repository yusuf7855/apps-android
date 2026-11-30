import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../game/audio.dart';
import '../game/catalog.dart';

const kKidsFont = 'Baloo2';
const kInk = Color(0xFF3B2A7A); // deep friendly purple for outlines/text

/// Chunky game text: white fill with a thick colored outline and soft drop
/// shadow (reads well on any background, the classic kids-game look).
class KidText extends StatelessWidget {
  const KidText(
    this.text, {
    super.key,
    this.size = 28,
    this.fill = Colors.white,
    this.stroke = kInk,
    this.strokeWidth,
    this.align = TextAlign.center,
    this.maxLines,
  });

  final String text;
  final double size;
  final Color fill;
  final Color stroke;
  final double? strokeWidth;
  final TextAlign align;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final base = TextStyle(
      fontFamily: kKidsFont,
      fontWeight: FontWeight.w800,
      fontSize: size,
      height: 1.05,
      letterSpacing: 0.2,
    );
    final width = strokeWidth ?? (size / 6).clamp(2.5, 8.0);
    final layers = Stack(
      children: [
        Text(
          text,
          textAlign: align,
          maxLines: maxLines,
          style: base.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = width
              ..strokeJoin = StrokeJoin.round
              ..color = stroke,
            shadows: [
              Shadow(
                color: stroke.withValues(alpha: 0.35),
                offset: Offset(0, size / 10),
                blurRadius: 2,
              ),
            ],
          ),
        ),
        Text(
          text,
          textAlign: align,
          maxLines: maxLines,
          style: base.copyWith(color: fill),
        ),
      ],
    );
    return Semantics(
      label: text,
      excludeSemantics: true,
      // A one-line label (a game title, say) shrinks to fit rather than
      // being cut off; long words in some languages need it.
      child: maxLines == 1
          ? FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: layers,
            )
          : layers,
    );
  }
}

/// 3D emoji image with crisp downsampling.
class Art extends StatelessWidget {
  const Art(this.name, {super.key, this.size = 64});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    art(name),
    width: size,
    height: size,
    filterQuality: FilterQuality.medium,
    gaplessPlayback: true,
    excludeFromSemantics: true,
  );
}

/// Candy-like button with a thick bottom edge that squashes when pressed.
class BubblyButton extends ConsumerStatefulWidget {
  const BubblyButton({
    super.key,
    required this.child,
    required this.onTap,
    this.color = const Color(0xFFFFB020),
    this.radius = 28,
    this.depth = 7,
    this.padding = const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
    this.semanticLabel,
    this.sound = Sfx.tap,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color color;
  final double radius;
  final double depth;
  final EdgeInsetsGeometry padding;
  final String? semanticLabel;
  final Sfx? sound;

  @override
  ConsumerState<BubblyButton> createState() => _BubblyButtonState();
}

class _BubblyButtonState extends ConsumerState<BubblyButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final hsl = HSLColor.fromColor(widget.color);
    final top = hsl.withLightness((hsl.lightness + 0.12).clamp(0, 1)).toColor();
    final edge = hsl
        .withLightness((hsl.lightness - 0.18).clamp(0, 1))
        .toColor();
    final press = _down ? widget.depth - 2 : 0.0;
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onTap == null
            ? null
            : () {
                Haptics.light();
                if (widget.sound != null) {
                  ref.read(gameAudioProvider).play(widget.sound!);
                }
                widget.onTap!();
              },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 90),
          margin: EdgeInsets.only(top: press),
          padding: EdgeInsets.only(bottom: widget.depth - press),
          decoration: BoxDecoration(
            color: edge,
            borderRadius: BorderRadius.circular(widget.radius),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 10,
                offset: Offset(0, 6 - press),
              ),
            ],
          ),
          child: Container(
            padding: widget.padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.radius),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [top, widget.color],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.55),
                width: 2,
              ),
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Round 3D button holding a piece of art (home, settings, sound).
class ArtButton extends StatelessWidget {
  const ArtButton({
    super.key,
    required this.art,
    required this.onTap,
    required this.label,
    this.color = Colors.white,
    this.size = 56,
  });

  final String art;
  final VoidCallback onTap;
  final String label;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => BubblyButton(
    onTap: onTap,
    color: color,
    radius: size,
    depth: 5,
    semanticLabel: label,
    padding: EdgeInsets.all(size * 0.14),
    child: Art(art, size: size * 0.6),
  );
}

/// "⭐ 12" pill.
class StarPill extends StatelessWidget {
  const StarPill({super.key, required this.stars});

  final int stars;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 4, 16, 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: const Color(0xFFFFD54F), width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Art('star', size: 34),
          const SizedBox(width: 6),
          AnimatedCount(
            value: stars,
            style: const TextStyle(
              fontFamily: kKidsFont,
              fontWeight: FontWeight.w800,
              fontSize: 24,
              color: kInk,
            ),
          ),
        ],
      ),
    );
  }
}

/// Row of dots showing round progress.
class ProgressDots extends StatelessWidget {
  const ProgressDots({
    super.key,
    required this.total,
    required this.done,
    this.color = const Color(0xFFFFC107),
  });

  final int total;
  final int done;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < total; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutBack,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i < done ? 22 : 16,
            height: i < done ? 22 : 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < done ? color : Colors.white.withValues(alpha: 0.7),
              border: Border.all(
                color: kInk.withValues(alpha: 0.5),
                width: 2.5,
              ),
            ),
          ),
      ],
    );
  }
}

/// White speech bubble with a little tail at the bottom-left.
class SpeechBubble extends StatelessWidget {
  const SpeechBubble({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _BubblePainter(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 22),
        child: child,
      ),
    );
  }
}

class _BubblePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height - 12),
      const Radius.circular(22),
    );
    final path = Path()
      ..addRRect(body)
      ..moveTo(26, size.height - 13)
      ..lineTo(18, size.height)
      ..lineTo(44, size.height - 13)
      ..close();
    canvas.drawShadow(path, Colors.black, 6, false);
    canvas.drawPath(path, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_BubblePainter old) => false;
}

/// Standard game screen: background, home button, title and content.
class GameScaffold extends ConsumerWidget {
  const GameScaffold({
    super.key,
    required this.background,
    required this.title,
    required this.child,
    this.trailing,
  });

  final Widget background;
  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: background),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
                  child: Row(
                    children: [
                      ArtButton(
                        art: 'house',
                        label: MaterialLocalizations.of(context)
                            .backButtonTooltip,
                        onTap: () => Navigator.of(context).maybePop(),
                      ),
                      Expanded(child: KidText(title, size: 30, maxLines: 1)),
                      SizedBox(width: 62, child: trailing),
                    ],
                  ),
                ),
                Expanded(child: child),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
