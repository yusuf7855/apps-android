import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers.dart';
import '../theme/tokens.dart';
import 'aurora_background.dart';
import 'status_bar_scrim.dart';

/// Standard screen: aurora background, large animated title, slivers.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    this.title,
    this.overline,
    this.leading,
    this.actions = const [],
    required this.slivers,
    this.floatingActionButton,
    this.bottom,
    this.controller,
  });

  final String? title;

  /// Small text above the title (e.g. today's date).
  final String? overline;
  final Widget? leading;
  final List<Widget> actions;
  final List<Widget> slivers;
  final Widget? floatingActionButton;

  /// Pinned under the content (e.g. a banner ad).
  final Widget? bottom;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottom,
      body: AuroraBackground(
        // The platform's own physics: clamped with a stretch on Android,
        // bouncing on iOS. (Forced bouncing let an Android page be dragged
        // far off screen.)
        child: CustomScrollView(
          controller: controller,
          slivers: [
            // The status bar's height, with a background once content
            // scrolls under it (never a title on top of the clock).
            const SliverStatusBarScrim(),
            SliverSafeArea(
              top: false,
              bottom: false,
              sliver: SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Space.page,
                    Space.sm,
                    Space.page - 4,
                    Space.xs,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (leading != null) ...[leading!, const Gap(Space.sm)],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (overline != null)
                              Text(
                                overline!,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            if (title != null)
                              Text(
                                title!,
                                style: theme.textTheme.headlineMedium,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                      ...actions,
                    ],
                  ).animate().fadeIn(duration: Motion.slow).slideY(begin: 0.15),
                ),
              ),
            ),
            ...slivers,
            const SliverToBoxAdapter(child: SizedBox(height: 120)),
          ],
        ),
      ),
    );
  }
}

/// Banner slot that disappears for premium users.
class BannerAdSlot extends ConsumerWidget {
  const BannerAdSlot({super.key, required this.placement});

  final String placement;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(premiumProvider)) return const SizedBox.shrink();
    // heightFactor: 1 → as tall as the ad (Center would expand to fill
    // the whole screen when used as a Scaffold's bottomNavigationBar).
    return SafeArea(
      top: false,
      child: Align(
        heightFactor: 1,
        child: ref.read(adsServiceProvider).banner(placement),
      ),
    );
  }
}
