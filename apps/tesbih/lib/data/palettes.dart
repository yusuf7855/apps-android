import 'dart:ui' show Color;

/// The app's looks: simple palette swaps of the shared theme (seed colour
/// and brand gradient). Light and dark follow the phone in every one.
enum TesbihPalette {
  /// Rose gold and plum, the brand (free).
  classic(Color(0xFF8C5A4A), [Color(0xFFC2865E), Color(0xFF4A1942)]),

  /// Honey and walnut, like olive-wood beads.
  olive(Color(0xFF8A5A2B), [Color(0xFFCBA56A), Color(0xFF5B3A1E)]),

  /// Gold on midnight blue.
  night(Color(0xFF2E3F7F), [Color(0xFFE2B65A), Color(0xFF1E2A55)]),

  /// Soft rose to deep rose.
  rose(Color(0xFFB83B6B), [Color(0xFFF29CB4), Color(0xFFA8325E)]),

  /// Fresh green to deep emerald.
  emerald(Color(0xFF0F7A5C), [Color(0xFF5ED3A2), Color(0xFF0B5D4B)]);

  const TesbihPalette(this.seed, this.gradient);

  final Color seed;
  final List<Color> gradient;

  /// Only the brand look is free; the bead themes are premium.
  bool get free => this == classic;
}

/// The palette shown: the chosen one, or classic when it needs premium
/// and there is none (an expired subscription).
TesbihPalette effectivePalette(TesbihPalette chosen, {required bool premium}) =>
    chosen.free || premium ? chosen : TesbihPalette.classic;
