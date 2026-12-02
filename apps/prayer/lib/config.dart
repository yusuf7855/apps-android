import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/gen/app_localizations.dart';
import 'state/providers.dart';

/// See apps/habit/lib/config.dart for what to fill in before release.
final appConfig = AppConfig(
  appId: 'prayer',
  appName: 'Salah',
  // As on the home screen (factory.json displayName).
  appNames: const {
    'en': 'Salah',
    'tr': 'Vakit',
    'id': 'Sholat',
    'de': 'Gebetszeit',
    'fr': 'Prière',
    'es': 'Oración',
    'pt': 'Oração',
  },
  seedColor: const Color(0xFF0F766E),
  gradient: const [Color(0xFF0F766E), Color(0xFF312E81)],
  ads: const AdConfig(),
  purchases: const PurchaseConfig(
    revenueCatAppleKey: String.fromEnvironment('RC_APPLE_KEY'),
    revenueCatGoogleKey: String.fromEnvironment('RC_GOOGLE_KEY'),
  ),
  // The backend's legal pages (/privacy/prayer, /terms/prayer, written from
  // the `legal` block in backend/seed/apps.json); same URLs as
  // StoreLinks.portfolio(appId: 'prayer', …) on newer cores.
  links: const StoreLinks.portfolio(
    appId: 'prayer',
    androidPackage: 'com.appfactory.prayer',
    supportEmail: 'support@example.com',
  ),
  // The place, the calculation settings, notification preferences and
  // favourites survive a phone change; recent places too.
  backupStores: const [
    PrayerRepository.storeProfile,
    PrayerRepository.storeFavorites,
    PrayerRepository.storeRecents,
  ],
  remoteDefaults: const {
    'prayer': {'freeFavorites': kDefaultFreeFavorites},
    // No full-screen ads in a worship app, ever.
    'ads': {'interstitial': false, 'appOpen': false},
    // No paywall at launch either; premium is offered where it helps
    // (favourites limit, extra daily verses, settings).
    'paywall': {'launchEveryNSessions': 0},
  },
  // Worship first: no paywall right after the welcome, and the city is
  // the first question (notifications are asked once it's chosen).
  showPaywallAfterOnboarding: false,
  askNotificationsInOnboarding: false,
  // Made for Turkey first: Turkish until the user picks another language
  // (the onboarding's language pill, or Settings → Dil · Language).
  defaultLocale: const Locale('tr'),
  onboarding: (context) {
    final l10n = AppLocalizations.of(context);
    return [
      OnboardingPageData(
        emoji: '🕌',
        title: l10n.onboarding1Title,
        body: l10n.onboarding1Body,
      ),
      OnboardingPageData(
        emoji: '🔔',
        title: l10n.onboarding2Title,
        body: l10n.onboarding2Body,
      ),
      OnboardingPageData(
        emoji: '📖',
        title: l10n.onboarding3Title,
        body: l10n.onboarding3Body,
      ),
    ];
  },
  paywallFeatures: (context) {
    final l10n = AppLocalizations.of(context);
    return [
      PaywallFeature(Icons.favorite_rounded, l10n.paywallF1),
      PaywallFeature(Icons.auto_stories_rounded, l10n.paywallF2),
      PaywallFeature(Icons.block_rounded, l10n.paywallF3),
      PaywallFeature(Icons.volunteer_activism_rounded, l10n.paywallF4),
    ];
  },
);
