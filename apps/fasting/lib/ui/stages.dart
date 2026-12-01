import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import 'format.dart';

/// Vertical timeline of [FastingStage]s; highlights where a running fast is.
class StagesTimeline extends StatelessWidget {
  const StagesTimeline({super.key, this.elapsed});

  /// Time fasted so far; `null` when no fast is running.
  final Duration? elapsed;

  @override
  Widget build(BuildContext context) {
    final current = elapsed == null ? null : FastingStage.at(elapsed!);
    const stages = FastingStage.values;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(Space.md, Space.md, Space.md, 0),
      child: Column(
        children: [
          for (final (i, stage) in stages.indexed)
            _StageRow(
              stage: stage,
              state: current == null
                  ? _StageState.idle
                  : stage == current
                  ? _StageState.current
                  : stage.index < current.index
                  ? _StageState.done
                  : _StageState.upcoming,
              isLast: i == stages.length - 1,
            ),
        ],
      ),
    );
  }
}

enum _StageState { idle, done, current, upcoming }

class _StageRow extends StatelessWidget {
  const _StageRow({
    required this.stage,
    required this.state,
    required this.isLast,
  });

  final FastingStage stage;
  final _StageState state;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final active = state == _StageState.current;
    final done = state == _StageState.done;
    final faded = state == _StageState.upcoming;

    Widget dot = Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: active ? brand.linearGradient : null,
        color: active
            ? null
            : done
            ? theme.colorScheme.primary
            : theme.colorScheme.surfaceContainerHighest,
        boxShadow: active
            ? [
                BoxShadow(
                  color: brand.gradient.last.withValues(alpha: 0.45),
                  blurRadius: 12,
                ),
              ]
            : null,
      ),
      child: done
          ? Icon(
              Icons.check_rounded,
              size: 16,
              color: theme.colorScheme.onPrimary,
            )
          : Text(
              stage.emoji,
              style: const TextStyle(fontSize: 14, height: 1.1),
              textScaler: TextScaler.noScaling,
            ),
    );
    if (active) {
      dot = dot
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .scaleXY(begin: 0.94, end: 1.08, duration: 1200.ms);
    }

    final lineColor = done
        ? theme.colorScheme.primary.withValues(alpha: 0.5)
        : theme.colorScheme.outlineVariant.withValues(alpha: 0.7);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 30,
            child: Column(
              children: [
                dot,
                if (!isLast)
                  Expanded(
                    child: Center(
                      child: Container(
                        width: 2,
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        color: lineColor,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const Gap(Space.sm),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: Space.md, top: 4),
              child: Opacity(
                opacity: faded ? 0.6 : 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // Title and hours share the row's whole width (a
                        // Spacer beside them took half and broke "Derin
                        // oruç" over two lines with room to spare).
                        Expanded(
                          child: Wrap(
                            spacing: Space.xs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                stageTitle(l10n, stage),
                                style: theme.textTheme.titleSmall,
                              ),
                              Text(
                                stageRange(l10n, stage),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (active)
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: brand.linearGradient,
                              borderRadius: BorderRadius.circular(Radii.pill),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: Space.xs,
                                vertical: 2,
                              ),
                              child: Text(
                                l10n.stageNow,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const Gap(2),
                    Text(
                      stageBody(l10n, stage),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
