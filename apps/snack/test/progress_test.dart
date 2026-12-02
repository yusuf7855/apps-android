import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sembast/sembast_memory.dart' as sb;
import 'package:snack_app/config.dart';
import 'package:snack_app/game/levels.dart';
import 'package:snack_app/game/progress.dart';

void main() {
  test('level ids round-trip', () {
    for (final e in allLevels()) {
      final id = levelId(e.world, e.index);
      expect(parseLevelId(id), (world: e.world, index: e.index));
    }
    expect(parseLevelId('0-1'), isNull);
    expect(parseLevelId('4-1'), isNull);
    expect(parseLevelId('1-13'), isNull);
    expect(parseLevelId('x'), isNull);
  });

  test('levels open one after another; worlds 2–3 need the unlock', () {
    const best = <String, int>{'1-1': 3, '1-2': 1};
    expect(levelOpen(best, 0, 0, unlocked: false), isTrue);
    expect(levelOpen(best, 0, 2, unlocked: false), isTrue);
    expect(levelOpen(best, 0, 3, unlocked: false), isFalse);
    expect(worldOpen(1, unlocked: false), isFalse);
    expect(levelOpen(best, 1, 0, unlocked: false), isFalse);
    // Unlocked: the first level of every world is open right away.
    expect(levelOpen(best, 1, 0, unlocked: true), isTrue);
    expect(levelOpen(best, 2, 0, unlocked: true), isTrue);
    expect(levelOpen(best, 2, 1, unlocked: true), isFalse);
  });

  test('next level, current level and current world', () {
    expect(nextLevel(0, 0), (world: 0, index: 1));
    expect(nextLevel(0, 11), (world: 1, index: 0));
    expect(nextLevel(2, 11), isNull);
    final best = {for (var i = 0; i < 12; i++) levelId(0, i): 3};
    expect(currentLevel(best, 0), 11, reason: 'all done: the last one');
    expect(currentLevel(const {}, 0), 0);
    expect(currentWorld(best, unlocked: false), 0);
    expect(currentWorld(best, unlocked: true), 1);
    expect(totalStars({'1-1': 3, '1-2': 2}), 5);
    expect(worldStars({'1-1': 3, '2-1': 2}, 1), 2);
  });

  test(
    'results keep the best star count and live in a backed-up store',
    () async {
      expect(snackConfig.backupStores, contains(kProgressStore));
      final db = await LocalDb.open(
        'snack_test',
        factory: sb.newDatabaseFactoryMemory(),
      );
      final store = progressStoreOf(db);
      await recordResult(store, '1-1', 2);
      await recordResult(store, '1-1', 1);
      expect((await store.get('1-1'))!.stars, 2);
      await recordResult(store, '1-1', 3);
      expect((await store.get('1-1'))!.stars, 3);
      final all = await store.getAll();
      expect(all.single.id, '1-1');
    },
  );

  test('kids mode: no ads, analytics or review prompts', () {
    expect(snackConfig.kidsMode, isTrue);
    expect(snackConfig.showPaywallAfterOnboarding, isFalse);
    expect(snackConfig.fontFamily, 'Baloo2');
  });
}
