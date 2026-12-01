import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import 'mood_face.dart';
import 'mood_style.dart';

/// Five tappable faces, awful → great. The chosen face springs up and
/// sends out a ring; the others fade to grey.
class MoodPicker extends StatelessWidget {
  const MoodPicker({
    super.key,
    required this.selected,
    required this.onSelected,
    this.faceSize = 52,
    this.pulseKey,
  });

  /// 1–5, or null before a choice.
  final int? selected;
  final ValueChanged<Mood> onSelected;
  final double faceSize;

  /// Changes on every tap to replay the ring.
  final Object? pulseKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Row(
      children: [
        for (final mood in Mood.values)
          Expanded(
            child: Semantics(
              selected: selected == mood.value,
              child: Pressable(
                onTap: () => onSelected(mood),
                semanticLabel: moodLabel(l10n, mood),
                scale: 0.9,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: Space.xxs),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox.square(
                        dimension: faceSize * 1.22,
                        child: Stack(
                          alignment: Alignment.center,
                          clipBehavior: Clip.none,
                          children: [
                            if (selected == mood.value)
                              Container(
                                    width: faceSize,
                                    height: faceSize,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: moodColor(mood),
                                        width: 3,
                                      ),
                                    ),
                                  )
                                  .animate(key: ValueKey(pulseKey))
                                  .scaleXY(
                                    begin: 0.9,
                                    end: 1.7,
                                    duration: 650.ms,
                                    curve: Curves.easeOutCubic,
                                  )
                                  .fadeOut(duration: 650.ms),
                            AnimatedScale(
                              scale: selected == null
                                  ? 1
                                  : selected == mood.value
                                  ? 1.18
                                  : 0.88,
                              duration: Motion.slow,
                              curve: Motion.spring,
                              child: TweenAnimationBuilder<double>(
                                tween: Tween(
                                  end:
                                      selected == null || selected == mood.value
                                      ? 0
                                      : 0.75,
                                ),
                                duration: Motion.normal,
                                builder: (context, muted, _) => MoodFace(
                                  mood: mood.value.toDouble(),
                                  size: faceSize,
                                  muted: muted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Gap(Space.xxs),
                      AnimatedDefaultTextStyle(
                        duration: Motion.normal,
                        style:
                            (theme.textTheme.labelMedium ?? const TextStyle())
                                .copyWith(
                                  fontWeight: selected == mood.value
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                  color: selected == mood.value
                                      ? theme.colorScheme.onSurface
                                      : theme.colorScheme.onSurfaceVariant,
                                ),
                        // Long words (Furchtbar, İdare eder) shrink a
                        // little instead of being cut off.
                        // A little air on both sides: shrunk to the full
                        // width, neighbours ran together ("FurchtbarSchlecht").
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(moodLabel(l10n, mood), maxLines: 1),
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
    );
  }
}
