import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// The status-bar style (icon brightness) for [brightness] of what is
/// under the status bar: dark icons on a light page, light on a dark one.
SystemUiOverlayStyle statusBarStyleFor(Brightness brightness) =>
    (brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark)
        .copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarContrastEnforced: false,
        );

/// The status bar's own strip at the top of an edge-to-edge page: while
/// [covered] (content scrolled under it) it gets the page's background,
/// softly blurred, so a title never sits on top of the clock. The icons
/// follow the theme; [idleStyle] overrides them while nothing is under the
/// bar (a page that starts with a dark header wants light icons there).
/// Put it at the top of a Stack over the scroll view, or use
/// [SliverStatusBarScrim] as a scroll view's first sliver.
class StatusBarScrim extends StatelessWidget {
  const StatusBarScrim({super.key, required this.covered, this.idleStyle});

  final bool covered;
  final SystemUiOverlayStyle? idleStyle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final height = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: covered || idleStyle == null
          ? statusBarStyleFor(theme.brightness)
          : idleStyle!,
      child: ClipRect(
        child: AnimatedSwitcher(
          duration: Motion.fast,
          child: covered
              ? BackdropFilter(
                  key: const ValueKey('status-bar-scrim'),
                  filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                  child: ColoredBox(
                    color: theme.scaffoldBackgroundColor.withValues(
                      alpha: 0.86,
                    ),
                    child: SizedBox(height: height, width: double.infinity),
                  ),
                )
              : SizedBox(height: height, width: double.infinity),
        ),
      ),
    );
  }
}

/// [StatusBarScrim] as the first sliver of a page: keeps the status bar's
/// height free (pinned) and covers it once content scrolls beneath.
class SliverStatusBarScrim extends StatelessWidget {
  const SliverStatusBarScrim({super.key, this.idleStyle});

  final SystemUiOverlayStyle? idleStyle;

  @override
  Widget build(BuildContext context) => SliverPersistentHeader(
    pinned: true,
    delegate: _ScrimDelegate(
      height: MediaQuery.paddingOf(context).top,
      idleStyle: idleStyle,
    ),
  );
}

class _ScrimDelegate extends SliverPersistentHeaderDelegate {
  _ScrimDelegate({required this.height, required this.idleStyle});

  final double height;
  final SystemUiOverlayStyle? idleStyle;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) =>
      StatusBarScrim(
        covered: overlaps || shrinkOffset > 0,
        idleStyle: idleStyle,
      );

  @override
  bool shouldRebuild(_ScrimDelegate old) =>
      old.height != height || old.idleStyle != idleStyle;
}
