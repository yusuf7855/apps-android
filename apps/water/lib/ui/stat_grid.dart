import 'dart:ui' show ImageFilter;

import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

/// Stat tiles two to a row, each row as tall as its tallest tile. (A grid
/// with a fixed aspect ratio clipped the labels at large text sizes.)
class StatGrid extends StatelessWidget {
  const StatGrid({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < children.length; i += 2) ...[
          if (i > 0) const Gap(Space.sm),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: children[i]),
                const Gap(Space.sm),
                Expanded(
                  child: i + 1 < children.length
                      ? children[i + 1]
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// A premium-only section: blurred, with an unlock pill that wraps its
/// label instead of running off the card.
class PremiumLock extends StatelessWidget {
  const PremiumLock({
    super.key,
    required this.locked,
    required this.label,
    required this.onUnlock,
    required this.child,
  });

  final bool locked;
  final String label;
  final VoidCallback onUnlock;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!locked) return child;
    final theme = Theme.of(context);
    return ClipRRect(
      borderRadius: Radii.lgAll,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
            child: IgnorePointer(child: child),
          ),
          Padding(
            padding: const EdgeInsets.all(Space.md),
            child: Pressable(
              onTap: onUnlock,
              semanticLabel: label,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: BrandTheme.of(context).linearGradient,
                  borderRadius: BorderRadius.circular(Radii.pill),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Space.lg,
                    vertical: Space.sm,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.lock_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      const Gap(Space.xs),
                      Flexible(
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
