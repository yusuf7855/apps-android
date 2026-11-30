import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import 'data/days.dart';
import 'data/dhikr.dart';
import 'data/palettes.dart';
import 'l10n/gen/app_localizations.dart';
import 'state/providers.dart';

/// See apps/habit/lib/config.dart for what to fill in before release.
final tesbihConfig = AppConfig(
  appId: 'tesbih',
  appName: 'Tasbih',
  seedColor: TesbihPalette.classic.seed,
  gradient: TesbihPalette.classic.gradient,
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
  // Day totals, custom dhikr and settings (goal, reminder, targets, look)
  // are in the encrypted backup; the counter itself is device state, and
  // nothing else leaves the device.
  backupStores: const [
    TesbihRepository.storeDays,
    TesbihRepository.storeDhikr,
    TesbihRepository.storeProfile,
  ],
  remoteDefaults: const {
    'tesbih': {
      'freeCustomDhikr': kDefaultFreeCustomDhikr,
      'freeHistoryDays': kDefaultFreeHistoryDays,
    },
    // A banner on the list and stats pages only: never a full-screen ad
    // in a dhikr app, whatever the backend says.
    'ads': {'interstitial': false, 'appOpen': false},
  },
  onboarding: (context) {
    final l10n = AppLocalizations.of(context);
    return [
      OnboardingPageData(
        emoji: '📿',
        title: l10n.onboarding1Title,
        body: l10n.onboarding1Body,
      ),
      OnboardingPageData(
        emoji: '🤲',
        title: l10n.onboarding2Title,
        body: l10n.onboarding2Body,
      ),
      OnboardingPageData(
        emoji: '🌙',
        title: l10n.onboarding3Title,
        body: l10n.onboarding3Body,
      ),
    ];
  },
  paywallFeatures: (context) {
    final l10n = AppLocalizations.of(context);
    return [
      PaywallFeature(Icons.palette_rounded, l10n.paywallF1),
      PaywallFeature(Icons.playlist_add_rounded, l10n.paywallF2),
      PaywallFeature(Icons.insights_rounded, l10n.paywallF3),
      PaywallFeature(Icons.block_rounded, l10n.paywallF4),
    ];
  },
);
