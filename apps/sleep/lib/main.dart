import 'package:app_ads/app_ads.dart';
import 'package:app_core/app_core.dart';

import 'config.dart';
import 'demo.dart';
import 'l10n/gen/app_localizations.dart';
import 'routes.dart';

Future<void> main() => runFactoryApp(
  config: sleepConfig,
  routes: sleepRoutes,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  adsBuilder: admobAds,
  onServicesReady: (services) async {
    if (const bool.fromEnvironment('DEMO_DATA')) {
      await seedSleepDemo(services);
    }
  },
);
