import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/calc/prayer_times.dart';
import '../data/hijri.dart';
import '../data/verses.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import 'format.dart';

/// The app's groups on the shared settings screen.
class PrayerSettingsSection extends ConsumerWidget {
  const PrayerSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(profileProvider);
    final calc = profile.calc;
    final place = ref.watch(placeNameProvider);
    final meal = ref.watch(mealLanguageProvider);
    final adjustments = Prayer.values.where((p) => calc.adjustment(p) != 0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsGroup(
          title: l10n.settingsTimes,
          children: [
            SettingsTile(
              icon: Icons.place_rounded,
              color: const Color(0xFF0F766E),
              title: l10n.settingsCity,
              subtitle: place ?? l10n.settingsCityNone,
              onTap: () => context.push('/city'),
            ),
            SettingsTile(
              icon: Icons.calculate_rounded,
              color: const Color(0xFF4F46E5),
              title: l10n.settingsMethod,
              subtitle: methodName(l10n, calc.method),
              onTap: () => _pickMethod(context, ref),
            ),
            SettingsTile(
              icon: Icons.wb_sunny_rounded,
              color: const Color(0xFFD97706),
              title: l10n.settingsAsr,
              subtitle: madhabName(l10n, calc.madhab),
              onTap: () => _pick<Madhab>(
                context,
                ref,
                title: l10n.settingsAsr,
                values: Madhab.values,
                selected: calc.madhab,
                label: (m) => madhabName(l10n, m),
                onPicked: (m) => calc.copyWith(madhab: m),
              ),
            ),
            SettingsTile(
              icon: Icons.public_rounded,
              color: const Color(0xFF0EA5E9),
              title: l10n.settingsHighLatitude,
              subtitle: highLatitudeName(l10n, calc.highLatitude),
              onTap: () => _pick<HighLatitudeRule>(
                context,
                ref,
                title: l10n.settingsHighLatitude,
                values: HighLatitudeRule.values,
                selected: calc.highLatitude,
                label: (r) => highLatitudeName(l10n, r),
                onPicked: (r) => calc.copyWith(highLatitude: r),
              ),
            ),
            SettingsTile(
              icon: Icons.tune_rounded,
              color: const Color(0xFF64748B),
              title: l10n.settingsAdjustments,
              subtitle: adjustments.isEmpty
                  ? l10n.settingsAdjustmentsNone
                  : adjustments
                        .map(
                          (p) =>
                              '${prayerName(l10n, p)} ${calc.adjustment(p) > 0 ? '+' : ''}${calc.adjustment(p)}',
                        )
                        .join(', '),
              onTap: () => context.push('/settings/adjustments'),
            ),
            SettingsTile(
              icon: Icons.calendar_month_rounded,
              color: const Color(0xFF16A34A),
              title: l10n.settingsHijri,
              subtitle: _hijriPreview(l10n, ref, profile.hijriAdjustment),
              onTap: () => _pickHijri(context, ref),
            ),
            SettingsTile(
              icon: Icons.translate_rounded,
              color: const Color(0xFFB7791F),
              title: l10n.settingsMeal,
              subtitle: mealName(l10n, meal),
              onTap: () => _pickMeal(context, ref, meal),
            ),
          ],
        ),
        SettingsGroup(
          title: l10n.settingsMore,
          children: [
            SettingsTile(
              icon: Icons.notifications_active_rounded,
              color: const Color(0xFFE11D48),
              title: l10n.settingsNotifications,
              subtitle: l10n.settingsNotificationsSubtitle,
              onTap: () => context.push('/settings/notifications'),
            ),
            SettingsTile(
              icon: Icons.mode_night_rounded,
              color: const Color(0xFF16A34A),
              title: l10n.holyDaysTitle,
              subtitle: l10n.holyDaysSubtitle,
              onTap: () => context.push('/holy-days'),
            ),
            SettingsTile(
              icon: Icons.explore_rounded,
              color: const Color(0xFFB7791F),
              title: l10n.qiblaTitle,
              onTap: () => context.push('/qibla'),
            ),
            SettingsTile(
              icon: Icons.menu_book_rounded,
              color: const Color(0xFF64748B),
              title: l10n.sourcesTitle,
              subtitle: l10n.sourcesSubtitle,
              onTap: () => context.push('/sources'),
            ),
          ],
        ),
      ],
    );
  }

  String _hijriPreview(AppLocalizations l10n, WidgetRef ref, int adjust) {
    final date = ref.watch(cityDateProvider);
    final h = HijriDate.of(date, adjustment: adjust);
    final sign = adjust > 0 ? '+$adjust' : '$adjust';
    return adjust == 0
        ? formatHijri(l10n, h)
        : '${formatHijri(l10n, h)} ($sign)';
  }

  Future<void> _pickMethod(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final calc = ref.read(profileProvider).calc;
    final picked = await showAppSheet<CalcMethod>(
      context,
      builder: (c) => _ChoiceSheet<CalcMethod>(
        title: l10n.settingsMethod,
        subtitle: l10n.methodHint,
        values: CalcMethod.values,
        selected: calc.method,
        label: (m) => methodName(l10n, m),
        detail: (m) => m.angles,
      ),
    );
    if (picked == null || picked == calc.method) return;
    await ref
        .read(prayerActionsProvider)
        .setCalc(calc.copyWith(method: picked));
    ref.track('method_changed', {'method': picked.name});
  }

  Future<void> _pick<T>(
    BuildContext context,
    WidgetRef ref, {
    required String title,
    required List<T> values,
    required T selected,
    required String Function(T) label,
    required CalcSettings Function(T) onPicked,
  }) async {
    final picked = await showAppSheet<T>(
      context,
      builder: (c) => _ChoiceSheet<T>(
        title: title,
        values: values,
        selected: selected,
        label: label,
      ),
    );
    if (picked == null || picked == selected) return;
    await ref.read(prayerActionsProvider).setCalc(onPicked(picked));
  }

  Future<void> _pickHijri(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final current = ref.read(profileProvider).hijriAdjustment;
    final date = ref.read(cityDateProvider);
    final picked = await showAppSheet<int>(
      context,
      builder: (c) => _ChoiceSheet<int>(
        title: l10n.settingsHijri,
        subtitle: l10n.hijriHint,
        values: const [-2, -1, 0, 1, 2],
        selected: current,
        label: (v) => formatHijri(l10n, HijriDate.of(date, adjustment: v)),
        detail: (v) => v == 0
            ? l10n.hijriNoAdjustment
            : l10n.hijriDays(v > 0 ? '+$v' : '$v'),
      ),
    );
    if (picked == null || picked == current) return;
    await ref
        .read(prayerActionsProvider)
        .update((p) => p.copyWith(hijriAdjustment: picked));
  }

  Future<void> _pickMeal(
    BuildContext context,
    WidgetRef ref,
    MealLanguage current,
  ) async {
    final l10n = AppLocalizations.of(context);
    final picked = await showAppSheet<MealLanguage>(
      context,
      builder: (c) => _ChoiceSheet<MealLanguage>(
        title: l10n.settingsMeal,
        subtitle: l10n.mealHint,
        values: MealLanguage.values,
        selected: current,
        label: (m) => mealName(l10n, m),
        detail: (m) => switch (m) {
          MealLanguage.tr => l10n.translatorYazir,
          MealLanguage.en => l10n.translatorPickthall,
          MealLanguage.id => l10n.translatorKemenag,
        },
      ),
    );
    if (picked == null) return;
    await ref
        .read(prayerActionsProvider)
        .update((p) => p.copyWith(mealLanguage: () => picked));
    ref.track('meal_language', {'meal': picked.name});
  }
}

class _ChoiceSheet<T> extends StatelessWidget {
  const _ChoiceSheet({
    required this.title,
    required this.values,
    required this.selected,
    required this.label,
    this.subtitle,
    this.detail,
  });

  final String title;
  final String? subtitle;
  final List<T> values;
  final T selected;
  final String Function(T) label;
  final String Function(T)? detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.md),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.xs,
                0,
                Space.xs,
                Space.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleLarge),
                  if (subtitle != null)
                    Text(subtitle!, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            for (final v in values)
              ListTile(
                title: Text(label(v)),
                subtitle: detail == null ? null : Text(detail!(v)),
                trailing: v == selected
                    ? Icon(
                        Icons.check_circle_rounded,
                        color: theme.colorScheme.primary,
                      )
                    : const SizedBox(width: 24),
                onTap: () => Navigator.of(context).pop(v),
              ),
          ],
        ),
      ),
    );
  }
}
