import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';

/// Languages the Quran verses come translated into (Arabic is always
/// shown). Separate from the app language: a German-speaking Turk may
/// want the Turkish meal.
enum MealLanguage { tr, en, id }

extension MealLanguageX on MealLanguage {
  /// The default for an app language.
  static MealLanguage defaultFor(String languageCode) => switch (languageCode) {
    'tr' => MealLanguage.tr,
    'id' => MealLanguage.id,
    _ => MealLanguage.en,
  };
}

/// One verse or a short passage of consecutive verses.
@immutable
class Verse {
  const Verse({
    required this.ref,
    required this.surah,
    required this.from,
    required this.to,
    required this.arabic,
    required this.meals,
    this.themes = const [],
  });

  /// "2:186" or "94:5-6".
  final String ref;
  final int surah;
  final int from;
  final int to;

  /// One string per verse, exactly as in the source.
  final List<String> arabic;

  /// Translation per meal language, one string per verse.
  final Map<MealLanguage, List<String>> meals;
  final List<String> themes;

  List<int> get ayahs => [for (var a = from; a <= to; a++) a];

  /// The translation as one paragraph.
  String meal(MealLanguage lang) => meals[lang]!.join(' ');

  factory Verse.fromJson(Map<String, Object?> json) {
    List<String> list(Object? v) => [for (final s in v! as List) s as String];
    return Verse(
      ref: json['ref']! as String,
      surah: json['s']! as int,
      from: json['a']! as int,
      to: json['b']! as int,
      arabic: list(json['ar']),
      meals: {for (final l in MealLanguage.values) l: list(json[l.name])},
      themes: list(json['themes'] ?? const []),
    );
  }

  @override
  bool operator ==(Object other) => other is Verse && other.ref == ref;

  @override
  int get hashCode => ref.hashCode;

  @override
  String toString() => 'Verse($ref)';
}

/// The verse asset (assets/data/verses.json, made by tool/build_verses.py):
/// the curated daily verses and one verse per day of Ramadan.
class VerseBook {
  VerseBook._(this.daily, this.ramadan, this._surahs);

  final List<Verse> daily;
  final List<Verse> ramadan;
  final Map<int, Map<String, String>> _surahs;

  /// The first day of the daily rotation.
  static final epoch = DateTime(2026, 1, 1);

  static VerseBook parse(String jsonText) {
    final json = jsonDecode(jsonText) as Map<String, Object?>;
    List<Verse> verses(String key) => [
      for (final v in json[key]! as List)
        Verse.fromJson(Map<String, Object?>.from(v as Map)),
    ];
    final surahs = (json['surahs']! as Map).map(
      (k, v) =>
          MapEntry(int.parse(k as String), Map<String, String>.from(v as Map)),
    );
    return VerseBook._(verses('daily'), verses('ramadan'), surahs);
  }

  Verse? byRef(String ref) {
    for (final v in daily) {
      if (v.ref == ref) return v;
    }
    for (final v in ramadan) {
      if (v.ref == ref) return v;
    }
    return null;
  }

  /// The surah's name for an app language (Turkish and Indonesian names,
  /// the common transliteration otherwise).
  String surahName(int surah, String languageCode) {
    final names = _surahs[surah] ?? const {};
    return names[languageCode] ?? names['en'] ?? '$surah';
  }

  String surahArabic(int surah) => _surahs[surah]?['ar'] ?? '';

  /// "Bakara 2:186".
  String reference(Verse v, String languageCode) =>
      '${surahName(v.surah, languageCode)} ${v.ref}';

  /// The verse of [date]; [slot] 1 and 2 are the extra verses of the day
  /// (premium). Deterministic: every phone shows the same verse on the
  /// same day, the three slots never repeat each other and the rotation
  /// goes through every verse.
  Verse forDay(DateTime date, {int slot = 0}) {
    final day = Dates.daysBetween(epoch, date);
    final i = (3 * day + slot) % daily.length;
    return daily[i < 0 ? i + daily.length : i];
  }

  /// The verse for the [day]th day of Ramadan (1-based).
  Verse ramadanDay(int day) => ramadan[(day - 1).clamp(0, ramadan.length - 1)];
}
