import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../game/audio.dart';
import '../game/catalog.dart';

const kKidsFont = 'Baloo2';

/// Deep friendly purple-brown for outlines and text.
const kInk = Color(0xFF3B2A5C);

/// Chunky game text: white fill, a thick coloured outline and a soft drop
/// shadow; reads on any scenery.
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
      // A one-line label shrinks to fit rather than being cut off: long
      // words in some languages need it.
      child: maxLines == 1
          ? FittedBox(fit: BoxFit.scaleDown, child: layers)
          : layers,
    );
  }
}

/// 3D emoji image with smooth downsampling.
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
      // The label says it all; don't read the button's text twice.
      excludeSemantics: widget.semanticLabel != null,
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

/// Round 3D button holding a piece of art (home, settings…).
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

/// Round 3D button holding a white icon (retry, next…).
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.label,
    this.color = const Color(0xFF42A5F5),
    this.size = 56,
  });

  final IconData icon;
  final VoidCallback? onTap;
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
    padding: EdgeInsets.all(size * 0.16),
    child: Icon(icon, color: Colors.white, size: size * 0.56),
  );
}

/// "⭐ 12" pill.
class StarPill extends StatelessWidget {
  const StarPill({super.key, required this.stars, this.label});

  final int stars;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      excludeSemantics: label != null,
      child: Container(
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
            const Art('glowing_star', size: 32),
            const SizedBox(width: 6),
            AnimatedCount(
              value: stars,
              style: const TextStyle(
                fontFamily: kKidsFont,
                fontWeight: FontWeight.w800,
                fontSize: 22,
                color: kInk,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
