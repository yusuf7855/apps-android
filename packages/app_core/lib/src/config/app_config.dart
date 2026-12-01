import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Everything that makes one portfolio app different from another.
///
/// A new app = a new [AppConfig] + its own feature screens. Monetization,
/// settings, onboarding, paywall, backup, analytics and theming come from
/// app_core.
@immutable
class AppConfig {
  const AppConfig({
    required this.appId,
    required this.appName,
    required this.seedColor,
    required this.gradient,
    required this.ads,
    required this.purchases,
    required this.links,
    required this.onboarding,
    required this.paywallFeatures,
    this.supportedLocales = const [
      Locale('en'),
      Locale('tr'),
      Locale('es'),
      Locale('pt'),
      Locale('de'),
      Locale('fr'),
      Locale('id'),
    ],
    this.backupStores = const [],
    this.remoteDefaults = const {},
    this.showPaywallAfterOnboarding = true,
    this.askNotificationsInOnboarding = true,
    this.kidsMode = false,
    this.fontFamily,
    this.defaultLocale,
    this.appNames = const {},
  });

  /// Stable id used for the local database, backend and analytics,
  /// e.g. `habit`. Never change it after release.
  final String appId;

  /// Fallback display name (the localized store name lives in the stores).
  final String appName;

  /// The app's name per language, as on the home screen (factory.json's
  /// displayName): "Vakit" in Turkish, "Salah" in English.
  final Map<String, String> appNames;

  /// The app's name in [languageCode], else [appName].
  String nameFor(String languageCode) => appNames[languageCode] ?? appName;

  final Color seedColor;
  final List<Color> gradient;
  final AdConfig ads;
  final PurchaseConfig purchases;
  final StoreLinks links;

  /// Onboarding pages, localized with the given context.
  final List<OnboardingPageData> Function(BuildContext context) onboarding;

  /// Bullet points shown on the paywall.
  final List<PaywallFeature> Function(BuildContext context) paywallFeatures;

  /// Languages the app offers. A locale is only used when the app's own
  /// localization delegates support it too (`FactoryApp.effectiveLocales`),
  /// so an app that ships fewer ARB files never lacks a translation.
  final List<Locale> supportedLocales;

  /// Names of the [LocalDb] document stores included in backups.
  final List<String> backupStores;

  /// App-specific remote config defaults, merged over the core defaults.
  final Map<String, Object?> remoteDefaults;

  final bool showPaywallAfterOnboarding;
  final bool askNotificationsInOnboarding;

  /// App for children: no ads, no analytics, no review prompts, no
  /// onboarding/launch paywall. Purchases and settings must sit behind a
  /// parental gate in the app's own UI.
  final bool kidsMode;

  /// Font family declared in the app's own pubspec (default: the core's
  /// Plus Jakarta Sans).
  final String? fontFamily;

  /// The UI language until the user picks one (in settings or with the
  /// onboarding language pill), e.g. `Locale('tr')` for an app made for
  /// Turkey. `null` (the default) follows the device language.
  final Locale? defaultLocale;
}

@immutable
class OnboardingPageData {
  const OnboardingPageData({
    required this.title,
    required this.body,
    this.icon,
    this.emoji,
  }) : assert(icon != null || emoji != null);

  final String title;
  final String body;
  final IconData? icon;
  final String? emoji;
}

@immutable
class PaywallFeature {
  const PaywallFeature(this.icon, this.title, [this.subtitle]);

  final IconData icon;
  final String title;
  final String? subtitle;
}

/// AdMob ad unit ids per platform. Debug builds always use Google's official
/// test ids so you can never get banned for clicking your own ads.
@immutable
class AdConfig {
  const AdConfig({
    this.androidBanner,
    this.iosBanner,
    this.androidInterstitial,
    this.iosInterstitial,
    this.androidRewarded,
    this.iosRewarded,
    this.androidAppOpen,
    this.iosAppOpen,
  });

  final String? androidBanner;
  final String? iosBanner;
  final String? androidInterstitial;
  final String? iosInterstitial;
  final String? androidRewarded;
  final String? iosRewarded;
  final String? androidAppOpen;
  final String? iosAppOpen;

