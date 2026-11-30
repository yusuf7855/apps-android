import 'dart:ui' as ui;

import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import 'mood_face.dart';
import 'mood_style.dart';

/// 🔥 streak pill in the page header.
class StreakChip extends StatelessWidget {
  const StreakChip({super.key, required this.streak, this.onTap});

  final int streak;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    final l10n = AppLocalizations.of(context);
    return Tooltip(
      message: l10n.streakTooltip,
      child: Pressable(
        onTap: onTap,
        semanticLabel: '${l10n.streakTooltip}: ${l10n.days(streak)}',
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.md,
            vertical: Space.xs,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Radii.pill),
            gradient: LinearGradient(
              colors: [
                for (final c in brand.gradient) c.withValues(alpha: 0.16),
              ],
            ),
            border: Border.all(
              color: brand.gradient.first.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🔥', style: TextStyle(fontSize: 16, height: 1.2)),
              const Gap(Space.xxs),
              AnimatedCount(value: streak, style: theme.textTheme.titleSmall),
            ],
          ),
        ),
      ),
    );
  }
}

/// Gentle "not a medical tool" note (insights and settings).
class DisclaimerCard extends StatelessWidget {
  const DisclaimerCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;
    return AppCard(
      color: color.withValues(alpha: 0.07),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.favorite_rounded, color: color, size: 22),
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

/// Emoji, big value and caption in a card (insights grid).
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.leading,
    required this.value,
    required this.label,
  });

  final Widget leading;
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
          SizedBox(height: 26, child: leading),
          const Gap(Space.sm),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: theme.textTheme.headlineSmall),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// Frosted cover over a premium visual with a short pitch and a button.
class LockedOverlay extends StatelessWidget {
  const LockedOverlay({
    super.key,
    required this.child,
    required this.locked,
    required this.title,
    required this.body,
    required this.onUnlock,
  });

  final Widget child;
  final bool locked;
  final String title;
  final String body;
  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    if (!locked) return child;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Stack(
      children: [
        ExcludeSemantics(child: IgnorePointer(child: child)),
        Positioned.fill(
          child: ClipRRect(
            borderRadius: Radii.lgAll,
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 7, sigmaY: 7),
              child: ColoredBox(
                color: theme.colorScheme.surface.withValues(alpha: 0.45),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(Space.lg),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.lock_rounded,
                          color: theme.colorScheme.primary,
                          size: 28,
                        ),
                        const Gap(Space.xs),
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium,
                        ),
                        const Gap(Space.xxs),
                        Text(
                          body,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall,
                        ),
                        const Gap(Space.sm),
                        SizedBox(
                          width: 200,
                          child: GradientButton(
                            label: l10n.unlock,
                            icon: Icons.workspace_premium_rounded,
                            height: 46,
                            onPressed: onUnlock,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The last seven days as little faces (empty rings for days without a
/// check-in); tapping a day opens it.
class WeekStrip extends StatelessWidget {
  const WeekStrip({
    super.key,
    required this.days,
    required this.today,
    required this.onDay,
  });

  final Map<String, DayMood> days;
  final DateTime today;
  final ValueChanged<DateTime> onDay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = localeTag(context);
    final l10n = AppLocalizations.of(context);
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.xs,
        vertical: Space.sm,
      ),
      child: Row(
        children: [
          for (final (i, d) in Dates.lastDays(7, end: today).indexed)
            Expanded(
              child: Pressable(
                onTap: () => onDay(d),
                semanticLabel: [
                  DateFormat.MMMMEEEEd(locale).format(d),
                  if (days[Dates.dayKey(d)] case final day?)
                    moodLabel(l10n, day.mood),
                ].join(', '),
                child: Column(
                  children: [
                    Text(
                      DateFormat.E(locale).format(d),
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: Dates.isSameDay(d, today)
                            ? FontWeight.w800
                            : null,
                        color: Dates.isSameDay(d, today)
                            ? theme.colorScheme.onSurface
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const Gap(Space.xxs),
                    SizedBox.square(
                      dimension: 36,
                      child: switch (days[Dates.dayKey(d)]) {
                        final day? =>
                          MoodFace(
                            mood: day.average,
                            size: 36,
                            shadow: false,
                          ).animate().scaleXY(
                            begin: 0.6,
                            delay: (40 * i).ms,
                            duration: Motion.slow,
                            curve: Motion.spring,
                          ),
                        null => DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: theme.colorScheme.outlineVariant,
                              width: 2,
                            ),
                          ),
                        ),
                      },
                    ),
                    const Gap(Space.xxs),
                    Text(
                      '${d.day}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
