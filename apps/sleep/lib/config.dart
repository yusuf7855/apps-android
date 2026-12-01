import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import 'data/models.dart';
import 'l10n/gen/app_localizations.dart';
import 'state/providers.dart';

/// See apps/habit/lib/config.dart for what to fill in before release.
final sleepConfig = AppConfig(
  appId: 'sleep',
  appName: 'Drift',
  // As on the home screen (factory.json displayName): Settings' footer
  // and the share text said "Drift" in Turkish.
  appNames: const {'tr': 'Uyku'},
  seedColor: const Color(0xFF4F46E5),
  gradient: const [Color(0xFF6366F1), Color(0xFF1E3A8A)],
  ads: const AdConfig(),
  purchases: const PurchaseConfig(
    revenueCatAppleKey: String.fromEnvironment('RC_APPLE_KEY'),
    revenueCatGoogleKey: String.fromEnvironment('RC_GOOGLE_KEY'),
  ),
  links: const StoreLinks.portfolio(
    appId: 'sleep',
    androidPackage: 'com.appfactory.sleep',
    supportEmail: 'support@example.com',
  ),
  // The whole diary (nights, goal, schedule) is in the encrypted backup;
  // nothing else leaves the device.
  backupStores: const [
    SleepRepository.storeNights,
    SleepRepository.storeProfile,
  ],
  remoteDefaults: const {
    'sleep': {
      'freeHistoryDays': kDefaultFreeHistoryDays,
      'freeImpacts': kDefaultFreeImpacts,
    },
  },
  onboarding: (context) {
    final l10n = AppLocalizations.of(context);
    return [
      OnboardingPageData(
        emoji: '🌙',
        title: l10n.onboarding1Title,
        body: l10n.onboarding1Body,
      ),
      OnboardingPageData(
        emoji: '📈',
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
      PaywallFeature(Icons.auto_awesome_rounded, l10n.paywallF1),
      PaywallFeature(Icons.date_range_rounded, l10n.paywallF2),
      PaywallFeature(Icons.bedtime_rounded, l10n.paywallF3),
      PaywallFeature(Icons.block_rounded, l10n.paywallF4),
    ];
  },
);
