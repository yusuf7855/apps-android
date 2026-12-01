import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';

@immutable
class KidsProgress {
  const KidsProgress({
    required this.stars,
    required this.memoryLevel,
    required this.soundOn,
    required this.voiceOn,
  });

  /// Total stars collected across all games.
  final int stars;

  /// Highest memory level index reached (0-based).
  final int memoryLevel;
  final bool soundOn;
  final bool voiceOn;

  KidsProgress copyWith({
    int? stars,
    int? memoryLevel,
    bool? soundOn,
    bool? voiceOn,
  }) => KidsProgress(
    stars: stars ?? this.stars,
    memoryLevel: memoryLevel ?? this.memoryLevel,
    soundOn: soundOn ?? this.soundOn,
    voiceOn: voiceOn ?? this.voiceOn,
  );
}

final progressProvider = NotifierProvider<ProgressNotifier, KidsProgress>(
  ProgressNotifier.new,
);

class ProgressNotifier extends Notifier<KidsProgress> {
  KvStore get _kv => ref.read(kvStoreProvider);

  @override
  KidsProgress build() {
    final kv = ref.watch(kvStoreProvider);
    return KidsProgress(
      stars: kv.getInt('kids_stars') ?? 0,
      memoryLevel: kv.getInt('kids_memory_level') ?? 0,
      soundOn: kv.getBool('kids_sound', fallback: true),
      voiceOn: kv.getBool('kids_voice', fallback: true),
    );
  }

  Future<void> addStars(int n) async {
    state = state.copyWith(stars: state.stars + n);
    await _kv.set('kids_stars', state.stars);
  }

  Future<void> reachMemoryLevel(int level) async {
    if (level <= state.memoryLevel) return;
    state = state.copyWith(memoryLevel: level);
    await _kv.set('kids_memory_level', level);
  }

  Future<void> setSound(bool on) async {
    state = state.copyWith(soundOn: on);
    await _kv.set('kids_sound', on);
  }

  Future<void> setVoice(bool on) async {
    state = state.copyWith(voiceOn: on);
    await _kv.set('kids_voice', on);
  }
}

/// Everything unlocked (one-time purchase = core "premium" entitlement;
/// everything is open in a build that sells nothing).
final unlockedProvider = Provider<bool>(
  (ref) => ref.watch(premiumUnlockedProvider),
);
