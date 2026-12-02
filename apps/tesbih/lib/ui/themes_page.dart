import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/palettes.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'format.dart';
import 'palette_theme.dart';
import 'widgets.dart';

/// The looks: the free rose-gold one and the premium bead themes, each
/// previewed in the current brightness.
class ThemesPage extends ConsumerWidget {
  const ThemesPage({super.key});

  Future<void> _pick(
    BuildContext context,
    WidgetRef ref,
    TesbihPalette p,
  ) async {
    if (!p.free && !ref.read(premiumUnlockedProvider)) {
      ref.track('theme_locked', {'theme': p.name});
      await context.push('/paywall?source=themes');
      return;
    }
    Haptics.selection();
    final repo = ref.read(tesbihRepositoryProvider);
    await repo.saveProfile(ref.read(profileProvider).copyWith(palette: p));
    ref.track('theme_set', {'theme': p.name});
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final current = ref.watch(paletteProvider);
    final premium = ref.watch(premiumUnlockedProvider);
    return AppPage(
      title: l10n.themesTitle,
      leading: CircleIconButton(
        icon: Icons.arrow_back_rounded,
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        onPressed: () =>
            context.canPop() ? context.pop() : context.go('/settings'),
      ),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  // "…come with Premium" only where premium can be bought
                  // and isn't owned (no payments: every theme is open).
                  ref.watch(premiumAvailableProvider) &&
                          !ref.watch(premiumProvider)
                      ? '${l10n.themesBody} ${l10n.themesPremiumNote}'
                      : l10n.themesBody,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const Gap(Space.md),
                LayoutBuilder(
                  builder: (context, c) {
                    final columns = c.maxWidth >= 560 ? 3 : 2;
                    final width =
                        (c.maxWidth - Space.sm * (columns - 1)) / columns;
                    return Wrap(
                      spacing: Space.sm,
                      runSpacing: Space.sm,
                      children: [
                        for (final p in TesbihPalette.values)
                          SizedBox(
                            width: width,
                            child: _PaletteCard(
                              palette: p,
                              selected: p == current,
                              locked: !p.free && !premium,
                              onTap: () => _pick(context, ref, p),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PaletteCard extends StatelessWidget {
  const _PaletteCard({
    required this.palette,
    required this.selected,
    required this.locked,
    required this.onTap,
  });

  final TesbihPalette palette;
  final bool selected;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final base = Theme.of(context);
    // Each card is drawn in its own palette.
    final theme = palette == TesbihPalette.classic
        ? paletteTheme(TesbihPalette.classic, base.brightness)
        : paletteTheme(palette, base.brightness);
    final scheme = theme.colorScheme;
    return Theme(
      data: theme,
      child: AppCard(
        key: ValueKey('palette-${palette.name}'),
        semanticLabel: paletteName(l10n, palette),
        onTap: onTap,
        color: scheme.surfaceContainerLow,
        padding: const EdgeInsets.all(Space.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1.25,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: Radii.mdAll,
                  gradient: LinearGradient(
                    colors: [
                      for (final c in palette.gradient)
                        c.withValues(alpha: 0.16),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: PercentRing(
                    progress: 0.7,
                    size: 72,
                    stroke: 8,
                    colors: palette.gradient,
                    child: Text(
                      '23',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const Gap(Space.sm),
            Row(
              children: [
                Expanded(
                  child: Text(
                    paletteName(l10n, palette),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                if (selected)
                  Icon(Icons.check_circle_rounded, color: scheme.primary)
                else if (locked)
                  Icon(
                    Icons.lock_rounded,
                    size: 18,
                    color: scheme.onSurfaceVariant,
                  ),
              ],
            ),
            if (selected)
              Text(l10n.themeInUse, style: theme.textTheme.bodySmall)
            else if (locked)
              const Align(
                alignment: AlignmentDirectional.centerStart,
                child: PremiumBadge(),
              )
            else
              const SizedBox(height: 18),
          ],
        ),
      ),
    );
  }
}
