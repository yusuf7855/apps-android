import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import 'data/models.dart';
import 'l10n/gen/app_localizations.dart';
import 'state/providers.dart';

/// See apps/habit/lib/config.dart for what to fill in before release.
final moodConfig = AppConfig(
  appId: 'mood',
  appName: 'Hue',
  // As on the home screen (factory.json displayName): Settings' footer
  // and the share text said "Hue" in Turkish.
  appNames: const {'tr': 'Hal'},
  seedColor: const Color(0xFF0D9488),
  gradient: const [Color(0xFF10B981), Color(0xFF0E7490)],
  ads: const AdConfig(),
  purchases: const PurchaseConfig(
    revenueCatAppleKey: String.fromEnvironment('RC_APPLE_KEY'),
    revenueCatGoogleKey: String.fromEnvironment('RC_GOOGLE_KEY'),
  ),
  links: const StoreLinks.portfolio(
    appId: 'mood',
    androidPackage: 'com.appfactory.mood',
    supportEmail: 'support@example.com',
  ),
  // The whole journal (entries, own tags, reminder) is in the encrypted
  // backup; nothing else leaves the device.
  backupStores: const [
    MoodRepository.storeEntries,
    MoodRepository.storeTags,
    MoodRepository.storeProfile,
  ],
  remoteDefaults: const {
    'mood': {
      'freeTags': kDefaultFreeTags,
      'freeHistoryMonths': kDefaultFreeHistoryMonths,
    },
  },
  onboarding: (context) {
    final l10n = AppLocalizations.of(context);
    return [
      OnboardingPageData(
        emoji: '🙂',
        title: l10n.onboarding1Title,
        body: l10n.onboarding1Body,
      ),
      OnboardingPageData(
        emoji: '🗓️',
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
      PaywallFeature(Icons.calendar_month_rounded, l10n.paywallF1),
      PaywallFeature(Icons.auto_awesome_rounded, l10n.paywallF2),
      PaywallFeature(Icons.show_chart_rounded, l10n.paywallF3),
      PaywallFeature(Icons.sell_rounded, l10n.paywallF4),
      PaywallFeature(Icons.block_rounded, l10n.paywallF5),
    ];
  },
);
