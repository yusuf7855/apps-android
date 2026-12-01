import 'dart:ui';

import 'package:app_core/app_core.dart';

import 'location_service.dart';

/// No location plugin on the web; demo builds pretend to be in the demo
/// city (Kadıköy for Turkish) so the first-run flow can be shown.
LocationService createPlatformLocationService() {
  if (!Env.isDemo) return NoopLocationService();
  return switch (PlatformDispatcher.instance.locale.languageCode) {
    'tr' => DemoLocationService(40.99, 29.03),
    'de' => DemoLocationService(52.52, 13.40),
    'fr' => DemoLocationService(48.85, 2.35),
    'es' => DemoLocationService(40.42, -3.70),
    'pt' => DemoLocationService(38.72, -9.14),
    'id' => DemoLocationService(-6.21, 106.85),
    _ => DemoLocationService(51.51, -0.13),
  };
}
