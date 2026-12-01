import 'package:material_ui/material_ui.dart';

import 'level.dart';
import 'levels.dart';

/// 3D art (Microsoft Fluent Emoji, MIT) bundled in assets/art/.
String art(String name) => 'assets/art/$name.webp';

String snackArt(Snack s) => art(s.name);

/// The hungry friend of each world (drawn in code so it can blink, look at
/// the snack, open its mouth and munch).
enum Species { hamster, lamb, seal }

/// Colours, friend and decorations of one world.
@immutable
class WorldStyle {
  const WorldStyle({
    required this.species,
    required this.skyTop,
    required this.skyBottom,
    required this.groundTop,
    required this.groundBottom,
    required this.groundEdge,
    required this.rockLight,
    required this.rockDark,
    required this.vine,
    required this.vineDark,
    required this.accent,
    required this.badge,
    required this.decor,
  });

  final Species species;
  final Color skyTop;
  final Color skyBottom;

  /// Ground slab: body gradient and the grass / cloud / sand rim on top.
  final Color groundTop;
  final Color groundBottom;
  final Color groundEdge;
  final Color rockLight;
  final Color rockDark;
  final Color vine;
  final Color vineDark;

  /// Buttons and level badges.
  final Color accent;

  /// Art for the world's badge on the map.
  final String badge;

  /// Small art scattered on the map.
  final List<String> decor;
}

const kWorldStyles = {
  WorldTheme.meadow: WorldStyle(
    species: Species.hamster,
    skyTop: Color(0xFF6CCBFF),
    skyBottom: Color(0xFFE6F8FF),
    groundTop: Color(0xFFB07A4B),
    groundBottom: Color(0xFF7D5233),
    groundEdge: Color(0xFF6FD15A),
    rockLight: Color(0xFFB9C3CC),
    rockDark: Color(0xFF7D8A96),
    vine: Color(0xFF5DBE45),
    vineDark: Color(0xFF2E8A3A),
    accent: Color(0xFF34B26A),
    badge: 'sunflower',
    decor: ['tulip', 'blossom', 'ladybug', 'clover', 'butterfly', 'bee'],
  ),
  WorldTheme.clouds: WorldStyle(
    species: Species.lamb,
    skyTop: Color(0xFFB79BFF),
    skyBottom: Color(0xFFFFE1F1),
    groundTop: Color(0xFFFFFFFF),
    groundBottom: Color(0xFFE7DBFF),
    groundEdge: Color(0xFFFFFFFF),
    rockLight: Color(0xFFC9B8F0),
    rockDark: Color(0xFF8E77C9),
    vine: Color(0xFFFF7EB6),
    vineDark: Color(0xFFD9468D),
    accent: Color(0xFF9B6BFF),
    badge: 'cloud',
    decor: ['balloon', 'rainbow', 'shooting_star', 'sparkles', 'candy'],
  ),
  WorldTheme.beach: WorldStyle(
    species: Species.seal,
    skyTop: Color(0xFF34C6E8),
    skyBottom: Color(0xFFFFF4D6),
    groundTop: Color(0xFFF7DCA0),
    groundBottom: Color(0xFFE5B46A),
    groundEdge: Color(0xFFFFEDC2),
    rockLight: Color(0xFFE9A98A),
    rockDark: Color(0xFFB8735A),
    vine: Color(0xFF3FBF8F),
    vineDark: Color(0xFF1F8A66),
    accent: Color(0xFF16A7C9),
    badge: 'palm',
    decor: ['shell', 'crab', 'fish', 'hibiscus', 'wave'],
  ),
};

WorldStyle styleOf(int world) => kWorldStyles[kWorlds[world].theme]!;

/// Balloon colours (BalloonDef.color picks one).
const kBalloonColors = [
  (Color(0xFFFF4F7B), Color(0xFFFFA3BC)),
  (Color(0xFF3D8BFF), Color(0xFF9CC4FF)),
  (Color(0xFFFFB31A), Color(0xFFFFDC8A)),
  (Color(0xFF2FC46B), Color(0xFF94EBB5)),
  (Color(0xFFA35BFF), Color(0xFFD6B4FF)),
];
