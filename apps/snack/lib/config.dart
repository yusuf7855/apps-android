import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

/// Hapır Hupur / Yum Drop — a physics puzzle for children. Kids mode: no
/// ads, no analytics, no review prompts, no onboarding or launch paywall;
/// the one-time unlock, settings and every outside link sit behind a
/// parental gate (see ui/parents.dart).
final snackConfig = AppConfig(
  appId: 'snack',
  appName: 'Yum Drop',
  seedColor: const Color(0xFF2FA866),
  gradient: const [Color(0xFF58C7FF), Color(0xFF7DDB5A)],
  kidsMode: true,
  fontFamily: 'Baloo2',
  ads: const AdConfig(),
  purchases: const PurchaseConfig(
    revenueCatAppleKey: String.fromEnvironment('RC_APPLE_KEY'),
    revenueCatGoogleKey: String.fromEnvironment('RC_GOOGLE_KEY'),
    // One-time "every world" unlock, mapped in RevenueCat.
    entitlementId: 'premium',
  ),
  links: const StoreLinks.portfolio(
    appId: 'snack',
    androidPackage: 'com.appfactory.snack',
    supportEmail: 'support@example.com',
  ),
  // Stars per level: a grown-up can carry them to a new phone.
  backupStores: const ['progress'],
  showPaywallAfterOnboarding: false,
  askNotificationsInOnboarding: false,
  onboarding: (_) => const [],
  paywallFeatures: (_) => const [],
);
