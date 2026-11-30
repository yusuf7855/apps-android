import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

enum Sfx { pop, ding, success, wrong, flip, yum, tap, sparkle }

/// Sound effects + spoken words. Behind an interface so tests stay silent.
abstract class GameAudio {
  Future<void> init();
  void play(Sfx sfx);

  /// Speaks [text] in [languageTag] (e.g. `tr-TR`), interrupting the
  /// previous sentence so prompts never pile up.
  void say(String text, String languageTag);
}

class SilentGameAudio implements GameAudio {
  final played = <Sfx>[];
  final spoken = <String>[];

  @override
  Future<void> init() async {}

  @override
  void play(Sfx sfx) => played.add(sfx);

  @override
  void say(String text, String languageTag) => spoken.add(text);
}

class DeviceGameAudio implements GameAudio {
  DeviceGameAudio({required this.soundOn, required this.voiceOn});

  final bool Function() soundOn;
  final bool Function() voiceOn;
  final _pools = <Sfx, AudioPool>{};
  final _tts = FlutterTts();
  String? _language;

  @override
  Future<void> init() async {
    try {
      // Respect the ringer/silent switch: parents expect that.
      await AudioPlayer.global.setAudioContext(
        AudioContextConfig(respectSilence: true).build(),
      );
      for (final s in Sfx.values) {
        _pools[s] = await AudioPool.createFromAsset(
          path: 'audio/${s.name}.wav',
          maxPlayers: s == Sfx.pop ? 4 : 2,
          playerMode: PlayerMode.lowLatency,
        );
      }
    } catch (e) {
      Log.d('audio', 'sfx init failed: $e');
    }
    try {
      await _tts.setSpeechRate(0.42);
      await _tts.setPitch(1.15);
      await _tts.setVolume(1);
      await _tts.awaitSpeakCompletion(false);
    } catch (e) {
      Log.d('audio', 'tts init failed: $e');
    }
  }

  @override
  void play(Sfx sfx) {
    if (!soundOn()) return;
    final pool = _pools[sfx];
    if (pool == null) return;
    unawaited(pool.start(volume: 0.8).catchError((_) => () async {}));
  }

  @override
  void say(String text, String languageTag) {
    if (!voiceOn()) return;
    unawaited(() async {
      try {
        if (_language != languageTag) {
          await _tts.setLanguage(languageTag);
          _language = languageTag;
        }
        await _tts.stop();
        await _tts.speak(text);
      } catch (e) {
        Log.d('audio', 'tts failed: $e');
      }
    }());
  }
}

/// Overridden in main.dart with [DeviceGameAudio].
final gameAudioProvider = Provider<GameAudio>((_) => SilentGameAudio());
