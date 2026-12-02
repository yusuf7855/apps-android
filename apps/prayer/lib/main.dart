import 'dart:async';

import 'package:app_ads/app_ads.dart';
import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'config.dart';
import 'data/zones.dart';
import 'demo.dart';
import 'l10n/gen/app_localizations.dart';
import 'routes.dart';
import 'services/sound_installer.dart';
import 'state/providers.dart';

Future<void> main() async {
  ensureTimeZones();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Amiri Quran',
    ], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
  final demo = Env.isDemo ? DemoSetup.forDevice() : null;
  await runFactoryApp(
    config: appConfig,
    routes: appRoutes,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    adsBuilder: admobAds,
    overrides: [if (demo != null) clockProvider.overrideWithValue(demo.clock)],
    onServicesReady: (services) async {
      unawaited(installNotificationSounds());
      // DEMO_FRESH=true: a first launch (welcome, language, city) to
      // walk through; the demo clock still runs.
      if (demo != null && !DemoSetup.fresh) await demo.seed(services);
    },
  );
}
