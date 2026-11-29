import '../../config/app_config.dart';
import '../remote_config.dart';
import 'admob_ads_service.dart';
import 'ads_service.dart';

AdsService createPlatformAdsService({
  required AppConfig config,
  required bool Function() isPremium,
  required RemoteConfig Function() remote,
  required int Function() sessionCount,
  required void Function(String name, Map<String, Object?> props) log,
}) => AdMobAdsService(
  config: config,
  isPremium: isPremium,
  remote: remote,
  sessionCount: sessionCount,
  log: log,
);
