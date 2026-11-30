import 'package:app_core/app_core.dart';

import 'admob_ads_service.dart';

AdsService createAdMobAds(AdsContext ctx) => AdMobAdsService(
  config: ctx.config,
  isPremium: ctx.isPremium,
  remote: ctx.remote,
  sessionCount: ctx.sessionCount,
  log: ctx.log,
);
