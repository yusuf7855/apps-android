import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'levels.dart';

/// Document store with the best result per level; listed in
/// `AppConfig.backupStores`, so it moves to a new phone with a backup.
const kProgressStore = 'progress';

class LevelRecord {
  const LevelRecord(this.id, this.stars);

  factory LevelRecord.fromMap(String id, Map<String, Object?> map) =>
      LevelRecord(id, ((map['stars'] as num?)?.toInt() ?? 0).clamp(0, 3));

  /// Level id, e.g. `1-3` (see [levelId]).
  final String id;

  /// Best number of stars (0–3).
  final int stars;

  Map<String, Object?> toMap() => {'stars': stars};
}

DocStore<LevelRecord> progressStoreOf(LocalDb db) => DocStore<LevelRecord>(
  db,
  kProgressStore,
  fromMap: LevelRecord.fromMap,
  toMap: (r) => r.toMap(),
);

final progressStoreProvider = Provider<DocStore<LevelRecord>>(
  (ref) => progressStoreOf(ref.watch(localDbProvider)),
);

/// Best stars per finished level id ('1-3' → 2). A level missing from the
/// map was never finished. Re-emits after a backup restore too.
final progressProvider = StreamProvider<Map<String, int>>(
  (ref) => ref
      .watch(progressStoreProvider)
      .watchAll()
      .map((records) => {for (final r in records) r.id: r.stars}),
);

/// Saves a finished level, keeping the best star count.
Future<void> recordResult(
  DocStore<LevelRecord> store,
  String id,
  int stars,
) async {
  final previous = await store.get(id);
  if (previous != null && previous.stars >= stars) return;
  await store.put(id, LevelRecord(id, stars));
}

/// Worlds after the first need the one-time unlock ([unlocked]: see
/// [worldsUnlockedProvider]).
bool worldOpen(int world, {required bool unlocked}) =>
    kWorlds[world].free || unlocked;

/// A level is open when its world is and the level before it is finished
/// (the first level of an open world is always open).
bool levelOpen(
  Map<String, int> best,
  int world,
  int index, {
  required bool unlocked,
}) =>
    worldOpen(world, unlocked: unlocked) &&
    (index == 0 || best.containsKey(levelId(world, index - 1)));

int totalStars(Map<String, int> best) =>
    best.values.fold(0, (sum, s) => sum + s);

int worldStars(Map<String, int> best, int world) => [
  for (var i = 0; i < kWorlds[world].levels.length; i++)
    best[levelId(world, i)] ?? 0,
].fold(0, (a, b) => a + b);

/// The level after ([world], [index]) in play order, or null after the
/// last one.
({int world, int index})? nextLevel(int world, int index) {
  if (index + 1 < kWorlds[world].levels.length) {
    return (world: world, index: index + 1);
  }
  if (world + 1 < kWorlds.length) return (world: world + 1, index: 0);
  return null;
}

/// The level to play next in [world]: the first one not finished yet (the
/// last one when all are).
int currentLevel(Map<String, int> best, int world) {
  final levels = kWorlds[world].levels;
  for (var i = 0; i < levels.length; i++) {
    if (!best.containsKey(levelId(world, i))) return i;
  }
  return levels.length - 1;
}

/// The world to open the map on: the first one with an open, unfinished
/// level.
int currentWorld(Map<String, int> best, {required bool unlocked}) {
  for (var w = 0; w < kWorlds.length; w++) {
    if (!worldOpen(w, unlocked: unlocked)) break;
    final levels = kWorlds[w].levels;
    if (!List.generate(
      levels.length,
      (i) => levelId(w, i),
    ).every(best.containsKey)) {
      return w;
    }
  }
  return 0;
}

/// Parses `1-3` into world 0, index 2 (null for an unknown id).
({int world, int index})? parseLevelId(String id) {
  final parts = id.split('-');
  if (parts.length != 2) return null;
  final w = int.tryParse(parts[0]);
  final i = int.tryParse(parts[1]);
  if (w == null || i == null) return null;
  if (w < 1 || w > kWorlds.length) return null;
  if (i < 1 || i > kWorlds[w - 1].levels.length) return null;
  return (world: w - 1, index: i - 1);
}

/// Store screenshots and demos (`--dart-define=DEMO_DATA=true`) open on a
/// map in mid-progress.
Future<void> seedDemoProgress(LocalDb db) async {
  if (!Env.isDemo) return;
  final store = progressStoreOf(db);
  if (await store.count() > 0) return;
  const twoStars = {'1-4', '1-9', '2-3'};
  await store.putAll({
    for (var i = 0; i < 12; i++)
      levelId(0, i): LevelRecord(
        levelId(0, i),
        twoStars.contains(levelId(0, i)) ? 2 : 3,
      ),
    for (var i = 0; i < 5; i++)
      levelId(1, i): LevelRecord(
        levelId(1, i),
        twoStars.contains(levelId(1, i)) ? 2 : 3,
      ),
  });
}

/// Sound effects on/off (parents area), kept in the key-value store.
final soundOnProvider = NotifierProvider<SoundOnNotifier, bool>(
  SoundOnNotifier.new,
);

const kSoundKey = 'snack_sound';

class SoundOnNotifier extends Notifier<bool> {
  @override
  bool build() => ref.watch(kvStoreProvider).getBool(kSoundKey, fallback: true);

  Future<void> set(bool on) async {
    state = on;
    await ref.read(kvStoreProvider).set(kSoundKey, on);
  }
}

/// Whether the one-time unlock can be bought on this build: payments are
/// configured (a RevenueCat key for this platform at build time). Without
/// them the game shows no purchase UI anywhere and every world just plays.
/// Every purchase entry point checks this one flag.
// TODO(core-merge): use premiumAvailableProvider.
final purchasesAvailableProvider = Provider<bool>((ref) {
  final key = ref.watch(appConfigProvider).purchases.keyForPlatform;
  return key != null && key.isNotEmpty;
});

/// Every world plays: the one-time unlock was bought, or it cannot be
/// bought here. Every world lock checks this one flag.
// TODO(core-merge): use premiumUnlockedProvider.
final worldsUnlockedProvider = Provider<bool>(
  (ref) => ref.watch(premiumProvider) || !ref.watch(purchasesAvailableProvider),
);
