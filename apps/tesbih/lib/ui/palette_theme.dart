import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/palettes.dart';
import '../state/providers.dart';

final _themes = <(TesbihPalette, Brightness), ThemeData>{};

/// The shared theme rebuilt on [palette]'s seed and gradient (cached).
ThemeData paletteTheme(TesbihPalette palette, Brightness brightness) =>
    _themes[(palette, brightness)] ??= buildAppTheme(
      seed: palette.seed,
      gradient: palette.gradient,
      brightness: brightness,
    );

/// Applies the chosen palette to the app's own screens (the shared theme
/// is the brand look; core screens such as the paywall keep it). Light or
/// dark still follows the app's theme mode. Sheets and dialogs opened from
/// inside inherit it.
class PaletteTheme extends ConsumerWidget {
  const PaletteTheme({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = ref.watch(paletteProvider);
    // Both ends of the animation are built the same way (classic too: it
    // is the app theme), never the localized Theme.of — the two can't be
    // interpolated.
    return AnimatedTheme(
      data: paletteTheme(palette, Theme.of(context).brightness),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : Motion.slow,
      child: child,
    );
  }
}
