import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

/// Pofuduk / Poffy — games for little kids. Kids mode: no ads, no
/// analytics, no review prompts; purchases and settings sit behind a
/// parental gate (see ui/parents.dart).
final kidsConfig = AppConfig(
  appId: 'kids',
  appName: 'Pofuduk',
  seedColor: const Color(0xFF7C4DFF),
  gradient: const [Color(0xFFFFB74D), Color(0xFFFF7043)],
  kidsMode: true,
  fontFamily: 'Baloo2',
  ads: const AdConfig(),
  purchases: const PurchaseConfig(
    revenueCatAppleKey: String.fromEnvironment('RC_APPLE_KEY'),
    revenueCatGoogleKey: String.fromEnvironment('RC_GOOGLE_KEY'),
    // One-time "unlock everything" product, mapped in RevenueCat.
    entitlementId: 'premium',
  ),
  links: const StoreLinks(
    androidPackage: 'com.appfactory.kids',
    privacyPolicyUrl: 'https://example.com/kids/privacy',
    termsUrl: 'https://example.com/kids/terms',
    supportEmail: 'support@example.com',
  ),
  showPaywallAfterOnboarding: false,
  askNotificationsInOnboarding: false,
  onboarding: (_) => const [],
  paywallFeatures: (_) => const [],
);
