import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/money.dart';
import '../data/period.dart';
import '../l10n/gen/app_localizations.dart';
import '../services/notification_access.dart';
import '../state/providers.dart';
import 'format.dart';
import 'keypad.dart';
import 'widgets.dart';

/// Asks for the monthly budget and saves it.
Future<void> editMonthlyBudget(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final budget = await showAmountSheet(
    context,
    title: l10n.monthlyBudget,
    hint: l10n.budgetSheetHint,
    initial: ref.read(profileProvider).budget,
    clearLabel: l10n.removeBudget,
  );
  if (budget == null) return;
  final repo = ref.read(budgetRepositoryProvider);
  await repo.ensureCurrency(ref.read(deviceCurrencyProvider));
  await repo.saveProfile(ref.read(profileProvider).copyWith(budget: budget));
  ref.track('budget_set', {'has_budget': budget > 0});
}

/// Budget rows injected into the shared settings screen: currency,
/// monthly budget, the day the month starts, income-based "left" and the
/// evening reminder.
class BudgetSettingsSection extends ConsumerWidget {
  const BudgetSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final profile = ref.watch(profileProvider);
    final currency = ref.watch(currencyProvider);
    final money = moneyOf(context, ref);
    final repo = ref.read(budgetRepositoryProvider);
    final value = theme.textTheme.titleMedium;
    final time = formatMinutes(context, profile.reminderMinutes);
    // On only with notifications allowed: turned off in the system
    // settings, the switch shows off and says why.
    final allowed = ref.watch(notificationsAllowedProvider).value ?? true;
    final reminderOn = profile.reminderOn && allowed;

    Future<void> save(BudgetProfile Function(BudgetProfile p) update) async {
      await repo.ensureCurrency(ref.read(deviceCurrencyProvider));
      await repo.saveProfile(update(ref.read(profileProvider)));
    }

    Future<void> pickTime() async {
      final picked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(
          hour: profile.reminderMinutes ~/ 60,
          minute: profile.reminderMinutes % 60,
        ),
      );
      if (picked == null) return;
      await save(
        (p) => p.copyWith(reminderMinutes: picked.hour * 60 + picked.minute),
      );
    }

    return SettingsGroup(
      title: l10n.budgetSection,
      children: [
        SettingsTile(
          icon: Icons.payments_rounded,
          color: const Color(0xFF10B981),
          title: l10n.currency,
          trailing: _Trailing(
            Text('${kCurrencyFlags[currency] ?? ''} $currency', style: value),
          ),
          onTap: () async {
            final code = await openSheet<String>(
              context,
              builder: (_) => CurrencySheet(selected: currency),
            );
            if (code == null || code == currency) return;
            await repo.changeCurrency(code);
            ref.track('currency_changed', {'currency': code});
          },
        ),
        SettingsTile(
          icon: Icons.savings_rounded,
          color: const Color(0xFF0F766E),
          title: l10n.monthlyBudget,
          // Counting down from income, the budget only stands in for a
          // month without any.
          subtitle: profile.incomeBased
              ? l10n.monthlyBudgetFallbackSub
              : l10n.monthlyBudgetSub,
          trailing: _Trailing(
            Text(
              profile.hasBudget ? money.format(profile.budget) : l10n.none,
              style: value,
            ),
          ),
          onTap: () => editMonthlyBudget(context, ref),
        ),
        SettingsTile(
          icon: Icons.event_repeat_rounded,
          color: const Color(0xFF6366F1),
          title: l10n.startDay,
          subtitle: l10n.startDaySub,
          trailing: _Trailing(
            Text(l10n.startDayValue(profile.startDay), style: value),
          ),
          onTap: () async {
            final day = await openSheet<int>(
              context,
              builder: (_) => StartDaySheet(initial: profile.startDay),
            );
            if (day == null || day == ref.read(profileProvider).startDay) {
              return;
            }
            ref.track('start_day_changed', {'day': day});
            await save((p) => p.copyWith(startDay: day));
          },
        ),
        SettingsSwitchTile(
          icon: Icons.trending_up_rounded,
          color: const Color(0xFF22C55E),
          title: l10n.incomeBased,
          subtitle: l10n.incomeBasedSub,
          value: profile.incomeBased,
          onChanged: (v) {
            ref.track('income_based_toggle', {'on': v});
            save((p) => p.copyWith(incomeBased: v));
          },
        ),
        SettingsSwitchTile(
          icon: Icons.notifications_active_rounded,
          color: const Color(0xFFF59E0B),
          title: l10n.reminder,
          subtitle: profile.reminderOn && !allowed
              ? l10n.reminderBlocked
              : l10n.reminderSub(time),
          value: reminderOn,
          onChanged: (v) async {
            if (v && !await allowNotificationsForReminder(context, ref)) {
              return;
            }
            ref.track('reminder_toggle', {'on': v});
            await save((p) => p.copyWith(reminderOn: v));
          },
        ),
        if (reminderOn)
          SettingsTile(
            icon: Icons.schedule_rounded,
            color: const Color(0xFF0EA5E9),
            title: l10n.reminderTime,
            trailing: Text(time, style: value),
            onTap: pickTime,
          ),
      ],
    );
  }
}

