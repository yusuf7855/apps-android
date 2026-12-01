import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'format.dart';

/// The core's [ProgressRing] with its screen-reader value in the
/// language's percent format (`%100` in Turkish; the ring itself always
/// says `100%`).
class PercentRing extends StatelessWidget {
  const PercentRing({
    super.key,
    required this.progress,
    this.size = 120,
    this.stroke = 12,
    this.colors,
    this.duration = Motion.slower,
    this.child,
  });

  final double progress;
  final double size;
  final double stroke;
  final List<Color>? colors;
  final Duration duration;
  final Widget? child;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    value: formatPercent(context, progress.clamp(0.0, 1.0)),
    child: Stack(
      alignment: Alignment.center,
      children: [
        ExcludeSemantics(
          child: ProgressRing(
            progress: progress,
            size: size,
            stroke: stroke,
            colors: colors,
            duration: duration,
          ),
        ),
        if (child != null)
          SizedBox.square(
            dimension: size,
            child: Center(child: child),
          ),
      ],
    ),
  );
}

/// Arabic text: right to left, generous line height for the vowel marks,
/// and never any letter spacing (it would break the joined script).
class ArabicText extends StatelessWidget {
  const ArabicText(
    this.text, {
    super.key,
    this.size = 30,
    this.maxLines,
    this.color,
    this.align = TextAlign.center,
  });

  final String text;
  final double size;
  final int? maxLines;
  final Color? color;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Text(
      text,
      textDirection: TextDirection.rtl,
      textAlign: align,
      locale: const Locale('ar'),
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: size,
        height: 1.75,
        letterSpacing: 0,
        wordSpacing: size * 0.08,
        fontWeight: FontWeight.w500,
        color: color ?? scheme.onSurface,
      ),
    );
  }
}

/// A dhikr's Arabic, its transliteration and its meaning, centred.
class DhikrHeader extends StatelessWidget {
  const DhikrHeader({
    super.key,
    required this.name,
    this.arabic,
    this.meaning,
    this.compact = false,
  });

  final String name;
  final String? arabic;
  final String? meaning;

