import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/gen/app_localizations.dart';

/// Fill in AdMob unit ids, RevenueCat keys and store links before release.
final appConfig = AppConfig(
  appId: 'snack',
  appName: 'Yum Drop',
  seedColor: const Color(0xFF58C7FF),
  gradient: const [Color(0xFF58C7FF), Color(0xFF7DDB5A)],
  ads: const AdConfig(),
  purchases: const PurchaseConfig(
    revenueCatAppleKey: String.fromEnvironment('RC_APPLE_KEY'),
    revenueCatGoogleKey: String.fromEnvironment('RC_GOOGLE_KEY'),
  ),
  links: const StoreLinks.portfolio(
    appId: 'snack',
    androidPackage: 'com.appfactory.snack',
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
