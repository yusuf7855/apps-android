/// Google AdMob for portfolio apps (consent via UMP, iOS ATT).
///
/// Kept out of app_core on purpose: apps for children (App Store Kids
/// category, Google Play Families) must not ship an advertising SDK, so
/// only apps that show ads depend on this package:
///
/// ```dart
/// runFactoryApp(config: ..., routes: ..., adsBuilder: admobAds);
/// ```
library;

import 'package:app_core/app_core.dart';

import 'src/factory_web.dart' if (dart.library.io) 'src/factory_mobile.dart';

/// [AdsBuilder] that creates the AdMob implementation (no-op on web).
AdsService admobAds(AdsContext ctx) => createAdMobAds(ctx);
