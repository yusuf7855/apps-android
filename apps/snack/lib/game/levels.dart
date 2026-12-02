import 'level.dart';
import 'levels/world1.dart';
import 'levels/world2.dart';
import 'levels/world3.dart';

/// A themed world of levels with its own friend and scenery.
enum WorldTheme { meadow, clouds, beach }

class WorldDef {
  const WorldDef(this.theme, this.levels, {required this.free});
  final WorldTheme theme;
  final List<LevelDef> levels;

  /// Playable without the one-time unlock.
  final bool free;
}

const kWorlds = [
  WorldDef(WorldTheme.meadow, kMeadowLevels, free: true),
  WorldDef(WorldTheme.clouds, kCloudLevels, free: false),
  WorldDef(WorldTheme.beach, kBeachLevels, free: false),
];

/// Stable id of a level, e.g. `1-3` (world 1, level 3; both 1-based).
String levelId(int world, int level) => '${world + 1}-${level + 1}';

/// Every level with its world and index, in play order.
Iterable<({int world, int index, LevelDef level})> allLevels() sync* {
  for (var w = 0; w < kWorlds.length; w++) {
    final levels = kWorlds[w].levels;
    for (var i = 0; i < levels.length; i++) {
      yield (world: w, index: i, level: levels[i]);
    }
  }
}