  /// Smaller Arabic (short screens).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ar = arabic;
    final long = (ar?.length ?? 0) > 34;
    final size = switch ((compact, long)) {
      (false, false) => 34.0,
      (false, true) => 26.0,
      (true, false) => 27.0,
      (true, true) => 22.0,
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (ar != null && ar.isNotEmpty)
          ArabicText(ar, size: size, maxLines: 2),
        Text(
          name,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium,
        ),
        if (meaning != null) ...[
          const Gap(2),
          Text(
            meaning!,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

/// The big tap target. A count happens on touch-down — every finger, no
/// waiting for the finger to lift — so very fast tapping never loses one.
/// The ring fills toward the round; a new round starts a fresh ring.
class CountPad extends StatefulWidget {
  const CountPad({
    super.key,
    required this.onCount,
    required this.position,
    required this.roundSize,
    required this.round,
    required this.semanticLabel,
    this.endless = false,
    this.caption,
    this.banner,
    this.enabled = true,
  });

  final VoidCallback onCount;

  /// The count shown (within the round).
  final int position;
  final int roundSize;

  /// The ring and the number restart when this changes.
  final int round;
  final String semanticLabel;
  final bool endless;

  /// Under the ring: the round, or a hint.
  final Widget? caption;

  /// A short message over the top of the pad (it lets taps through).
  final String? banner;
  final bool enabled;

  @override
  State<CountPad> createState() => _CountPadState();
}

class _CountPadState extends State<CountPad>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 160),
  );
  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1, end: 0.965), weight: 1),
    TweenSequenceItem(tween: Tween(begin: 0.965, end: 1), weight: 1),
  ]).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeOut));

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _count() {
    if (!widget.enabled) return;
    widget.onCount();
    if (!MediaQuery.disableAnimationsOf(context)) _pulse.forward(from: 0);
  }

  void _down(PointerDownEvent e) {
    // Right and middle mouse buttons don't count.
    if (e.kind == PointerDeviceKind.mouse && e.buttons != kPrimaryMouseButton) {
      return;
    }
    _count();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reduce = MediaQuery.disableAnimationsOf(context);
    final quick = reduce ? Duration.zero : const Duration(milliseconds: 140);
    return Semantics(
      container: true,
      button: true,
      label: widget.semanticLabel,
      value: widget.endless
          ? '${widget.position}'
          : '${widget.position} / ${widget.roundSize}',
      onTap: widget.enabled ? _count : null,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: _down,
        child: LayoutBuilder(
          builder: (context, c) {
            final ring = math
                .min(c.maxWidth * 0.74, c.maxHeight - 64)
                .clamp(96.0, 360.0);
            final count = ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedCount(
                    value: widget.position,
                    duration: quick,
                    style: theme.textTheme.displayLarge?.copyWith(
                      fontSize: ring * 0.3,
                      height: 1.05,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    widget.endless ? '∞' : '/ ${widget.roundSize}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: math.max(14, ring * 0.075),
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            );
            return Stack(
              children: [
                Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ScaleTransition(
                          scale: _scale,
                          child: PercentRing(
                            key: ValueKey(widget.round),
                            progress: widget.position / widget.roundSize,
                            size: ring,
                            stroke: math.max(8, ring * 0.05),
                            duration: reduce
                                ? Duration.zero
                                : const Duration(milliseconds: 220),
                            child: Padding(
                              padding: EdgeInsets.all(ring * 0.14),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: count,
                              ),
                            ),
                          ),
                        ),
                        const Gap(Space.md),
                        SizedBox(
                          height: 28,
                          child: Center(child: widget.caption),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: Space.xs,
                  left: Space.page,
                  right: Space.page,
                  child: IgnorePointer(
                    child: AnimatedSwitcher(
                      duration: reduce ? Duration.zero : Motion.normal,
                      child: widget.banner == null
                          ? const SizedBox.shrink()
                          : _Banner(
                              key: ValueKey(widget.banner),
                              text: widget.banner!,
                            ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    return Center(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: brand.linearGradient,
          borderRadius: BorderRadius.circular(Radii.pill),
          boxShadow: [
            BoxShadow(
              color: brand.glow,
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.md,
            vertical: Space.xs,
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelLarge?.copyWith(color: Colors.white),
          ),
        ),
      ),
    );
  }
}

/// A small rounded label with an icon (streak, Ramadan…).
class SmallChip extends StatelessWidget {
  const SmallChip({
    super.key,
    required this.label,
    this.icon,
    this.emoji,
    this.onTap,
    this.color,
  });

  final String label;
  final IconData? icon;
  final String? emoji;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tint = color ?? theme.colorScheme.primary;
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.sm,
          vertical: Space.xxs + 2,
        ),
        decoration: BoxDecoration(
          color: tint.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(Radii.pill),
          border: Border.all(color: tint.withValues(alpha: 0.18)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) Icon(icon, size: 16, color: tint),
            if (emoji != null)
              Text(
                emoji!,
                style: const TextStyle(fontSize: 14),
                textScaler: TextScaler.noScaling,
              ),
            const Gap(Space.xxs + 2),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Emoji, big value and caption in a card (stats rows).
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.emoji,
    required this.value,
    required this.label,
  });

  final String emoji;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(
        Space.md,
        Space.sm,
        Space.md,
        Space.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            emoji,
            style: const TextStyle(fontSize: 20, height: 1.25),
            textScaler: TextScaler.noScaling,
          ),
          const Gap(Space.xs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              maxLines: 1,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// Rows of equal-height tiles that grow with the text size (a fixed-ratio
/// grid would clip large text).
class TileRows extends StatelessWidget {
  const TileRows({super.key, required this.tiles, this.perRow = 2});

  final List<Widget> tiles;
  final int perRow;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var row = 0; row < tiles.length; row += perRow) ...[
          if (row > 0) const Gap(Space.sm),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = row; i < row + perRow; i++) ...[
                  if (i > row) const Gap(Space.sm),
                  Expanded(
                    child: i < tiles.length
                        ? tiles[i]
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// A thin rounded bar that grows to [value] (0…1).
class ThinBar extends StatelessWidget {
  const ThinBar({
    super.key,
    required this.value,
    required this.color,
    this.height = 6,
  });

  final double value;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final track = Theme.of(context).colorScheme.onSurface
        .withValues(alpha: 0.07);
    final reduce = MediaQuery.disableAnimationsOf(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(Radii.pill),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: track),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
              duration: reduce ? Duration.zero : Motion.slower,
              curve: Motion.emphasized,
              builder: (context, v, _) => FractionallySizedBox(
                widthFactor: v,
                alignment: AlignmentDirectional.centerStart,
                child: ColoredBox(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A full-width outlined button with an icon (secondary actions).
class SoftButton extends StatelessWidget {
  const SoftButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onPressed,
    icon: Icon(icon),
    label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
  );
}

/// Light haptic for a count, a firm one for a round, a double firm one for
/// the target (all through [Haptics], so the setting is honoured), and the
/// optional click sound.
class CountFeedback {
  CountFeedback();

  Future<void>? _second;

  void count({required bool sound}) {
    Haptics.light();
    if (sound) SystemSound.play(SystemSoundType.click);
  }

  void round({required bool sound}) {
    Haptics.heavy();
    if (sound) SystemSound.play(SystemSoundType.click);
  }

  void target({required bool sound}) {
    Haptics.heavy();
    if (sound) SystemSound.play(SystemSoundType.click);
    _second = Future<void>.delayed(
      const Duration(milliseconds: 140),
      Haptics.heavy,
    );
  }

  /// Completes when a delayed second pulse has run (tests).
  Future<void> get settled => _second ?? Future<void>.value();
}
