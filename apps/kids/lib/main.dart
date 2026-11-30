import 'package:app_core/app_core.dart';
import 'package:flutter/services.dart';

import 'config.dart';
import 'game/audio.dart';
import 'l10n/gen/app_localizations.dart';
import 'routes.dart';

Future<void> main() async {
  late final DeviceGameAudio audio;
  await runFactoryApp(
    config: kidsConfig,
    routes: kidsRoutes,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    onServicesReady: (services) async {
      // Full screen while playing: fewer accidental exits for small hands.
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      audio = DeviceGameAudio(
        soundOn: () => services.kv.getBool('kids_sound', fallback: true),
        voiceOn: () => services.kv.getBool('kids_voice', fallback: true),
      );
      await audio.init();
    },
    overrides: [gameAudioProvider.overrideWith((_) => audio)],
  );
}
