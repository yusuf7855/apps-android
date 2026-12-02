import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Synthesized sound effects in assets/audio (see tool/make_sounds.py).
enum Sfx {
  tap,
  snip,
  pop,
  burst,
  bloop,
  boing,
  munch,
  star1,
  star2,
  star3,
  cheer,
  whoosh,
  poof,
  thud,
  clack,
  oops,
}

/// Sound effects behind an interface, so tests and previews stay silent.
abstract class GameAudio {
  Future<void> init();

  /// Plays [sfx] at [volume] (0–1); a no-op when sound is off.
  void play(Sfx sfx, {double volume = 1});
}

class SilentGameAudio implements GameAudio {
  final played = <Sfx>[];

  @override
  Future<void> init() async {}

  @override
  void play(Sfx sfx, {double volume = 1}) => played.add(sfx);
}

class DeviceGameAudio implements GameAudio {
  DeviceGameAudio({required this.soundOn});

  final bool Function() soundOn;
  final _pools = <Sfx, AudioPool>{};

  @override
  Future<void> init() async {
    try {
      // Respect the ringer / silent switch: parents expect that.
      await AudioPlayer.global.setAudioContext(
        AudioContextConfig(respectSilence: true).build(),
      );
      for (final s in Sfx.values) {
        _pools[s] = await AudioPool.createFromAsset(
          path: 'audio/${s.name}.wav',
          maxPlayers: switch (s) {
            Sfx.thud || Sfx.boing || Sfx.snip || Sfx.pop => 3,
            _ => 2,
          },
          playerMode: PlayerMode.lowLatency,
        );
      }
    } catch (e) {
      Log.d('audio', 'sfx init failed: $e');
    }
  }

  @override
  void play(Sfx sfx, {double volume = 1}) {
    if (!soundOn()) return;
    final pool = _pools[sfx];
    if (pool == null) return;
    unawaited(
      pool
          .start(volume: (0.85 * volume).clamp(0.0, 1.0))
          .catchError((_) => () async {}),
    );
  }
}

/// Overridden in main.dart with [DeviceGameAudio].
final gameAudioProvider = Provider<GameAudio>((_) => SilentGameAudio());
