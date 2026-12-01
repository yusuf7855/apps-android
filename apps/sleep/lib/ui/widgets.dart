import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:app_core/app_core.dart';
import 'package:flutter/semantics.dart' show SemanticsService;
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import 'format.dart';
import 'moon.dart';

/// 🔥 nights-logged streak pill in the page header.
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
        semanticLabel: '${l10n.streakTooltip}: ${l10n.nights(streak)}',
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

/// "Not a medical device" note (insights and settings).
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
          Icon(Icons.health_and_safety_rounded, color: color, size: 22),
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

/// Icon/emoji, big value and caption in a card (insights grid).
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
            maxLines: 2,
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
                  child: SingleChildScrollView(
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

/// A large progress ring over a softly breathing glow (asleep hero).
class HeroRing extends StatelessWidget {
  const HeroRing({
    super.key,
    required this.progress,
    required this.child,
    this.breathing = true,
  });

  final double progress;
  final Widget child;
  final bool breathing;

  @override
  Widget build(BuildContext context) {
    final colors = BrandTheme.of(context).gradient;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = math.min(constraints.maxWidth * 0.8, 280.0);
        Widget glow = Container(
          width: size * 0.92,
          height: size * 0.92,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                colors.first.withValues(alpha: 0.22),
                colors.last.withValues(alpha: 0.08),
                colors.last.withValues(alpha: 0),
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
                duration: 3000.ms,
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
                  stroke: 16,
                  colors: [...colors, const Color(0xFFFFD447)],
                  child: Padding(
                    padding: const EdgeInsets.all(Space.xl),
                    child: child,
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

/// Big tabular clock text that never overflows its box.
class ClockText extends StatelessWidget {
  const ClockText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        text,
        maxLines: 1,
        style: (style ?? theme.textTheme.displaySmall)?.copyWith(
          fontWeight: FontWeight.w800,
          fontFeatures: const [FontFeature.tabularFigures()],
          letterSpacing: -0.5,
        ),
      ),
    );
  }
}

/// Small labelled value card.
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
      padding: const EdgeInsets.all(Space.sm),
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

/// How a night compares to the goal: "✓ Goal reached · +12 min" or
/// "48 min under your goal".
class GoalPill extends StatelessWidget {
  const GoalPill({super.key, required this.slept, required this.goal});

  final Duration slept;
  final Duration goal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    final met = slept >= goal;
    final diff = slept - goal;
    final color = met ? brand.success : brand.warning;
    final text = met
        ? diff.inMinutes == 0
              ? l10n.goalReached
              : '${l10n.goalReached} · ${formatDurationDelta(l10n, diff)}'
        : l10n.underGoal(formatDuration(l10n, -diff));
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.sm,
        vertical: Space.xxs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            met ? Icons.check_circle_rounded : Icons.schedule_rounded,
            size: 16,
            color: color,
          ),
          const Gap(Space.xxs),
          Flexible(
            child: Text(
              text,
              maxLines: 2,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One finished night in a list: quality moon, duration, times, tags and
/// the note.
class NightTile extends StatelessWidget {
  const NightTile({
    super.key,
    required this.night,
    required this.goalMinutes,
    this.onTap,
  });

  final Night night;
  final int goalMinutes;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    final wake = night.wake!;
    final duration = formatDuration(l10n, night.duration());
    final date = DateFormat.MMMEd(localeTag(context)).format(wake);
    final times =
        '${formatTime(context, night.bedtime)} → ${formatTime(context, wake)}';
    final met = night.metGoal(goalMinutes);
    final level = night.level;
    return AppCard(
      onTap: onTap,
      semanticLabel: [
        date,
        duration,
        times,
        if (level != null) qualityLabel(l10n, level),
      ].join(', '),
      padding: const EdgeInsets.symmetric(
        horizontal: Space.md,
        vertical: Space.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox.square(
            dimension: 44,
            child: level == null
                ? DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: theme.colorScheme.outlineVariant,
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      Icons.bedtime_outlined,
                      size: 20,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  )
                : QualityMoon(quality: level.value.toDouble(), size: 44),
          ),
          const Gap(Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        duration,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    if (met) ...[
                      const Gap(Space.xxs),
                      Icon(
                        Icons.check_circle_rounded,
                        size: 16,
                        color: brand.success,
                      ),
                    ],
                  ],
                ),
                Text(
                  '$date · $times',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (night.tags.isNotEmpty) ...[
                  const Gap(2),
                  Text(
                    night.tags
                        .map((t) => '${tagEmoji(t)} ${tagLabel(l10n, t)}')
                        .join('  '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
                if (night.hasNote) ...[
                  const Gap(Space.xxs),
                  Text(
                    night.note.trim(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The last seven days: a bar per night against the goal and its quality
/// moon; tapping a day opens that night (or logs one).
class WeekStrip extends StatelessWidget {
  const WeekStrip({
    super.key,
    required this.days,
    required this.today,
    required this.goalMinutes,
    required this.onDay,
  });

  final Map<String, SleepDay> days;
  final DateTime today;
  final int goalMinutes;
  final ValueChanged<DateTime> onDay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final locale = localeTag(context);
    final maxMinutes = math.max(goalMinutes + 120, 10 * 60);
    const track = 64.0;
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.xs,
        vertical: Space.sm,
      ),
      child: Row(
        children: [
          for (final (i, d) in Dates.lastDays(7, end: today).indexed)
            Expanded(
              child: Builder(
                builder: (context) {
                  final day = days[Dates.dayKey(d)];
                  final minutes = day?.total.inMinutes ?? 0;
                  final met = day?.metGoal(goalMinutes) ?? false;
                  final isToday = Dates.isSameDay(d, today);
                  final quality = day?.quality;
                  return Pressable(
                    onTap: () => onDay(d),
                    semanticLabel: [
                      DateFormat.MMMMEEEEd(locale).format(d),
                      if (day != null) formatDuration(l10n, day.total),
                    ].join(', '),
                    child: Column(
                      children: [
                        Text(
                          DateFormat.E(locale).format(d),
                          maxLines: 1,
                          overflow: TextOverflow.clip,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: isToday ? FontWeight.w800 : null,
                            color: isToday
                                ? theme.colorScheme.onSurface
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const Gap(Space.xxs),
                        SizedBox(
                          height: track,
                          width: 14,
                          child: Stack(
                            alignment: Alignment.bottomCenter,
                            children: [
                              Positioned.fill(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: 0.06),
                                    borderRadius: BorderRadius.circular(7),
                                  ),
                                ),
                              ),
                              TweenAnimationBuilder<double>(
                                tween: Tween(
                                  begin: 0,
                                  end: math.min(minutes / maxMinutes, 1),
                                ),
                                duration: Motion.slower,
                                curve: Interval(
                                  i / 14,
                                  0.5 + i / 14,
                                  curve: Motion.emphasized,
                                ),
                                builder: (context, f, _) => Container(
                                  height: day == null
                                      ? 0
                                      : math.max(14, track * f),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(7),
                                    gradient: LinearGradient(
                                      begin: Alignment.bottomCenter,
                                      end: Alignment.topCenter,
                                      colors: [
                                        for (final c in brand.gradient.reversed)
                                          met ? c : c.withValues(alpha: 0.45),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              // Goal tick.
                              Positioned(
                                bottom: track * goalMinutes / maxMinutes,
                                child: Container(
                                  width: 20,
                                  height: 2,
                                  color: theme.colorScheme.onSurfaceVariant
                                      .withValues(alpha: 0.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Gap(Space.xxs),
                        SizedBox.square(
                          dimension: 20,
                          child: quality == null
                              ? null
                              : QualityMoon(
                                  quality: quality,
                                  size: 20,
                                  glow: false,
                                ),
                        ),
                        SizedBox(
                          height: 16,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              day == null
                                  ? '–'
                                  : formatHours(context, minutes / 60),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

/// A pill with a tag's emoji and name.
class TagChip extends StatelessWidget {
  const TagChip({
    super.key,
    required this.tagId,
    required this.selected,
    required this.onTap,
  });

  final String tagId;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brand = BrandTheme.of(context);
    final label = tagLabel(AppLocalizations.of(context), tagId);
    return Semantics(
      selected: selected,
      child: Pressable(
        onTap: () {
          Haptics.selection();
          onTap();
        },
        semanticLabel: label,
        child: AnimatedContainer(
          duration: Motion.normal,
          curve: Motion.standard,
          padding: const EdgeInsets.fromLTRB(
            Space.sm,
            Space.xs,
            Space.md,
            Space.xs,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Radii.pill),
            gradient: selected
                ? LinearGradient(
                    colors: [
                      for (final c in brand.gradient) c.withValues(alpha: 0.2),
                    ],
                  )
                : null,
            color: selected ? null : scheme.surfaceContainer,
            border: Border.all(
              color: selected
                  ? scheme.primary.withValues(alpha: 0.7)
                  : brand.cardBorder,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                tagEmoji(tagId),
                style: const TextStyle(fontSize: 16, height: 1.2),
                textScaler: TextScaler.noScaling,
              ),
              const Gap(Space.xxs + 2),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: selected ? scheme.onSurface : null,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// All tags as toggleable chips.
class TagWrap extends StatelessWidget {
  const TagWrap({super.key, required this.selected, required this.onToggle});

  final List<String> selected;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: Space.xs,
      runSpacing: Space.xs,
      children: [
        for (final (i, tag) in kSleepTags.indexed)
          TagChip(
            key: ValueKey(tag.id),
            tagId: tag.id,
            selected: selected.contains(tag.id),
            onTap: () => onToggle(tag.id),
          ).animate().fadeIn(delay: (15 * i).ms),
      ],
    );
  }
}

/// Toggles [id] in [tags], keeping the order.
List<String> toggleTag(List<String> tags, String id) => tags.contains(id)
    ? [
        for (final t in tags)
          if (t != id) t,
      ]
    : [...tags, id];

/// A bottom sheet for editing something: like [showAppSheet], but it can't
/// be dragged away (a swipe would throw away what was entered without the
/// "discard?" question the sheet asks on back and on a tap outside).
Future<T?> showEditorSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    enableDrag: false,
    builder: (c) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(c).bottom),
      child: builder(c),
    ),
  );
}

/// Asks before a sheet with unsaved input closes; true to throw it away.
Future<bool> confirmDiscard(BuildContext context, {required bool isNew}) async {
  final l10n = AppLocalizations.of(context);
  final discard = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(isNew ? l10n.discardNewNightTitle : l10n.discardChangesTitle),
      content: Text(l10n.discardBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(c).pop(false),
          child: Text(l10n.keepEditing),
        ),
        TextButton(
          onPressed: () => Navigator.of(c).pop(true),
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(c).colorScheme.error,
          ),
          child: Text(l10n.discard),
        ),
      ],
    ),
  );
  return discard ?? false;
}

OverlayEntry? _confirmation;

/// How long a confirmation stays (fading in and out included).
const kConfirmationDuration = Duration(milliseconds: 2600);

/// "Night saved": a short note at the top of the screen that lets taps
/// through and goes away by itself. (A toast at the bottom sat on the
/// newest nights and the big button, and took the taps.) Screen readers
/// hear it too.
void showConfirmation(BuildContext context, String message) {
  ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
  final previous = _confirmation;
  if (previous != null && previous.mounted) previous.remove();
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _ConfirmationPill(
      message: message,
      onDone: () {
        if (entry.mounted) entry.remove();
        if (_confirmation == entry) _confirmation = null;
      },
    ),
  );
  _confirmation = entry;
  Overlay.of(context, rootOverlay: true).insert(entry);
  unawaited(
    SemanticsService.sendAnnouncement(
      View.of(context),
      message,
      Directionality.of(context),
    ),
  );
}

class _ConfirmationPill extends StatefulWidget {
  const _ConfirmationPill({required this.message, required this.onDone});

  final String message;
  final VoidCallback onDone;

  @override
  State<_ConfirmationPill> createState() => _ConfirmationPillState();
}

class _ConfirmationPillState extends State<_ConfirmationPill>
    with SingleTickerProviderStateMixin {
  late final _controller =
      AnimationController(vsync: this, duration: kConfirmationDuration)
        ..forward().whenComplete(() {
          if (mounted) widget.onDone();
        });

  // In over the first 8%, out over the last 12%.
  late final _opacity = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0, end: 1), weight: 8),
    TweenSequenceItem(tween: ConstantTween(1), weight: 80),
    TweenSequenceItem(tween: Tween(begin: 1, end: 0), weight: 12),
  ]).animate(_controller);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return Positioned(
      top: MediaQuery.paddingOf(context).top + Space.xs,
      left: Space.page,
      right: Space.page,
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: Align(
            alignment: Alignment.topCenter,
            child: FadeTransition(
              opacity: _opacity,
              child: SlideTransition(
                position: Tween(begin: const Offset(0, -0.4), end: Offset.zero)
                    .animate(
                      CurvedAnimation(
                        parent: _controller,
                        curve: const Interval(0, 0.1, curve: Motion.standard),
                      ),
                    ),
                child: Material(
                  key: const ValueKey('confirmation'),
                  color: dark
                      ? const Color(0xFF2A2E38)
                      : const Color(0xFF1B1E26),
                  elevation: 6,
                  shape: const StadiumBorder(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Space.md,
                      vertical: Space.sm,
                    ),
                    child: Text(
                      widget.message,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
