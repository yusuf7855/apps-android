import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/calc/prayer_times.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'format.dart';
import 'widgets.dart';

/// Minute offsets per time (−10…+10), e.g. to follow the local mosque.
class AdjustmentsPage extends ConsumerWidget {
  const AdjustmentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final calc = ref.watch(profileProvider.select((p) => p.calc));
    final calculator = ref.watch(calculatorProvider);
    final today = ref.watch(todayTimesProvider);
    Future<void> set(Prayer p, int v) => ref
        .read(prayerActionsProvider)
        .setCalc(calc.copyWith(adjustments: {...calc.adjustments, p: v}));
    return SecondaryPage(
      title: l10n.settingsAdjustments,
      placement: 'adjustments',
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          sliver: SliverList.list(
            children: [
              Text(l10n.adjustmentsHint, style: theme.textTheme.bodyMedium),
              const Gap(Space.md),
              AppCard(
                padding: const EdgeInsets.symmetric(vertical: Space.xs),
                child: Column(
                  children: [
                    for (final p in Prayer.values)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Space.md,
                          vertical: Space.xxs,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              prayerIcon(p),
                              color: theme.colorScheme.primary,
                            ),
                            const Gap(Space.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    prayerName(l10n, p),
                                    style: theme.textTheme.titleSmall,
                                  ),
                                  if (today != null && calculator != null)
                                    Text(
                                      formatClock(
                                        context,
                                        calculator.local(today[p]),
                                      ),
                                      style: theme.textTheme.bodySmall,
                                    ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: l10n.adjustLess,
                              onPressed: calc.adjustment(p) <= -10
                                  ? null
                                  : () => set(p, calc.adjustment(p) - 1),
                              icon: const Icon(Icons.remove_circle_outline),
                            ),
                            SizedBox(
                              width: 44,
                              child: Text(
                                calc.adjustment(p) > 0
                                    ? '+${calc.adjustment(p)}'
                                    : '${calc.adjustment(p)}',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: l10n.adjustMore,
                              onPressed: calc.adjustment(p) >= 10
                                  ? null
                                  : () => set(p, calc.adjustment(p) + 1),
                              icon: const Icon(Icons.add_circle_outline),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const Gap(Space.md),
              if (calc.adjustments.values.any((v) => v != 0))
                OutlinedButton(
                  onPressed: () => ref
                      .read(prayerActionsProvider)
                      .setCalc(calc.copyWith(adjustments: const {})),
                  child: Text(l10n.adjustReset),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
