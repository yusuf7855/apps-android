import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import 'data/habit_repository.dart';
import 'l10n/gen/app_localizations.dart';

/// Everything store/monetization-specific for this app lives here.
///
/// Before release fill in:
/// * AdMob ad unit ids (AdMob console → Apps → Ad units). The AdMob *app*
///   ids go into `app.yaml` (written into the native projects by
///   `dart run tools/configure_app.dart apps/habit`).
/// * RevenueCat public SDK keys (RevenueCat → Project → API keys).
/// * Store ids, privacy/terms URLs, support email.
final habitConfig = AppConfig(
  appId: 'habit',
  appName: 'Seri',
  seedColor: const Color(0xFF7C5CFF),
  gradient: const [Color(0xFF7C5CFF), Color(0xFFE85DFF)],
  ads: const AdConfig(
    // androidBanner: 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX',
    // iosBanner: 'ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX',
    // androidInterstitial: '...', iosInterstitial: '...',
    // androidRewarded: '...', iosRewarded: '...',
  ),
  purchases: const PurchaseConfig(
    revenueCatAppleKey: String.fromEnvironment('RC_APPLE_KEY'),
    revenueCatGoogleKey: String.fromEnvironment('RC_GOOGLE_KEY'),
  ),
  links: const StoreLinks(
    appStoreId: null,
    androidPackage: 'com.appfactory.habit',
    privacyPolicyUrl: 'https://example.com/habit/privacy',
    termsUrl: 'https://example.com/habit/terms',
    supportEmail: 'support@example.com',
  ),
  backupStores: const [HabitRepository.storeHabits, HabitRepository.storeLogs],
  remoteDefaults: const {
    'habit': {'freeLimit': 4},
  },
  onboarding: (context) {
    final l10n = AppLocalizations.of(context);
    return [
      OnboardingPageData(
        emoji: '🔥',
        title: l10n.onboarding1Title,
        body: l10n.onboarding1Body,
      ),
      OnboardingPageData(
        emoji: '⏰',
        title: l10n.onboarding2Title,
        body: l10n.onboarding2Body,
      ),
      OnboardingPageData(
        emoji: '📈',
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
      PaywallFeature(Icons.insights_rounded, l10n.paywallF3),
      PaywallFeature(Icons.palette_rounded, l10n.paywallF4),
    ];
  },
);