  static const _testAndroid = AdConfig(
    androidBanner: 'ca-app-pub-3940256099942544/9214589741',
    androidInterstitial: 'ca-app-pub-3940256099942544/1033173712',
    androidRewarded: 'ca-app-pub-3940256099942544/5224354917',
    androidAppOpen: 'ca-app-pub-3940256099942544/9257395921',
  );
  static const _testIos = AdConfig(
    iosBanner: 'ca-app-pub-3940256099942544/2435281174',
    iosInterstitial: 'ca-app-pub-3940256099942544/4411468910',
    iosRewarded: 'ca-app-pub-3940256099942544/1712485313',
    iosAppOpen: 'ca-app-pub-3940256099942544/5575463023',
  );

  /// Resolves the unit id for [type] on the current platform. Returns
  /// test ids in debug/profile builds or when `FORCE_TEST_ADS=true`.
  String? unitFor(AdType type) {
    const forceTest = bool.fromEnvironment('FORCE_TEST_ADS');
    final useTest = !kReleaseMode || forceTest;
    final ios = defaultTargetPlatform == TargetPlatform.iOS;
    final src = useTest ? (ios ? _testIos : _testAndroid) : this;
    return switch (type) {
      AdType.banner => ios ? src.iosBanner : src.androidBanner,
      AdType.interstitial =>
        ios ? src.iosInterstitial : src.androidInterstitial,
      AdType.rewarded => ios ? src.iosRewarded : src.androidRewarded,
      AdType.appOpen => ios ? src.iosAppOpen : src.androidAppOpen,
    };
  }
}

enum AdType { banner, interstitial, rewarded, appOpen }

/// RevenueCat public SDK keys (safe to ship in the app) + entitlement id.
@immutable
class PurchaseConfig {
  const PurchaseConfig({
    this.revenueCatAppleKey,
    this.revenueCatGoogleKey,
    this.entitlementId = 'premium',
  });

  final String? revenueCatAppleKey;
  final String? revenueCatGoogleKey;
  final String entitlementId;

  String? get keyForPlatform => defaultTargetPlatform == TargetPlatform.iOS
      ? revenueCatAppleKey
      : revenueCatGoogleKey;
}

@immutable
class StoreLinks {
  const StoreLinks({
    required this.privacyPolicyUrl,
    required this.termsUrl,
    required this.supportEmail,
    this.appStoreId,
    this.androidPackage,
  });

  /// Links served by the portfolio backend for [appId]: the privacy policy,
  /// terms of use and support pages (`/privacy/<appId>`, …) that store
  /// listings and the paywall/settings links point to. The page language
  /// follows the browser.
  const StoreLinks.portfolio({
    required String appId,
    required this.supportEmail,
    this.appStoreId,
    this.androidPackage,
  }) : privacyPolicyUrl = '${Env.productionApiBaseUrl}/privacy/$appId',
       termsUrl = '${Env.productionApiBaseUrl}/terms/$appId';

  /// Numeric App Store id (from App Store Connect), e.g. `6740000000`.
  final String? appStoreId;
  final String? androidPackage;
  final String privacyPolicyUrl;
  final String termsUrl;
  final String supportEmail;

  String? get storeUrl {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return appStoreId == null
          ? null
          : 'https://apps.apple.com/app/id$appStoreId';
    }
    return androidPackage == null
        ? null
        : 'https://play.google.com/store/apps/details?id=$androidPackage';
  }
}

/// Compile-time environment (`--dart-define=KEY=value`).
abstract final class Env {
  /// The shared production backend every portfolio app talks to.
  ///
  /// Store builds keep calling this address for years, so it must stay
  /// reachable: point a domain you own at the server before release and
  /// change it here (see docs/BACKEND.md).
  static const productionApiBaseUrl = 'https://api.187-77-66-202.sslip.io';

  static const _defined = String.fromEnvironment('API_BASE_URL');

  /// `--dart-define=DEMO_DATA=true`: seeded demo/screenshot builds.
  static const isDemo = bool.fromEnvironment('DEMO_DATA');

  /// Backend base URL. Empty disables all network features (the app keeps
  /// working fully offline).
  ///
  /// - `--dart-define=API_BASE_URL=https://…` always wins (e.g. a local
  ///   backend while developing);
  /// - `--dart-define=API_BASE_URL=none` forces offline;
  /// - otherwise release builds use [productionApiBaseUrl]; debug builds,
  ///   tests and demo builds (fake data must never reach production
  ///   analytics) stay offline.
  static const apiBaseUrl = _defined == 'none'
      ? ''
      : _defined != ''
      ? _defined
      : kReleaseMode && !isDemo
      ? productionApiBaseUrl
      : '';
}
