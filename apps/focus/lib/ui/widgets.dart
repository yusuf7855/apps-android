import 'dart:async';
import 'dart:ui' as ui;

import 'package:app_core/app_core.dart';
import 'package:flutter/semantics.dart' show SemanticsService;
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import 'format.dart';

/// 🔥 goal-streak pill in the page header.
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
              color: brand.gradient.first.withValues(alpha: 0.5),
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

/// Emoji, big value and caption in a card (stats grid).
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
          Text(emoji, style: const TextStyle(fontSize: 20, height: 1.25)),
          const Gap(Space.xs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: theme.textTheme.headlineSmall?.copyWith(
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
        style: (style ?? theme.textTheme.displayMedium)?.copyWith(
          fontWeight: FontWeight.w800,
          fontFeatures: const [FontFeature.tabularFigures()],
          letterSpacing: -1,
        ),
      ),
    );
  }
}

/// One dot per session of the daily goal, filled as sessions complete
/// (extra sessions add dots).
class GoalDots extends StatelessWidget {
  const GoalDots({
    super.key,
    required this.done,
    required this.goal,
    this.size = 12,
  });

  final int done;
  final int goal;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    final count = done > goal ? done : goal;
    return Wrap(
      spacing: size * 0.5,
      runSpacing: size * 0.5,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            key: ValueKey(i),
            duration: Motion.normal,
            curve: Motion.standard,
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: i < done
                  ? LinearGradient(
                      colors: brand.gradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              border: i < done
                  ? null
                  : Border.all(
                      color: theme.colorScheme.onSurfaceVariant.withValues(
                        alpha: 0.4,
                      ),
                      width: 1.5,
                    ),
            ),
          ),
      ],
    );
  }
}

/// A small rounded tag (e.g. "Stopped early").
class TagPill extends StatelessWidget {
  const TagPill(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = color ?? theme.colorScheme.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: Text(
        text,
        maxLines: 1,
        style: theme.textTheme.labelSmall?.copyWith(color: c),
      ),
    );
  }
}

/// One logged session: label, time span, length.
class SessionTile extends StatelessWidget {
  const SessionTile({
    super.key,
    required this.session,
    required this.label,
    this.onTap,
  });

  final FocusSession session;

  /// The session's label (null: none or deleted).
  final FocusLabel? label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    final name = labelName(l10n, label);
    final span =
        '${formatTime(context, session.start)} – '
        '${formatTime(context, session.end)}';
    final length = formatDuration(l10n, session.duration);
    return AppCard(
      onTap: onTap,
      semanticLabel: [
        name,
        span,
        length,
        if (!session.completed) l10n.partial,
      ].join(', '),
      padding: const EdgeInsets.symmetric(
        horizontal: Space.md,
        vertical: Space.sm,
      ),
      child: Row(
        children: [
          IconBubble(
            emoji: labelEmoji(label),
            color: brand.gradient.first,
            size: 42,
          ),
          const Gap(Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
                Wrap(
                  spacing: Space.xs,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      span,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (!session.completed)
                      TagPill(l10n.partial, color: brand.warning)
                    else if (session.manual)
                      TagPill(l10n.manualTag),
                  ],
                ),
              ],
            ),
          ),
          const Gap(Space.xs),
          Text(
            length,
            style: theme.textTheme.titleSmall?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: Motion.normal);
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

OverlayEntry? _confirmation;

/// How long a confirmation stays (fading in and out included).
const kConfirmationDuration = Duration(milliseconds: 2600);

/// "Session done ✓ Time for a break.": a short note at the top of the
/// screen that lets taps through and goes away by itself. (A toast at the
/// bottom sat on Start / Pause right when a phase ended, and took the tap.)
/// Screen readers hear it too.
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
