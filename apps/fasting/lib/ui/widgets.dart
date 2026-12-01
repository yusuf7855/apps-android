import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import 'format.dart';

/// Gradient used for the eating window (fasting uses the brand gradient).
const kEatingGradient = [Color(0xFF34D399), Color(0xFF14B8A6)];

/// The hero: a large progress ring over a softly breathing glow.
class HeroRing extends StatelessWidget {
  const HeroRing({
    super.key,
    required this.progress,
    required this.colors,
    required this.child,
    this.breathing = false,
  });

  final double progress;
  final List<Color> colors;
  final Widget child;

  /// Slow ambient pulse while a fast is running.
  final bool breathing;

  @override
  Widget build(BuildContext context) {
    // Short screens (or large text) keep the start/end button in view on
    // first launch: the ring gives up some height before anything else.
    final screen = MediaQuery.sizeOf(context).height;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = math.max(
          180.0,
          math.min(math.min(constraints.maxWidth * 0.8, 290.0), screen * 0.32),
        );
        Widget glow = Container(
          width: size * 0.92,
          height: size * 0.92,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                colors.last.withValues(alpha: 0.2),
                colors.first.withValues(alpha: 0.08),
                colors.first.withValues(alpha: 0),
              ],
            ),
          ),
        );
        if (breathing) {
          glow = glow
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scaleXY(
                begin: 0.92,
                end: 1.06,
                duration: 2400.ms,
                curve: Curves.easeInOut,
              );
        }
        return Center(
          child: SizedBox.square(
            dimension: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                glow,
                ProgressRing(
                  progress: progress,
                  size: size,
                  stroke: 18,
                  colors: colors,
                  child: Padding(
                    padding: const EdgeInsets.all(Space.xl),
                    // Large text: the centre shrinks to fit inside the
                    // ring (lines still wrap at the ring's width).
                    child: LayoutBuilder(
                      builder: (context, inner) => FittedBox(
                        fit: BoxFit.scaleDown,
                        child: SizedBox(width: inner.maxWidth, child: child),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Big tabular clock text (`13:05:09`) that never overflows the ring.
class ClockText extends StatelessWidget {
  const ClockText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        text,
        maxLines: 1,
        style: theme.textTheme.displaySmall?.copyWith(
          fontWeight: FontWeight.w800,
          fontFeatures: const [FontFeature.tabularFigures()],
          letterSpacing: -0.5,
        ),
      ),
    );
  }
}

/// Small labelled value card under the ring.
class InfoTile extends StatelessWidget {
  const InfoTile({
    super.key,
    required this.label,
    required this.value,
    this.onTap,
    this.icon,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;

  /// Hint icon next to the label (e.g. edit).
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      semanticLabel: onTap == null ? null : '$label $value',
      padding: const EdgeInsets.symmetric(
        horizontal: Space.sm,
        vertical: Space.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              if (icon != null) ...[
                const Gap(Space.xxs),
                Icon(icon, size: 14, color: theme.colorScheme.primary),
              ],
            ],
          ),
          const Gap(Space.xxs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: theme.textTheme.titleMedium?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Current plan as a pill in the page header; opens the plan picker.
class PlanChip extends StatelessWidget {
  const PlanChip({super.key, required this.plan, required this.onTap});

  final FastingPlan plan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    final l10n = AppLocalizations.of(context);
    return Tooltip(
      message: l10n.changePlan,
      child: Pressable(
        onTap: onTap,
        semanticLabel: '${l10n.changePlan}: ${plan.label}',
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            Space.md,
            Space.xs,
            Space.sm,
            Space.xs,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Radii.pill),
            gradient: LinearGradient(
              colors: [
                for (final c in brand.gradient) c.withValues(alpha: 0.16),
              ],
            ),
            border: Border.all(
              color: brand.gradient.last.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.timelapse_rounded,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const Gap(Space.xxs),
              Text(plan.label, style: theme.textTheme.titleSmall),
              Icon(
                Icons.expand_more_rounded,
                size: 20,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Emoji + stage name pill inside the ring.
class StagePill extends StatelessWidget {
  const StagePill({super.key, required this.stage});

  final FastingStage stage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return AnimatedSwitcher(
      duration: Motion.normal,
      child: DecoratedBox(
        key: ValueKey(stage),
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(Radii.pill),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.sm,
            vertical: Space.xxs,
          ),
          child: Text(
            '${stage.emoji} ${stageTitle(l10n, stage)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium,
          ),
        ),
      ),
    );
  }
}

/// "Not medical advice" note shown under the fasting stages.
class DisclaimerCard extends StatelessWidget {
  const DisclaimerCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final warning = BrandTheme.of(context).warning;
    return AppCard(
      color: warning.withValues(alpha: 0.08),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.health_and_safety_rounded, color: warning, size: 22),
          const Gap(Space.sm),
          Expanded(
            child: Text(
              AppLocalizations.of(context).disclaimer,
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

/// One finished fast in the history list.
class FastTile extends StatelessWidget {
  const FastTile({super.key, required this.fast, required this.onTap});

  final Fast fast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final end = fast.end!;
    final elapsed = fast.elapsed();
    final completed = fast.completed;
    final start = elapsed >= const Duration(hours: 24)
        ? formatWhen(context, fast.start, end)
        : formatTime(context, fast.start);
    return AppCard(
      onTap: onTap,
      semanticLabel:
          '${formatDuration(l10n, elapsed)}, '
          '${completed ? l10n.completed : l10n.notCompleted}',
      padding: const EdgeInsets.symmetric(
        horizontal: Space.md,
        vertical: Space.sm,
      ),
      child: Row(
        children: [
          ProgressRing(
            progress: fast.progress(),
            size: 44,
            stroke: 5,
            colors: completed
                ? null
                : [theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6)],
            child: Icon(
              completed ? Icons.check_rounded : Icons.timelapse_rounded,
              size: 18,
              color: completed
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const Gap(Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formatDuration(l10n, elapsed),
                  style: theme.textTheme.titleMedium,
                ),
                Text(
                  '${DateFormat.MMMEd(locale).format(end)} · '
                  '$start → ${formatTime(context, end)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const Gap(Space.xs),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                planFor(fast.plan, customHours: fast.target.inHours).label,
                style: theme.textTheme.labelLarge,
              ),
              Text(
                '${l10n.goal} ${formatDuration(l10n, fast.target)}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
