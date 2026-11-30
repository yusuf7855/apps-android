import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';

String drinkName(AppLocalizations l10n, DrinkType d) => switch (d) {
  DrinkType.water => l10n.drinkWater,
  DrinkType.tea => l10n.drinkTea,
  DrinkType.coffee => l10n.drinkCoffee,
  DrinkType.juice => l10n.drinkJuice,
  DrinkType.milk => l10n.drinkMilk,
  DrinkType.sparkling => l10n.drinkSparkling,
};

class QuickAddButton extends StatelessWidget {
  const QuickAddButton({
    super.key,
    required this.label,
    required this.onTap,
    this.onLongPress,
    this.emoji,
    this.icon,
  });

  final String label;
  final String? emoji;
  final IconData? icon;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      onLongPress: onLongPress,
      semanticLabel: label,
      padding: const EdgeInsets.symmetric(vertical: Space.md, horizontal: 4),
      child: Column(
        children: [
          if (emoji != null)
            Text(emoji!, style: const TextStyle(fontSize: 22))
          else
            Icon(icon, color: theme.colorScheme.primary),
          const Gap(Space.xxs),
          FittedBox(
            child: Text(label, style: theme.textTheme.labelLarge, maxLines: 1),
          ),
        ],
      ),
    );
  }
}

class IntakeTile extends StatelessWidget {
  const IntakeTile({
    super.key,
    required this.intake,
    required this.label,
    required this.name,
    required this.onDelete,
    this.onTap,
  });

  final Intake intake;
  final String label;
  final String name;
  final VoidCallback onDelete;

  /// Opens the editor (amount and time).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final time = DateFormat.Hm(Localizations.localeOf(context).toLanguageTag())
        .format(intake.at);
    return Dismissible(
      key: ValueKey('dismiss-${intake.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: Space.lg),
        color: theme.colorScheme.error.withValues(alpha: 0.12),
        child: Icon(Icons.delete_rounded, color: theme.colorScheme.error),
      ),
      // Own Material so the tap ripple paints above the card's background.
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
          onTap: onTap,
          leading: IconBubble(
            emoji: intake.type.emoji,
            color: theme.colorScheme.primary,
            size: 40,
          ),
          title: Text(label),
          subtitle: Text('$name · $time'),
          trailing: IconButton(
            tooltip: CoreLocalizations.of(context).commonDelete,
            icon: const Icon(Icons.close_rounded),
            onPressed: onDelete,
          ),
        ),
      ),
    );
  }
}

/// Slider sheet for a custom amount; returns ml.
class CustomAmountSheet extends StatefulWidget {
  const CustomAmountSheet({super.key, required this.unit});

  final VolumeUnit unit;

  @override
  State<CustomAmountSheet> createState() => _CustomAmountSheetState();
}

class _CustomAmountSheetState extends State<CustomAmountSheet> {
  double _ml = 300;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final label = formatVolume(_ml.round(), widget.unit, locale);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.custom, style: theme.textTheme.titleLarge),
            const Gap(Space.lg),
            Text(label, style: theme.textTheme.displaySmall),
            Slider(
              value: _ml,
              min: 50,
              max: 1500,
              divisions: 29,
              label: label,
              onChanged: (v) {
                Haptics.selection();
                setState(() => _ml = v);
              },
            ),
            const Gap(Space.md),
            GradientButton(
              label: l10n.addAmount(label),
              icon: Icons.add_rounded,
              onPressed: () => Navigator.of(context).pop(_ml.round()),
            ),
          ],
        ),
      ),
    );
  }
}

/// Offered when tapping a locked drink: Premium or a rewarded ad (24 h).
class UnlockDrinksSheet extends ConsumerStatefulWidget {
  const UnlockDrinksSheet({super.key});

  @override
  ConsumerState<UnlockDrinksSheet> createState() => _UnlockDrinksSheetState();
}

