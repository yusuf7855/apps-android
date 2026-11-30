import 'package:flutter/foundation.dart';

/// A dhikr to count: a built-in preset (its transliteration and meaning per
/// language are in the ARB files) or one of the user's own ([isCustom]).
@immutable
class Dhikr {
  const Dhikr({
    required this.id,
    this.arabic,
    this.name,
    this.target = 33,
    this.createdAt,
  });

  final String id;

  /// The Arabic text (always set for presets, optional for custom dhikr).
  final String? arabic;

  /// Custom dhikr only: the name the user typed.
  final String? name;

  /// The default target (one round); [kEndless] counts without one.
  final int target;
  final DateTime? createdAt;

  bool get isCustom => id.startsWith(kCustomDhikrPrefix);

  bool get hasArabic => arabic != null && arabic!.isNotEmpty;

  Dhikr copyWith({String? name, String? Function()? arabic, int? target}) =>
      Dhikr(
        id: id,
        arabic: arabic == null ? this.arabic : arabic(),
        name: name ?? this.name,
        target: target ?? this.target,
        createdAt: createdAt,
      );

  Map<String, Object?> toMap() => {
    'name': name,
    'arabic': arabic,
    'target': target,
    'createdAt': createdAt?.millisecondsSinceEpoch,
  };

  static Dhikr fromMap(String id, Map<String, Object?> m) {
    final created = (m['createdAt'] as num?)?.toInt();
    final arabic = clip(
      (m['arabic'] as String? ?? '').trim(),
      kMaxArabicLength,
    );
    return Dhikr(
      id: id,
      name: clip((m['name'] as String? ?? '').trim(), kMaxDhikrNameLength),
      arabic: arabic.isEmpty ? null : arabic,
      target: sanitizeTarget((m['target'] as num?)?.toInt() ?? 33),
      createdAt: created == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(created),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Dhikr &&
      other.id == id &&
      other.arabic == arabic &&
      other.name == name &&
      other.target == target &&
      other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(id, arabic, name, target, createdAt);

  @override
  String toString() => 'Dhikr($id, ${name ?? arabic}, target $target)';
}

String clip(String s, int max) => s.length > max ? s.substring(0, max) : s;

/// A target of 0: count without an end (in rounds of [kEndlessRound]).
const kEndless = 0;

/// Beads in one round when there is no target (a 33-bead tasbih).
const kEndlessRound = 33;

/// The targets offered as chips; any other 1…[kMaxTarget] is "custom".
const kTargetChoices = <int>[33, 99, 100, kEndless];
const kMaxTarget = 9999;

int sanitizeTarget(int target) =>
    target <= 0 ? kEndless : (target > kMaxTarget ? kMaxTarget : target);

const kCustomDhikrPrefix = 'c-';
const kMaxDhikrNameLength = 40;
const kMaxArabicLength = 120;

/// Custom dhikr without premium (remote config `tesbih.freeCustomDhikr`).
const kDefaultFreeCustomDhikr = 3;

bool canAddCustomDhikr({
  required int customCount,
  required int free,
  required bool premium,
}) => premium || customCount < free;

// ---------------------------------------------------------------------------
// Presets
//
// Arabic follows the vocalised "simple" orthography of the Tanzil Quran text
// (اللَّهِ without a dagger alif, إِلَٰهَ / رَحْمَٰنُ with one). Every string
// is checked letter by letter in test/dhikr_test.dart.

const kSubhanallah = 'subhanallah';
const kAlhamdulillah = 'alhamdulillah';
const kAllahuAkbar = 'allahuakbar';

/// The Ramadan suggestion: the prayer for Laylat al-Qadr.
const kAfw = 'afw';

const kPresets = <Dhikr>[
  Dhikr(id: kSubhanallah, arabic: 'سُبْحَانَ اللَّهِ', target: 33),
  Dhikr(id: kAlhamdulillah, arabic: 'الْحَمْدُ لِلَّهِ', target: 33),
  Dhikr(id: kAllahuAkbar, arabic: 'اللَّهُ أَكْبَرُ', target: 33),
  Dhikr(id: 'tahlil', arabic: 'لَا إِلَٰهَ إِلَّا اللَّهُ', target: 100),
  Dhikr(id: 'istighfar', arabic: 'أَسْتَغْفِرُ اللَّهَ', target: 100),
  Dhikr(
    id: 'salawat',
    arabic: 'اللَّهُمَّ صَلِّ عَلَى سَيِّدِنَا مُحَمَّدٍ',
    target: 100,
  ),
  Dhikr(
    id: 'hawqala',
    arabic: 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
    target: 33,
  ),
  Dhikr(id: 'bihamdihi', arabic: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ', target: 100),
  Dhikr(id: 'azim', arabic: 'سُبْحَانَ اللَّهِ الْعَظِيمِ', target: 33),
  Dhikr(
    id: 'hasbunallah',
    arabic: 'حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ',
    target: 33,
  ),
  Dhikr(id: 'rahman', arabic: 'يَا رَحْمَٰنُ يَا رَحِيمُ', target: 33),
  Dhikr(
    id: kAfw,
    arabic: 'اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي',
    target: 33,
  ),
];

final kPresetsById = {for (final d in kPresets) d.id: d};

/// The words that complete the hundred after the tesbihat (Sahih Muslim):
/// shown as text at the end of the guided mode, not counted.
const kClosingTehlil =
    'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، '
    'لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، '
    'وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ';

/// The after-prayer tesbihat: 33 of each, in this order.
const kGuidedSteps = <String>[kSubhanallah, kAlhamdulillah, kAllahuAkbar];
const kGuidedPerStep = 33;