/// A settings value that shrinks to fit instead of squeezing the title
/// (large text, long translations).
class _Trailing extends StatelessWidget {
  const _Trailing(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(
      maxWidth: MediaQuery.sizeOf(context).width * 0.32,
    ),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerRight,
      child: child,
    ),
  );
}

/// Picks a currency: flag, code and how an amount looks in it.
class CurrencySheet extends StatelessWidget {
  const CurrencySheet({super.key, required this.selected});

  final String selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = localeTag(context);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.xl,
                0,
                Space.xl,
                Space.xs,
              ),
              child: Column(
                children: [
                  Text(l10n.currency, style: theme.textTheme.titleLarge),
                  const Gap(Space.xxs),
                  Text(
                    l10n.currencyNote,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(
                  Space.md,
                  0,
                  Space.md,
                  Space.md,
                ),
                itemCount: kCurrencies.length,
                itemBuilder: (context, i) {
                  final code = kCurrencies[i];
                  final money = Money(code, locale);
                  final sample = money.format(
                    1234 * money.scale + money.scale ~/ 2,
                  );
                  final on = code == selected;
                  return ListTile(
                    key: ValueKey(code),
                    shape: const RoundedRectangleBorder(
                      borderRadius: Radii.mdAll,
                    ),
                    selected: on,
                    leading: Text(
                      kCurrencyFlags[code] ?? '💱',
                      style: const TextStyle(fontSize: 24),
                      textScaler: TextScaler.noScaling,
                    ),
                    title: Text(
                      code,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(sample),
                    trailing: on
                        ? Icon(
                            Icons.check_circle_rounded,
                            color: theme.colorScheme.primary,
                          )
                        : null,
                    onTap: () => Navigator.of(context).pop(code),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Your month starts on…": a grid of days 1–28 with the period it makes.
class StartDaySheet extends ConsumerStatefulWidget {
  const StartDaySheet({super.key, required this.initial});

  final int initial;

  @override
  ConsumerState<StartDaySheet> createState() => _StartDaySheetState();
}

class _StartDaySheetState extends ConsumerState<StartDaySheet> {
  late int _day = widget.initial;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final core = CoreLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brand = BrandTheme.of(context);
    final period = BudgetPeriod.of(ref.watch(todayProvider), _day);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.startDayTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const Gap(Space.xxs),
            Text(
              l10n.startDayPreview(periodLabel(context, period)),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const Gap(Space.md),
            LayoutBuilder(
              builder: (context, c) {
                final size = ((c.maxWidth - 6 * Space.xs) / 7).clamp(
                  32.0,
                  48.0,
                );
                return Wrap(
                  alignment: WrapAlignment.center,
                  spacing: Space.xs,
                  runSpacing: Space.xs,
                  children: [
                    for (var d = kMinStartDay; d <= kMaxStartDay; d++)
                      Pressable(
                        onTap: () => setState(() => _day = d),
                        semanticLabel: l10n.startDayValue(d),
                        child: AnimatedContainer(
                          duration: Motion.fast,
                          width: size,
                          height: size,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: d == _day
                                ? LinearGradient(colors: brand.gradient)
                                : null,
                            color: d == _day ? null : scheme.surfaceContainer,
                          ),
                          child: Text(
                            '$d',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: d == _day ? Colors.white : null,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            const Gap(Space.lg),
            GradientButton(
              label: core.commonSave,
              icon: Icons.check_rounded,
              onPressed: () => Navigator.of(context).pop(_day),
            ),
          ],
        ),
      ),
    );
  }
}
