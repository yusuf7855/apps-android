import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import 'data/models.dart';
import 'l10n/gen/app_localizations.dart';
import 'state/providers.dart';

/// See apps/habit/lib/config.dart for what to fill in before release.
final focusConfig = AppConfig(
  appId: 'focus',
  appName: 'Tempo',
  // As on the home screen (factory.json displayName): Settings' footer
  // and the share text said "Tempo" in Turkish.
  appNames: const {'tr': 'Odak'},
  seedColor: const Color(0xFF65A30D),
  gradient: const [Color(0xFFA3E635), Color(0xFF1E293B)],
  ads: const AdConfig(),
  purchases: const PurchaseConfig(
    revenueCatAppleKey: String.fromEnvironment('RC_APPLE_KEY'),
    revenueCatGoogleKey: String.fromEnvironment('RC_GOOGLE_KEY'),
  ),
  links: const StoreLinks.portfolio(
    appId: 'focus',
    androidPackage: 'com.appfactory.focus',
    supportEmail: 'support@example.com',
  ),
  // Sessions, labels and settings are in the encrypted backup; the running
  // timer is device state, and nothing else leaves the device.
  backupStores: const [
    FocusRepository.storeSessions,
    FocusRepository.storeLabels,
    FocusRepository.storeProfile,
  ],
  remoteDefaults: const {
    'focus': {
      'freeCustomLabels': kDefaultFreeCustomLabels,
      'freeHistoryDays': kDefaultFreeHistoryDays,
      'freeBestHours': kDefaultFreeBestHours,
    },
  },
  onboarding: (context) {
    final l10n = AppLocalizations.of(context);
    return [
      OnboardingPageData(
        emoji: '⏱️',
        title: l10n.onboarding1Title,
        body: l10n.onboarding1Body,
      ),
      OnboardingPageData(
        emoji: '🏷️',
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
      PaywallFeature(Icons.tune_rounded, l10n.paywallF1),
      PaywallFeature(Icons.sell_rounded, l10n.paywallF2),
      PaywallFeature(Icons.insights_rounded, l10n.paywallF3),
      PaywallFeature(Icons.block_rounded, l10n.paywallF4),
    ];
  },
);
