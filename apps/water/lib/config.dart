import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/gen/app_localizations.dart';
import 'state/providers.dart';

/// See apps/habit/lib/config.dart for what to fill in before release.
final waterConfig = AppConfig(
  appId: 'water',
  appName: 'Damla',
  seedColor: const Color(0xFF0EA5E9),
  gradient: const [Color(0xFF38BDF8), Color(0xFF2563EB)],
  ads: const AdConfig(),
  purchases: const PurchaseConfig(
    revenueCatAppleKey: String.fromEnvironment('RC_APPLE_KEY'),
    revenueCatGoogleKey: String.fromEnvironment('RC_GOOGLE_KEY'),
  ),
  links: const StoreLinks(
    androidPackage: 'com.appfactory.water',
    privacyPolicyUrl: 'https://example.com/water/privacy',
    termsUrl: 'https://example.com/water/terms',
    supportEmail: 'support@example.com',
  ),
  backupStores: const [
    WaterRepository.storeIntakes,
    WaterRepository.storeProfile,
  ],
  onboarding: (context) {
    final l10n = AppLocalizations.of(context);
    return [
      OnboardingPageData(
        emoji: '💧',
        title: l10n.onboarding1Title,
        body: l10n.onboarding1Body,
      ),
      OnboardingPageData(
        emoji: '🥤',
        title: l10n.onboarding2Title,
        body: l10n.onboarding2Body,
      ),
      OnboardingPageData(
        emoji: '🔔',
        title: l10n.onboarding3Title,
        body: l10n.onboarding3Body,
      ),
    ];
  },
  paywallFeatures: (context) {
    final l10n = AppLocalizations.of(context);
    return [
      PaywallFeature(Icons.local_cafe_rounded, l10n.paywallF1),
      PaywallFeature(Icons.block_rounded, l10n.paywallF2),
      PaywallFeature(Icons.query_stats_rounded, l10n.paywallF3),
      PaywallFeature(Icons.local_drink_rounded, l10n.paywallF5),
      PaywallFeature(Icons.favorite_rounded, l10n.paywallF4),
    ];
  },
);
