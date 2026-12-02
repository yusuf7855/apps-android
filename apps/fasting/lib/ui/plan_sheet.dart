import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'format.dart';
import 'stat_grid.dart';

/// What the plan sheet returns: a plan to use, or a locked plan was tapped.
typedef PlanChoice = ({FastingPlan? plan, bool locked});

/// Opens the plan picker and applies the choice. Locked (premium) plans
/// lead to the paywall. A running fast takes over the new goal.
Future<void> pickPlan(BuildContext context, WidgetRef ref) async {
  final choice = await showAppSheet<PlanChoice>(
    context,
    builder: (_) => const PlanSheet(),
  );
  if (choice == null || !context.mounted) return;
  if (choice.locked) {
    await context.push('/paywall?source=plan');
    return;
  }
  final plan = choice.plan!;
  final l10n = AppLocalizations.of(context);
  final repo = ref.read(fastingRepositoryProvider);
  final profile = ref.read(currentProfileProvider);
  final running = ref.read(runningFastProvider);
  ref.track('plan_change', {'plan': plan.id});
  Haptics.success();
  await repo.saveProfile(
    profile.copyWith(
      planId: plan.id,
      customHours: plan.isCustom ? plan.fastHours : null,
    ),
  );
  if (running != null && running.targetMinutes != plan.fastHours * 60) {
    await repo.save(
      running.copyWith(targetMinutes: plan.fastHours * 60, plan: plan.id),
    );
  }
  if (context.mounted) showToast(context, l10n.planChangedToast(plan.label));
}

class PlanSheet extends ConsumerStatefulWidget {
  const PlanSheet({super.key});

  @override
  ConsumerState<PlanSheet> createState() => _PlanSheetState();
}

class _PlanSheetState extends ConsumerState<PlanSheet> {
  late int _customHours = ref.read(currentProfileProvider).customHours;
  late bool _customOpen = ref.read(activePlanProvider).isCustom;

  void _pick(FastingPlan plan) {
    if (!ref.read(planUnlockedProvider(plan.id))) {
      Navigator.of(context).pop((plan: null, locked: true));
      return;
    }
    Navigator.of(context).pop((plan: plan, locked: false));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final active = ref.watch(activePlanProvider);
    final customUnlocked = ref.watch(planUnlockedProvider(kCustomPlanId));
    // Text width inside a card (bottom sheets are at most 640 wide; less
    // the card's padding, its 1 px border and a little rounding room):
    // long single words shrink to fit it rather than break.
    final sheet = math.min(MediaQuery.sizeOf(context).width, 640.0);
    const cardInset = 2 * Space.md + 2 + 4;
    final cardText = (sheet - 2 * Space.lg - Space.sm) / 2 - cardInset;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.choosePlan,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const Gap(Space.md),
            // Rows as tall as their tallest card: a fixed-ratio grid cut
            // the plan details off at large text sizes.
            StatGrid(
              children: [
                for (final (i, plan) in kPresetPlans.indexed)
                  _PlanCard(
                        title: plan.label,
                        subtitle: planTagline(l10n, plan),
                        detail: planSummary(l10n, plan),
                        selected: !active.isCustom && active.id == plan.id,
                        locked: !ref.watch(planUnlockedProvider(plan.id)),
                        textWidth: cardText,
                        onTap: () => _pick(plan),
                      )
                      .animate()
                      .fadeIn(delay: Motion.stagger * i)
                      .slideY(begin: 0.1),
              ],
            ),
            const Gap(Space.sm),
            _PlanCard(
              title: l10n.planCustom,
              subtitle: l10n.planCustomDesc,
              detail: _customOpen && customUnlocked
                  ? planSummary(
                      l10n,
                      planFor(kCustomPlanId, customHours: _customHours),
                    )
                  : l10n.stageRange(kMinCustomHours, kMaxCustomHours),
              selected: active.isCustom || _customOpen,
              locked: !customUnlocked,
              textWidth: sheet - 2 * Space.lg - cardInset,
              onTap: () {
                if (!customUnlocked) {
                  _pick(planFor(kCustomPlanId));
                  return;
                }
                setState(() => _customOpen = true);
              },
            ),
            AnimatedSize(
              duration: Motion.normal,
              curve: Motion.standard,
              child: _customOpen && customUnlocked
                  ? Padding(
                      padding: const EdgeInsets.only(top: Space.md),
                      child: Column(
                        children: [
                          Text(
                            l10n.fastHoursLabel(_customHours),
                            style: theme.textTheme.headlineSmall,
                          ),
                          Slider(
                            value: _customHours.toDouble(),
                            min: kMinCustomHours.toDouble(),
                            max: kMaxCustomHours.toDouble(),
                            divisions: kMaxCustomHours - kMinCustomHours,
                            label: l10n.hoursShort(_customHours),
                            onChanged: (v) {
                              if (v.round() == _customHours) return;
                              Haptics.selection();
                              setState(() => _customHours = v.round());
                            },
                          ),
                          GradientButton(
                            label: l10n.usePlan,
                            icon: Icons.check_rounded,
                            onPressed: () => _pick(
                              planFor(kCustomPlanId, customHours: _customHours),
                            ),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.subtitle,
    required this.detail,
    required this.selected,
    required this.locked,
    required this.textWidth,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String detail;
  final bool selected;
  final bool locked;

  /// Width of the card's text, for [WholeWordsText].
  final double textWidth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    final onColor = selected ? Colors.white : theme.colorScheme.onSurface;
    final subColor = selected
        ? Colors.white.withValues(alpha: 0.85)
        : theme.colorScheme.onSurfaceVariant;
    return AppCard(
      onTap: onTap,
      semanticLabel: '$title, $subtitle',
      gradient: selected ? brand.linearGradient : null,
      padding: const EdgeInsets.symmetric(
        horizontal: Space.md,
        vertical: Space.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge?.copyWith(color: onColor),
                ),
              ),
              if (locked)
                Icon(Icons.lock_rounded, size: 16, color: subColor)
              else if (selected)
                const Icon(
                  Icons.check_circle_rounded,
                  size: 18,
                  color: Colors.white,
                ),
            ],
          ),
          WholeWordsText(
            subtitle,
            maxWidth: textWidth,
            style: theme.textTheme.labelLarge?.copyWith(color: onColor),
          ),
          Text(
            detail,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(color: subColor),
          ),
        ],
      ),
    );
  }
}
