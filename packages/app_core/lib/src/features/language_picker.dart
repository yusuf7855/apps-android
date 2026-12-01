import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app/factory_app.dart';
import '../l10n/gen/core_localizations.dart';
import '../providers.dart';
import '../theme/tokens.dart';
import '../utils/haptics.dart';
import '../widgets/feedback.dart';
import '../widgets/pressable.dart';

/// Every language a portfolio app may offer, written in that language.
const Map<String, String> kLanguageNames = {
  'en': 'English',
  'tr': 'Türkçe',
  'de': 'Deutsch',
  'es': 'Español',
  'fr': 'Français',
  'pt': 'Português',
  'it': 'Italiano',
  'ru': 'Русский',
  'ar': 'العربية',
  'ja': '日本語',
  'id': 'Bahasa Indonesia',
};

/// The languages the running app offers (its config ∩ its own delegates).
List<Locale> offeredLocales(BuildContext context, WidgetRef ref) {
  final config = ref.read(appConfigProvider);
  return context.findAncestorWidgetOfExactType<FactoryApp>()?.effectiveLocales(
        config,
      ) ??
      config.supportedLocales;
}

/// The language code the UI shows now (picked, the app's default, or the
/// one resolved from the device).
String currentLanguageCode(BuildContext context, WidgetRef ref) =>
    ref.watch(preferredLocaleProvider)?.languageCode ??
    Localizations.localeOf(context).languageCode;

/// The language the settings row and the onboarding pill show: the picked
/// one or the app's default by name; "System default" otherwise.
String languageLabel(BuildContext context, WidgetRef ref) {
  final code = ref.watch(preferredLocaleProvider)?.languageCode;
  if (code == null) return CoreLocalizations.of(context).settingsLanguageSystem;
  return kLanguageNames[code] ?? code;
}

/// Lets the user pick the UI language; the whole app re-renders in it at
/// once. Offers "System default" only to apps that follow the device
/// (no [AppConfig.defaultLocale]).
Future<void> showLanguagePicker(
  BuildContext context,
  WidgetRef ref, {
  required String source,
}) async {
  final l10n = CoreLocalizations.of(context);
  final config = ref.read(appConfigProvider);
  final locales = offeredLocales(context, ref);
  final followsDevice = config.defaultLocale == null;
  final current =
      ref.read(preferredLocaleProvider)?.languageCode ??
      (followsDevice ? '' : null);
  final picked = await showAppSheet<String>(
    context,
    builder: (c) => _LanguageSheet(
      title: l10n.settingsLanguage,
      selected: current,
      options: {
        if (followsDevice) '': l10n.settingsLanguageSystem,
        for (final l in locales)
          l.languageCode: kLanguageNames[l.languageCode] ?? l.languageCode,
      },
    ),
  );
  if (picked == null || picked == current) return;
  Haptics.selection();
  await ref
      .read(settingsProvider.notifier)
      .setLocale(picked.isEmpty ? null : picked);
  ref.track('language_changed', {
    'language': picked.isEmpty ? 'system' : picked,
    'source': source,
  });
}

class _LanguageSheet extends StatelessWidget {
  const _LanguageSheet({
    required this.title,
    required this.options,
    required this.selected,
  });

  final String title;
  final Map<String, String> options;
  final String? selected;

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
              child: Row(
                children: [
                  Icon(
                    Icons.language_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  const Gap(Space.sm),
                  Text(title, style: theme.textTheme.titleLarge),
                ],
              ),
            ),
            for (final e in options.entries)
              ListTile(
                key: ValueKey('language-${e.key}'),
                title: Text(
                  e.value,
                  style: e.key == selected
                      ? const TextStyle(fontWeight: FontWeight.w700)
                      : null,
                ),
                trailing: AnimatedSwitcher(
                  duration: Motion.fast,
                  child: e.key == selected
                      ? Icon(
                          Icons.check_circle_rounded,
                          key: const ValueKey(true),
                          color: theme.colorScheme.primary,
                        )
                      : const SizedBox(key: ValueKey(false), width: 24),
                ),
                onTap: () => Navigator.of(context).pop(e.key),
              ),
          ],
        ),
      ),
    );
  }
}

/// "🌐 Türkçe ▾": the language at a glance, one tap to change it (the
/// onboarding's first screen).
class LanguagePill extends ConsumerWidget {
  const LanguagePill({super.key, this.source = 'onboarding'});

  final String source;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final label =
        kLanguageNames[currentLanguageCode(context, ref)] ??
        languageLabel(context, ref);
    return Pressable(
      onTap: () => showLanguagePicker(context, ref, source: source),
      semanticLabel:
          '${CoreLocalizations.of(context).settingsLanguage}: $label',
      child: DecoratedBox(
        key: const ValueKey('language-pill'),
        decoration: BoxDecoration(
          color: scheme.surface.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(Radii.pill),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 7, 6, 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.language_rounded, size: 18, color: scheme.primary),
              const Gap(6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge,
                ),
              ),
              Icon(
                Icons.expand_more_rounded,
                size: 18,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
