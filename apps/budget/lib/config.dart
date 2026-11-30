import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import 'data/models.dart';
import 'l10n/gen/app_localizations.dart';
import 'state/providers.dart';

/// See apps/habit/lib/config.dart for what to fill in before release.
final budgetConfig = AppConfig(
  appId: 'budget',
  appName: 'Thrift',
  seedColor: const Color(0xFF0F9F75),
  gradient: const [Color(0xFF10B981), Color(0xFF0F766E)],
  ads: const AdConfig(),
  purchases: const PurchaseConfig(
    revenueCatAppleKey: String.fromEnvironment('RC_APPLE_KEY'),
    revenueCatGoogleKey: String.fromEnvironment('RC_GOOGLE_KEY'),
  ),
  links: const StoreLinks(
    androidPackage: 'com.appfactory.budget',
    privacyPolicyUrl: 'https://example.com/budget/privacy',
    termsUrl: 'https://example.com/budget/terms',
    supportEmail: 'support@example.com',
  ),
  // Entries, own categories and settings (budget, currency, limits) are in
  // the encrypted backup; nothing else leaves the device.
  backupStores: const [
    BudgetRepository.storeEntries,
    BudgetRepository.storeCategories,
    BudgetRepository.storeProfile,
  ],
  remoteDefaults: const {
    'budget': {'freeCustomCategories': kDefaultFreeCustomCategories},
  },
  onboarding: (context) {
    final l10n = AppLocalizations.of(context);
    return [
      OnboardingPageData(
        emoji: '🐷',
        title: l10n.onboarding1Title,
        body: l10n.onboarding1Body,
      ),
      OnboardingPageData(
        emoji: '⚡',
        title: l10n.onboarding2Title,
        body: l10n.onboarding2Body,
      ),
      OnboardingPageData(
        emoji: '📅',
        title: l10n.onboarding3Title,
        body: l10n.onboarding3Body,
      ),
    ];
  },
  paywallFeatures: (context) {
    final l10n = AppLocalizations.of(context);
    return [
      PaywallFeature(Icons.category_rounded, l10n.paywallF1),
      PaywallFeature(Icons.speed_rounded, l10n.paywallF2),
      PaywallFeature(Icons.block_rounded, l10n.paywallF3),
      PaywallFeature(Icons.favorite_rounded, l10n.paywallF4),
    ];
  },
);
