import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'edit_sheets.dart';
import 'water_wave.dart';
import 'widgets.dart';

class TodayPage extends ConsumerStatefulWidget {
  const TodayPage({super.key});

  @override
  ConsumerState<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends ConsumerState<TodayPage> {
  final _confetti = ConfettiController();
  DrinkType _drink = DrinkType.water;

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  Future<void> _add(int ml) async {
    final l10n = AppLocalizations.of(context);
    final profile = ref.read(currentProfileProvider);
    final before = ref.read(todayTotalProvider);
    final intake = await ref.read(waterRepositoryProvider).add(ml, _drink);
    Haptics.light();
    ref.track('intake_added', {'ml': ml, 'type': _drink.name});
    final after = before + intake.effectiveMl;
    if (before < profile.goalMl && after >= profile.goalMl && mounted) {
      _confetti.burst();
      Haptics.success();
      showToast(context, l10n.goalReachedToast);
      ref.track('goal_reached', {'goal': profile.goalMl});
      unawaited(
        Future<void>.delayed(const Duration(milliseconds: 1800)).then(
          (_) => ref
              .read(reviewServiceProvider)
              .maybeRequestReview(trigger: 'goal_reached'),
        ),
      );
    }
  }

  Future<void> _customAdd() async {
    final profile = ref.read(currentProfileProvider);
    final ml = await showAppSheet<int>(
      context,
      builder: (_) => CustomAmountSheet(unit: profile.unit),
    );
    // Closing the sheet without adding is no break for an ad.
    if (ml == null || ml <= 0) return;
    await _add(ml);
    await ref.read(adsServiceProvider).onAction('custom_add');
  }

  /// Long-press on a quick-add button: premium users pick their own size.
  Future<void> _customizeSize(int index) async {
    if (!ref.read(premiumUnlockedProvider)) {
      await context.push('/paywall?source=cup_sizes');
      return;
    }
    await showAppSheet<void>(
      context,
      builder: (_) => CupSizeSheet(index: index),
    );
  }

  Future<void> _editEntry(Intake intake) async {
    final l10n = AppLocalizations.of(context);
    final edited = await showAppSheet<Intake>(
      context,
      builder: (_) => EditIntakeSheet(
        intake: intake,
        unit: ref.read(currentProfileProvider).unit,
      ),
    );
    if (edited == null || !mounted) return;
    await ref.read(waterRepositoryProvider).update(edited);
    ref.track('intake_edited', {
      'ml': edited.ml,
      'time_changed': edited.at != intake.at,
    });
    if (mounted) showToast(context, l10n.entryUpdated);
  }

  Future<void> _pickDrink(DrinkType type) async {
    final unlocked = ref.read(drinksUnlockedProvider);
    if (type.free || unlocked) {
      setState(() => _drink = type);
      return;
    }
    final choice = await showAppSheet<String>(
      context,
      builder: (_) => const UnlockDrinksSheet(),
    );
    if (!mounted || choice == null) return;
    if (choice == 'paywall') {
      await ref.read(routerProvider).push('/paywall?source=drink_type');
    } else if (choice == 'unlocked') {
      setState(() => _drink = type);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final profile = ref.watch(currentProfileProvider);
    final total = ref.watch(todayTotalProvider);
    final entries = ref.watch(todayIntakesProvider);
    final unlocked = ref.watch(drinksUnlockedProvider);
    final today = ref.watch(todayProvider);
    final progress = total / profile.goalMl;
    final done = total >= profile.goalMl;
    String vol(int ml) => formatVolume(ml, profile.unit, locale);

    return ConfettiOverlay(
      controller: _confetti,
      child: AppPage(
        overline: DateFormat.MMMMEEEEd(locale).format(today),
        title: l10n.headline,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: Space.page),
            sliver: SliverList.list(
              children: [
                const Gap(Space.md),
                SizedBox(
                  height: 250,
                  child: WaterWave(
                    progress: progress,
                    colors: BrandTheme.of(context).gradient,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedCount(
                          value: (progress * 100).clamp(0, 999).round(),
                          format: (v) =>
                              NumberFormat.percentPattern(locale)
                                  .format(v / 100),
                          style: theme.textTheme.displayMedium?.copyWith(
                            color: progress > 0.55 ? Colors.white : null,
                          ),
                        ),
                        const Gap(Space.xs),
                        // Frosted pill keeps the labels readable wherever
                        // the wave surface happens to be.
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface.withValues(
                              alpha: 0.72,
                            ),
                            borderRadius: BorderRadius.circular(Radii.pill),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: Space.md,
                              vertical: Space.xs,
                            ),
                            child: Column(
                              children: [
                                Text(
                                  '${vol(total)} · ${l10n.ofGoal(vol(profile.goalMl))}',
                                  style: theme.textTheme.titleSmall,
                                ),
                                AnimatedSwitcher(
                                  duration: Motion.normal,
                                  child: Text(
                                    done
                                        ? l10n.goalReached
                                        : l10n.remaining(
                                            vol(profile.goalMl - total),
                                          ),
                                    key: ValueKey(done),
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ).animate().fadeIn(duration: Motion.slow).scaleXY(begin: 0.96),
                const Gap(Space.md),
                Row(
                  children: [
                    for (final (i, ml) in profile.quickSizes.indexed) ...[
                      if (i > 0) const Gap(Space.xs),
                      Expanded(
                        child:
                            QuickAddButton(
                                  label: vol(ml),
                                  emoji: _drink.emoji,
                                  onTap: () => _add(ml),
                                  onLongPress: () => _customizeSize(i),
                                )
                                .animate()
                                .fadeIn(delay: (60 * i).ms)
                                .slideY(begin: 0.2),
                      ),
                    ],
                    const Gap(Space.xs),
                    Expanded(
                      child: QuickAddButton(
                        label: l10n.custom,
                        icon: Icons.tune_rounded,
                        onTap: _customAdd,
                      ),
                    ),
                  ],
                ),
                // Discoverability for long-press customization; hidden once
                // the user has made the sizes their own.
                if (profile.customSizes.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: Space.xs),
                    child: Text(
                      l10n.quickAddHint,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                SectionHeader(l10n.drink),
                SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    children: [
                      for (final d in DrinkType.values)
                        Padding(
                          padding: const EdgeInsets.only(right: Space.xs),
                          child: ChoiceChip(
                            avatar: Text(d.emoji),
                            label: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(drinkName(l10n, d)),
                                if (!d.free && !unlocked) ...[
                                  const Gap(4),
                                  const Icon(Icons.lock_rounded, size: 14),
                                ],
                              ],
                            ),
                            selected: _drink == d,
                            onSelected: (_) => _pickDrink(d),
                          ),
                        ),
                    ],
                  ),
                ),
                if (!profile.goalPersonalized) ...[
                  const Gap(Space.md),
                  const GoalSetupCard(),
                ],
                SectionHeader(l10n.todayLog),
                if (entries.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(Space.lg),
                    child: Text(
                      l10n.emptyLog,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                else
                  AppCard(
                    padding: const EdgeInsets.symmetric(vertical: Space.xxs),
                    child: Column(
                      children: [
                        for (final e in entries)
                          IntakeTile(
                            key: ValueKey(e.id),
                            intake: e,
                            label: vol(e.ml),
                            name: drinkName(l10n, e.type),
                            onTap: () => _editEntry(e),
                            onDelete: () async {
                              await ref
                                  .read(waterRepositoryProvider)
                                  .remove(e.id);
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text(l10n.entryDeleted),
                                    action: SnackBarAction(
                                      label: l10n.undo,
                                      onPressed: () => ref
                                          .read(waterRepositoryProvider)
                                          .restore(e),
                                    ),
                                  ),
                                );
                            },
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
