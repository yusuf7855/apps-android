import 'dart:async';
import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter/semantics.dart' show SemanticsService;
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/money.dart';
import '../l10n/gen/app_localizations.dart';
import 'format.dart';

/// An amount that counts up to [minor] (whole units while it moves, the
/// exact amount when it lands).
class MoneyCount extends StatelessWidget {
  const MoneyCount({
    super.key,
    required this.minor,
    required this.money,
    this.style,
  });

  final int minor;
  final Money money;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: AnimatedCount(
        value: minor,
        style: style,
        format: (v) => v == minor
            ? money.format(minor)
            : money.format((v / money.scale).round() * money.scale),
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
  const TileRows({super.key, required this.tiles});

  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var row = 0; row < tiles.length; row += 2) ...[
          if (row > 0) const Gap(Space.sm),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final i in [row, row + 1]) ...[
                  if (i > row) const Gap(Space.sm),
                  Expanded(
                    child: i < tiles.length
                        ? tiles[i]
                              .animate()
                              .fadeIn(delay: (50 * i).ms)
                              .slideY(begin: 0.1)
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

/// A category's emoji on its colour.
class CategoryBubble extends StatelessWidget {
  const CategoryBubble({super.key, required this.category, this.size = 42});

  final Category category;
  final double size;

  @override
  Widget build(BuildContext context) => IconBubble(
    emoji: category.emoji,
    color: Color(category.color),
    size: size,
  );
}

/// A pill with a category's emoji and name (the add screen's picker).
class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.emoji,
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String emoji;
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  /// Shown instead of the emoji (e.g. "+" on the add chip).
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brand = BrandTheme.of(context);
    return Semantics(
      selected: selected,
      child: Pressable(
        onTap: onTap,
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
            color: selected
                ? color.withValues(alpha: 0.2)
                : scheme.surfaceContainer,
            border: Border.all(
              color: selected ? color : brand.cardBorder,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null)
                Icon(icon, size: 18, color: scheme.primary)
              else
                Text(
                  emoji,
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

/// One expense or income: category, note, amount.
class EntryTile extends StatelessWidget {
  const EntryTile({
    super.key,
    required this.entry,
    required this.category,
    required this.money,
    this.onTap,
  });

  final Entry entry;

  /// The expense's category (unused for income).
  final Category category;
  final Money money;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    final income = entry.isIncome;
    final name = income ? l10n.income : categoryName(l10n, category);
    final amount = income
        ? '+${money.format(entry.amount)}'
        : money.format(entry.amount);
    return AppCard(
      onTap: onTap,
      semanticLabel: [name, if (entry.hasNote) entry.note, amount].join(', '),
      padding: const EdgeInsets.symmetric(
        horizontal: Space.md,
        vertical: Space.sm,
      ),
      child: Row(
        children: [
          IconBubble(
            emoji: income ? kIncomeEmoji : category.emoji,
            color: Color(income ? kIncomeColor : category.color),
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
                if (entry.hasNote)
                  Text(
                    entry.note,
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
          Text(
            amount,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: income ? brand.success : null,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Today · ₺245" above a day's entries.
class DayHeader extends StatelessWidget {
  const DayHeader({
    super.key,
    required this.day,
    required this.today,
    required this.money,
  });

  final EntryDay day;
  final DateTime today;
  final Money money;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    final spent = day.spent;
    final income = day.income;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Space.xxs,
        Space.lg,
        Space.xxs,
        Space.xs,
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: Space.sm,
        runSpacing: 2,
        children: [
          Text(
            dayLabel(context, day.day, today),
            style: theme.textTheme.titleMedium,
          ),
          Text.rich(
            TextSpan(
              children: [
                if (income > 0)
                  TextSpan(
                    text: '+${money.format(income)}',
                    style: TextStyle(color: brand.success),
                  ),
                if (income > 0 && spent > 0) const TextSpan(text: ' · '),
                if (spent > 0 || income == 0)
                  TextSpan(text: money.format(spent)),
              ],
            ),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

OverlayEntry? _confirmation;

/// How long a confirmation stays (fading in and out included).
const kConfirmationDuration = Duration(milliseconds: 2400);

/// "Coffee · ₺45 added": a short note at the top of the screen that lets
/// taps through and goes away by itself. (A toast at the bottom sat on the
/// newest entries, right where the add button is, and blocked them.)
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
    final brand = BrandTheme.of(context);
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
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 20,
                          color: brand.success,
                        ),
                        const Gap(Space.xs),
                        Flexible(
                          child: Text(
                            widget.message,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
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
      ),
    );
  }
}

/// The core's [ProgressRing] with its screen-reader value in the
/// language's percent format (`%63` in Turkish; the ring itself always
/// says `63%`).
class PercentRing extends StatelessWidget {
  const PercentRing({
    super.key,
    required this.progress,
    this.size = 120,
    this.stroke = 12,
    this.colors,
    this.child,
  });

  final double progress;
  final double size;
  final double stroke;
  final List<Color>? colors;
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

/// Briefly lights up a row that was just added, so the eye finds it.
class SavedFlash extends StatelessWidget {
  const SavedFlash({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final color = BrandTheme.of(context).gradient.first;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1, end: 0),
      duration: const Duration(milliseconds: 1800),
      curve: const Interval(0.3, 1, curve: Curves.easeOut),
      builder: (context, t, child) => DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: Radii.lgAll,
          border: Border.all(color: color.withValues(alpha: 0.9 * t), width: 2),
          color: color.withValues(alpha: 0.12 * t),
        ),
        child: child,
      ),
      child: child,
    );
  }
}

/// [showAppSheet], first putting away a toast that would cover the
/// sheet's bottom button (toasts show in the shell, above its tabs).
Future<T?> openSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
  return showAppSheet<T>(context, builder: builder);
}

/// A thin bar filling to [value] (0–1; past 1 it turns to the warning
/// colour).
class ThinBar extends StatelessWidget {
  const ThinBar({
    super.key,
    required this.value,
    required this.color,
    this.height = 8,
    this.delay = 0,
  });

  final double value;
  final Color color;
  final double height;

  /// 0–1: how late in the animation this bar starts (staggered lists).
  final double delay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final over = value > 1;
    final fill = over ? BrandTheme.of(context).warning : color;
    final radius = BorderRadius.circular(height / 2);
    // No LayoutBuilder: in long lazy lists it rebuilds during layout and
    // fights the viewport's scroll corrections.
    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.07),
              borderRadius: radius,
            ),
          ),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
            duration: Motion.slower,
            curve: Interval(math.min(0.5, delay), 1, curve: Motion.emphasized),
            builder: (context, f, _) => FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              // A sliver of colour even for the smallest share.
              widthFactor: value <= 0 ? 0 : math.max(f, 0.015),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: radius,
                  gradient: LinearGradient(
                    colors: [fill.withValues(alpha: 0.75), fill],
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