class _UnlockDrinksSheetState extends ConsumerState<UnlockDrinksSheet> {
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final core = CoreLocalizations.of(context);
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🍵☕🧃🥛', style: TextStyle(fontSize: 40)),
            const Gap(Space.md),
            Text(l10n.lockedDrink, style: theme.textTheme.titleLarge),
            const Gap(Space.xl),
            GradientButton(
              label: core.settingsPremiumTitle,
              icon: Icons.workspace_premium_rounded,
              onPressed: () => Navigator.of(context).pop('paywall'),
            ),
            const Gap(Space.sm),
            OutlinedButton.icon(
              onPressed: _loading
                  ? null
                  : () async {
                      setState(() => _loading = true);
                      final earned = await ref
                          .read(adsServiceProvider)
                          .showRewarded('drinks_24h');
                      if (!context.mounted) return;
                      setState(() => _loading = false);
                      if (!earned) {
                        showToast(context, core.adsNotReady);
                        return;
                      }
                      await ref
                          .read(drinksUnlockedProvider.notifier)
                          .unlockForADay();
                      ref.track('rewarded_drinks_unlocked');
                      if (!context.mounted) return;
                      showToast(context, l10n.drinksUnlocked);
                      Navigator.of(context).pop('unlocked');
                    },
              icon: const Icon(Icons.play_circle_rounded),
              label: Text(l10n.unlockDrinks),
            ),
          ],
        ),
      ),
    );
  }
}

/// Weight-based goal suggestion shown until the user personalizes the goal.
class GoalSetupCard extends ConsumerWidget {
  const GoalSetupCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.md),
      child: AppCard(
        onTap: () =>
            showAppSheet<void>(context, builder: (_) => const GoalSheet()),
        child: Row(
          children: [
            const Text('🎯', style: TextStyle(fontSize: 28)),
            const Gap(Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.goalCalcTitle, style: theme.textTheme.titleSmall),
                  Text(l10n.goalCalcBody, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }
}

class GoalSheet extends ConsumerStatefulWidget {
  const GoalSheet({super.key});

  @override
  ConsumerState<GoalSheet> createState() => _GoalSheetState();
}

class _GoalSheetState extends ConsumerState<GoalSheet> {
  double _weight = 70;
  bool _active = false;
  late int _goal = ref.read(currentProfileProvider).goalMl;
  bool _manual = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final profile = ref.watch(currentProfileProvider);
    final suggestion = suggestGoalMl(weightKg: _weight, active: _active);
    final goal = _manual ? _goal : suggestion;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.goalCalcTitle, style: theme.textTheme.titleLarge),
            const Gap(Space.xs),
            Text(l10n.goalCalcBody, style: theme.textTheme.bodySmall),
            const Gap(Space.lg),
            Text(
              '${l10n.weight}: ${_weight.round()} kg',
              style: theme.textTheme.titleSmall,
            ),
            Slider(
              value: _weight,
              min: 35,
              max: 150,
              divisions: 115,
              onChanged: (v) => setState(() {
                _weight = v;
                _manual = false;
              }),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.active),
              value: _active,
              onChanged: (v) => setState(() {
                _active = v;
                _manual = false;
              }),
            ),
            const Gap(Space.sm),
            Center(
              child: Text(
                l10n.suggested(formatVolume(goal, profile.unit, locale)),
                style: theme.textTheme.headlineSmall,
              ),
            ),
            Slider(
              value: goal.toDouble(),
              min: 1000,
              max: 5000,
              divisions: 80,
              onChanged: (v) => setState(() {
                _manual = true;
                _goal = (v / 50).round() * 50;
              }),
            ),
            const Gap(Space.md),
            GradientButton(
              label: l10n.useGoal,
              icon: Icons.check_rounded,
              onPressed: () async {
                await ref
                    .read(waterRepositoryProvider)
                    .saveProfile(
                      profile.copyWith(goalMl: goal, goalPersonalized: true),
                    );
                ref.track('goal_set', {'goal': goal, 'manual': _manual});
                if (context.mounted) Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
