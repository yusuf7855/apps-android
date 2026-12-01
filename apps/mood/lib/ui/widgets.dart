import 'dart:async';
import 'dart:ui' as ui;

import 'package:app_core/app_core.dart';
import 'package:flutter/semantics.dart' show SemanticsService;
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
          // Room to wrap: "Ortalama ruh hâli" was cut short on small
          // phones.
          Text(
            label,
            maxLines: 3,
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

/// "Deleted · Undo" in place, for sheets: a toast would show on the screen
/// under the sheet, where nobody sees it (or can tap Undo).
class UndoRow extends StatelessWidget {
  const UndoRow({super.key, required this.message, required this.onUndo});

  final String message;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(
        Space.md,
        Space.xxs,
        Space.xxs,
        Space.xxs,
      ),
      decoration: BoxDecoration(
        color: scheme.inverseSurface,
        borderRadius: BorderRadius.circular(Radii.md),
      ),
      child: Row(
        children: [
          Icon(
            Icons.delete_outline_rounded,
            size: 20,
            color: scheme.onInverseSurface,
          ),
          const Gap(Space.sm),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onInverseSurface,
              ),
            ),
          ),
          TextButton(
            onPressed: onUndo,
            style: TextButton.styleFrom(foregroundColor: scheme.inversePrimary),
            child: Text(AppLocalizations.of(context).undo),
          ),
        ],
      ),
    ).animate().fadeIn(duration: Motion.fast).slideY(begin: 0.15);
  }
}

/// A bottom sheet for editing something: like [showAppSheet], but it can't
/// be dragged away (a swipe would throw away what was typed without the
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
      title: Text(isNew ? l10n.discardEntryTitle : l10n.discardChangesTitle),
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

/// "Check-in updated": a short note at the top of the screen that lets
/// taps through and goes away by itself. (A toast at the bottom sat on the
/// newest check-ins and the panel's buttons, and took the taps.) Screen
/// readers hear it too.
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
