import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import 'city_picker.dart';
import 'sky.dart';

/// First run (after the welcome slides): the city is the first and only
/// question. Everything works without location access.
class SetupView extends ConsumerWidget {
  const SetupView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(Radii.xl),
              ),
              child: SkyBackground(
                phase: 0.2,
                showSunAndMoon: false,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      Space.page,
                      Space.xxl,
                      Space.page,
                      Space.xl,
                    ),
                    child:
                        Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.setupTitle,
                                  style: theme.textTheme.headlineMedium
                                      ?.copyWith(color: Colors.white),
                                ),
                                const Gap(Space.xs),
                                Text(
                                  l10n.setupBody,
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.9),
                                  ),
                                ),
                              ],
                            )
                            .animate()
                            .fadeIn(duration: Motion.slow)
                            .slideY(begin: 0.1),
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              Space.page,
              Space.lg,
              Space.page,
              Space.xxl,
            ),
            sliver: SliverToBoxAdapter(
              child: CityPickerBody(shrinkWrap: true, onPicked: (_) {}),
            ),
          ),
        ],
      ),
    );
  }
}
