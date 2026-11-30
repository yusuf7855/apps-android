import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/gen/app_localizations.dart';

/// Fill in AdMob unit ids, RevenueCat keys and store links before release.
final appConfig = AppConfig(
  appId: 'tesbih',
  appName: 'Tasbih',
  seedColor: const Color(0xFFC2865E),
  gradient: const [Color(0xFFC2865E), Color(0xFF4A1942)],
  ads: const AdConfig(),
  purchases: const PurchaseConfig(
    revenueCatAppleKey: String.fromEnvironment('RC_APPLE_KEY'),
    revenueCatGoogleKey: String.fromEnvironment('RC_GOOGLE_KEY'),
  ),
  links: const StoreLinks.portfolio(
    appId: 'tesbih',
    androidPackage: 'com.appfactory.tesbih',
    supportEmail: 'support@example.com',
  ),
  backupStores: const ['items'],
  onboarding: (context) {
    final l10n = AppLocalizations.of(context);
    return [
      OnboardingPageData(
        emoji: '✨',
        title: l10n.onboarding1Title,
        body: l10n.onboarding1Body,
      ),
      OnboardingPageData(
        emoji: '⚡',
        title: l10n.onboarding2Title,
        body: l10n.onboarding2Body,
      ),
      OnboardingPageData(
        emoji: '🔒',
        title: l10n.onboarding3Title,
        body: l10n.onboarding3Body,
      ),
    ];
  },
  paywallFeatures: (context) {
    final l10n = AppLocalizations.of(context);
    return [
      PaywallFeature(Icons.all_inclusive_rounded, l10n.paywallF1),
      PaywallFeature(Icons.block_rounded, l10n.paywallF2),
      PaywallFeature(Icons.workspace_premium_rounded, l10n.paywallF3),
    ];
  },
);
