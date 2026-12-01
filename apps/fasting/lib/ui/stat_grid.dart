import 'dart:math' as math;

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

/// Text that wraps between words only: when one word is wider than
/// [maxWidth] ("Fortgeschritten" in a narrow card at large text), the text
/// shrinks until that word fits instead of breaking it mid-word.
///
/// The width is given rather than measured, so the text can sit in a
/// [StatGrid] row (intrinsic heights rule out a LayoutBuilder there).
class WholeWordsText extends StatelessWidget {
  const WholeWordsText(
    this.text, {
    super.key,
    required this.maxWidth,
    this.style,
    this.maxLines = 2,
  });

  final String text;
  final double maxWidth;
  final TextStyle? style;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style.merge(style);
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    var widest = 0.0;
    for (final word in text.split(RegExp(r'\s+'))) {
      final painter = TextPainter(
        text: TextSpan(text: word, style: base),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      widest = math.max(widest, painter.width);
      painter.dispose();
    }
    final fit = widest > maxWidth && maxWidth > 0 ? maxWidth / widest : 1.0;
    return Text(
      text,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      style: fit < 1 && base.fontSize != null
          ? base.copyWith(fontSize: base.fontSize! * fit)
          : base,
    );
  }
}
