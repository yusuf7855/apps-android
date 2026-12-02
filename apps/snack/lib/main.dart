import 'package:app_core/app_core.dart';
import 'package:flutter/services.dart';

import 'config.dart';
import 'game/audio.dart';
import 'game/progress.dart';
import 'l10n/gen/app_localizations.dart';
import 'routes.dart';

Future<void> main() async {
  late final DeviceGameAudio audio;
  await runFactoryApp(
    config: snackConfig,
    routes: snackRoutes,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    onServicesReady: (services) async {
      // Full screen while playing: fewer accidental exits for small hands.
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      audio = DeviceGameAudio(
        soundOn: () => services.kv.getBool(kSoundKey, fallback: true),
      );
      await audio.init();
      await seedDemoProgress(services.db);
    },
    overrides: [gameAudioProvider.overrideWith((_) => audio)],
  );
}
