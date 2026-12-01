import 'package:flutter/foundation.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/gen/core_localizations.dart';
import 'language_picker.dart';
import '../providers.dart';
import '../services/remote_config.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/app_page.dart';
import '../widgets/feedback.dart';
import '../widgets/pressable.dart';
import '../widgets/surfaces.dart';

/// A titled group of settings rows inside one rounded card.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final divider = Divider(
      indent: 64,
      endIndent: Space.md,
      color: Theme.of(context).colorScheme.outlineVariant
          .withValues(alpha: 0.6),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title),
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: Space.xxs),
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) divider,
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Pressable(
      onTap: onTap,
      scale: 0.985,
      semanticLabel: title,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.md,
          vertical: Space.sm,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final trailingMax = (constraints.maxWidth - 36 - Space.md) * 0.45;
            return Row(
              children: [
                IconBubble(icon: icon, color: color, size: 36, filled: true),
                const Gap(Space.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _WholeWordsText(
                        title,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (subtitle != null)
                        Text(subtitle!, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                // A title that fills its line ("Hedef yatış saati" at large
                // text) must not run into the value ("saati23:00").
                if (trailing != null) const Gap(Space.sm),
                if (trailing != null)
                  // A long value ("Bahasa Indonesia" at large text sizes) must
                  // neither push the row past the screen edge nor squeeze the
                  // title: the value gets at most 45% of the row's text width
                  // and ellipsizes beyond that (at 40% even "Sistem" was cut
                  // to "Siste…" on a 360 dp phone at large text; a title word
                  // that no longer fits shrinks, see _WholeWordsText).
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: trailingMax),
                    child: trailing!,
                  )
                else if (onTap != null)
                  Icon(
                    Icons.chevron_right_rounded,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Text whose longest word always fits on a line: a word wider than the
/// room (German "Datenschutzerklärung" at large text on a small phone)
/// makes the whole text a little smaller instead of breaking mid-word.
///
/// A [LayoutBuilder] inside: not for intrinsic layouts (IntrinsicHeight).
class _WholeWordsText extends StatelessWidget {
  const _WholeWordsText(this.text, {this.style});

  final String text;
  final TextStyle? style;

  Text _text({TextScaler? scaler}) =>
      Text(text, style: style, textScaler: scaler);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final room = constraints.maxWidth;
      if (!room.isFinite) return _text();
      final resolved = DefaultTextStyle.of(context).style.merge(style);
      final direction = Directionality.of(context);
      double widthOf(String word, TextScaler scaler) {
        final painter = TextPainter(
          text: TextSpan(text: word, style: resolved),
          textDirection: direction,
          textScaler: scaler,
          maxLines: 1,
        )..layout();
        final width = painter.width;
        painter.dispose();
        return width;
      }

      final scaler = MediaQuery.textScalerOf(context);
      var widest = '';
      var width = 0.0;
      for (final word in text.split(RegExp(r'\s+'))) {
        final w = word.isEmpty ? 0.0 : widthOf(word, scaler);
        if (w > width) (widest, width) = (word, w);
      }
      if (width <= room) return _text();
      // Letter spacing doesn't scale with the text, so close in on the
      // size that fits in a few steps.
      final size = resolved.fontSize ?? 14;
      var factor = scaler.scale(size) / size;
      for (var i = 0; i < 4 && width > room; i++) {
        factor *= room / width * 0.99;
        width = widthOf(widest, TextScaler.linear(factor));
      }
      return _text(scaler: TextScaler.linear(factor));
    },
  );
}

class SettingsSwitchTile extends StatelessWidget {
  const SettingsSwitchTile({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SettingsTile(
    icon: icon,
    color: color,
    title: title,
    subtitle: subtitle,
    onTap: () => onChanged(!value),
    trailing: Switch(value: value, onChanged: onChanged),
  );
}

/// The shared settings screen. Apps add their own groups via [extraSections].
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key, this.extraSections = const []});

  final List<Widget> extraSections;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = CoreLocalizations.of(context);
    final config = ref.watch(appConfigProvider);
    final settings = ref.watch(settingsProvider);
    final isPremium = ref.watch(premiumProvider);
    // No store keys in this build: nothing to buy, so no premium card,
    // restore button or debug switch.
    final sellsPremium = ref.watch(premiumAvailableProvider);
    final info = ref.watch(platformInfoProvider);
    final portfolio = ref
        .watch(remoteConfigProvider)
        .portfolio
        .where((a) => a.id != config.appId)
        .toList();
    final ads = ref.watch(adsServiceProvider);
    final backup = ref.watch(backupServiceProvider);
    final storeUrl = config.links.storeUrl;

    final themeLabel = switch (settings.themeMode) {
      ThemeMode.light => l10n.settingsThemeLight,
      ThemeMode.dark => l10n.settingsThemeDark,
      ThemeMode.system => l10n.settingsThemeSystem,
    };
    // "Dil · Language": findable by someone who doesn't read the language
    // the app opened in.
    final lang = Localizations.localeOf(context).languageCode;
    final languageTitle = lang == 'en'
        ? l10n.settingsLanguage
        : '${l10n.settingsLanguage} · Language';

    final sections = <Widget>[
      if (sellsPremium || isPremium) _PremiumCard(isPremium: isPremium),
      SettingsGroup(
        title: l10n.settingsAppearance,
        children: [
          SettingsTile(
            key: const ValueKey('settings-language'),
            icon: Icons.language_rounded,
            color: const Color(0xFF3B82F6),
            title: languageTitle,
            trailing: _Value(languageLabel(context, ref)),
            onTap: () => showLanguagePicker(context, ref, source: 'settings'),
          ),
          SettingsTile(
            icon: Icons.palette_rounded,
            color: const Color(0xFF8B5CF6),
            title: l10n.settingsTheme,
            trailing: _Value(themeLabel),
            onTap: () => _pickTheme(context, ref),
          ),
          SettingsSwitchTile(
            icon: Icons.vibration_rounded,
            color: const Color(0xFF14B8A6),
            title: l10n.settingsHaptics,
            value: settings.hapticsEnabled,
            onChanged: (v) =>
                ref.read(settingsProvider.notifier).setHapticsEnabled(v),
          ),
        ],
      ),
      ...extraSections,
      if (backup.isAvailable)
        SettingsGroup(
          title: l10n.settingsData,
          children: [
            SettingsTile(
              icon: Icons.cloud_sync_rounded,
              color: const Color(0xFF0EA5E9),
              title: l10n.settingsBackup,
              subtitle: l10n.settingsBackupSubtitle,
              onTap: () => context.push('/backup'),
            ),
          ],
        ),
      SettingsGroup(
        title: l10n.settingsSupport,
        children: [
          SettingsTile(
            icon: Icons.star_rounded,
            color: const Color(0xFFF59E0B),
            title: l10n.settingsRate,
            onTap: () => ref.read(reviewServiceProvider).openStoreListing(),
          ),
          if (storeUrl != null)
            SettingsTile(
              icon: Icons.ios_share_rounded,
              color: const Color(0xFF22C55E),
              title: l10n.settingsShare,
              onTap: () {
                ref.track('share_app');
                SharePlus.instance.share(
                  ShareParams(
                    text: l10n.settingsShareText(
                      config.nameFor(lang),
                      storeUrl,
                    ),
                  ),
                );
              },
            ),
          SettingsTile(
            icon: Icons.mail_rounded,
            color: const Color(0xFFEC4899),
            title: l10n.settingsFeedback,
            onTap: () => _sendFeedback(ref),
          ),
        ],
      ),
      if (portfolio.isNotEmpty) _MoreApps(apps: portfolio),
      SettingsGroup(
        title: l10n.settingsPrivacy,
        children: [
          SettingsSwitchTile(
            icon: Icons.insights_rounded,
            color: const Color(0xFF6366F1),
            title: l10n.settingsAnalytics,
            subtitle: l10n.settingsAnalyticsSubtitle,
            value: settings.analyticsEnabled,
            onChanged: (v) =>
                ref.read(settingsProvider.notifier).setAnalyticsEnabled(v),
          ),
          if (ads.privacyOptionsRequired)
            SettingsTile(
              icon: Icons.privacy_tip_rounded,
              color: const Color(0xFF64748B),
              title: l10n.settingsPrivacyOptions,
              onTap: ads.showPrivacyOptions,
            ),
          SettingsTile(
            icon: Icons.shield_rounded,
            color: const Color(0xFF64748B),
            title: l10n.paywallPrivacy,
            onTap: () => launchUrl(Uri.parse(config.links.privacyPolicyUrl)),
          ),
          SettingsTile(
            icon: Icons.description_rounded,
            color: const Color(0xFF64748B),
            title: l10n.paywallTerms,
            onTap: () => launchUrl(Uri.parse(config.links.termsUrl)),
          ),
          if (sellsPremium && !isPremium)
            SettingsTile(
              icon: Icons.restore_rounded,
              color: const Color(0xFF64748B),
              title: l10n.settingsRestore,
              onTap: () async {
                final ok = await ref.read(purchaseServiceProvider).restore();
                if (context.mounted) {
                  showToast(
                    context,
                    ok ? l10n.paywallRestored : l10n.paywallNothingToRestore,
                  );
                }
              },
            ),
        ],
      ),
      if (kDebugMode && sellsPremium)
        SettingsGroup(
          title: l10n.settingsDebug,
          children: [
            SettingsSwitchTile(
              icon: Icons.bug_report_rounded,
              color: const Color(0xFFEF4444),
              title: l10n.settingsDebugPremium,
              value: isPremium,
              onChanged: (v) =>
                  ref.read(purchaseServiceProvider).debugSetPremium(v),
            ),
          ],
        ),
      Padding(
        padding: const EdgeInsets.only(top: Space.xxl),
        child: Center(
          child: Text(
            '${config.nameFor(lang)} · ${l10n.settingsVersion(info.fullVersion)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ),
    ];

    return AppPage(
      title: l10n.settingsTitle,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          sliver: SliverList.list(
            children: [
              for (var i = 0; i < sections.length; i++)
                sections[i]
                    .animate()
                    .fadeIn(delay: (i * 50).ms, duration: Motion.slow)
                    .slideY(begin: 0.06, curve: Motion.emphasized),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _sendFeedback(WidgetRef ref) async {
    final config = ref.read(appConfigProvider);
    final info = ref.read(platformInfoProvider);
    final installId = ref.read(kvStoreProvider).getString('install_id') ?? '';
    final subject = Uri.encodeComponent(
      '${config.appName} (${info.fullVersion})',
    );
    final body = Uri.encodeComponent(
      '\n\n\n---\n${config.appName} ${info.fullVersion}\n'
      '${info.osVersion} · ${info.deviceModel}\n'
      'ID: ${installId.length > 8 ? installId.substring(0, 8) : installId}',
    );
    ref.track('feedback_tap');
    await launchUrl(
      Uri.parse(
        'mailto:${config.links.supportEmail}?subject=$subject&body=$body',
      ),
    );
  }

  Future<void> _pickTheme(BuildContext context, WidgetRef ref) async {
    final l10n = CoreLocalizations.of(context);
    final current = ref.read(settingsProvider).themeMode;
    final picked = await showAppSheet<ThemeMode>(
      context,
      builder: (c) => _OptionSheet<ThemeMode>(
        title: l10n.settingsTheme,
        selected: current,
        options: {
          ThemeMode.system: l10n.settingsThemeSystem,
          ThemeMode.light: l10n.settingsThemeLight,
          ThemeMode.dark: l10n.settingsThemeDark,
        },
      ),
    );
    if (picked != null) {
      await ref.read(settingsProvider.notifier).setThemeMode(picked);
    }
  }
}

class _Value extends StatelessWidget {
  const _Value(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Icon(
          Icons.chevron_right_rounded,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ],
    );
  }
}

class _OptionSheet<T> extends StatelessWidget {
  const _OptionSheet({
    required this.title,
    required this.options,
    required this.selected,
  });

  final String title;
  final Map<T, String> options;
  final T selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.xs,
                0,
                Space.xs,
                Space.sm,
              ),
              child: Text(title, style: theme.textTheme.titleLarge),
            ),
            for (final e in options.entries)
              ListTile(
                title: Text(e.value),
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

class _PremiumCard extends StatelessWidget {
  const _PremiumCard({required this.isPremium});

  final bool isPremium;

  @override
  Widget build(BuildContext context) {
    final l10n = CoreLocalizations.of(context);
    final theme = Theme.of(context);
    final brand = BrandTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: Space.md),
      child: AppCard(
        gradient: brand.linearGradient,
        padding: const EdgeInsets.all(Space.lg),
        onTap: isPremium
            ? null
            : () => context.push('/paywall?source=settings'),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: Radii.mdAll,
              ),
              child: Icon(
                isPremium
                    ? Icons.verified_rounded
                    : Icons.workspace_premium_rounded,
                color: Colors.white,
                size: 30,
              ),
            ),
            const Gap(Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isPremium
                        ? l10n.paywallPremiumActive
                        : l10n.settingsPremiumTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    isPremium
                        ? l10n.settingsPremiumActiveSubtitle
                        : l10n.settingsPremiumSubtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
            if (!isPremium)
              const Icon(Icons.arrow_forward_rounded, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

class _MoreApps extends ConsumerWidget {
  const _MoreApps({required this.apps});

  final List<PortfolioApp> apps;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = CoreLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final platform = ref.watch(platformInfoProvider).platform;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(l10n.settingsMoreApps),
        SizedBox(
          height: 150,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: apps.length,
            separatorBuilder: (_, _) => const Gap(Space.sm),
            itemBuilder: (context, i) {
              final app = apps[i];
              final url = app.storeUrl(platform);
              final color = app.color == null
                  ? theme.colorScheme.primary
                  : Color(app.color!);
              return SizedBox(
                width: 150,
                child: AppCard(
                  onTap: url == null
                      ? null
                      : () {
                          ref.track('cross_promo_click', {'target': app.id});
                          launchUrl(
                            Uri.parse(url),
                            mode: LaunchMode.externalApplication,
                          );
                        },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: Radii.smAll,
                        child: app.iconUrl == null
                            ? IconBubble(icon: Icons.apps_rounded, color: color)
                            : Image.network(
                                app.iconUrl!,
                                width: 48,
                                height: 48,
                                errorBuilder: (_, _, _) => IconBubble(
                                  icon: Icons.apps_rounded,
                                  color: color,
                                ),
                              ),
                      ),
                      const Spacer(),
                      Text(
                        app.name(lang),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall,
                      ),
                      Text(
                        app.tagline(lang),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
