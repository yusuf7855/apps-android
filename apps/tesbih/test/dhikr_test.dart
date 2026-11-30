import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tesbih_app/data/dhikr.dart';
import 'package:tesbih_app/l10n/gen/app_localizations.dart';
import 'package:tesbih_app/ui/format.dart';

const _languages = ['en', 'tr', 'de', 'es', 'fr', 'pt', 'id'];

/// The letters of each Arabic text without its vowel marks, typed out a
/// second time: a slip in either copy fails the test.
const _skeletons = {
  'subhanallah': 'سبحان الله',
  'alhamdulillah': 'الحمد لله',
  'allahuakbar': 'الله أكبر',
  'tahlil': 'لا إله إلا الله',
  'istighfar': 'أستغفر الله',
  'salawat': 'اللهم صل على سيدنا محمد',
  'hawqala': 'لا حول ولا قوة إلا بالله',
  'bihamdihi': 'سبحان الله وبحمده',
  'azim': 'سبحان الله العظيم',
  'hasbunallah': 'حسبنا الله ونعم الوكيل',
  'rahman': 'يا رحمن يا رحيم',
  'afw': 'اللهم إنك عفو تحب العفو فاعف عني',
};

const _closingSkeleton =
    'لا إله إلا الله وحده لا شريك له، له الملك وله الحمد، '
    'وهو على كل شيء قدير';

// Vowel marks (harakat), tanwin, shadda, sukun, superscript alef.
const _fatha = 0x064E, _damma = 0x064F, _kasra = 0x0650;
const _tanwin = {0x064B, 0x064C, 0x064D};
const _shadda = 0x0651, _sukun = 0x0652, _daggerAlef = 0x0670;
const _vowels = {_fatha, _damma, _kasra, ..._tanwin};

bool _isMark(int c) => (c >= 0x064B && c <= 0x0652) || c == _daggerAlef;

bool _isLetter(int c) => c >= 0x0621 && c <= 0x064A;

String _strip(String s) =>
    String.fromCharCodes(s.runes.where((c) => !_isMark(c)));

/// Problems in a vocalised Arabic string: foreign characters, marks
/// without a letter, two vowels on one letter, a shadda without its
/// vowel, a sukun with a vowel, tanwin inside a word.
List<String> _problems(String text) {
  final problems = <String>[];
  if (text.trim() != text || text.contains('  ')) problems.add('spacing');
  for (final c in text.runes) {
    if (!_isLetter(c) && !_isMark(c) && c != 0x20 && c != 0x060C) {
      problems.add('character U+${c.toRadixString(16)}');
    }
  }
  final words = text.replaceAll('،', '').split(' ');
  for (final word in words) {
    final runes = word.runes.toList();
    if (runes.isEmpty || _isMark(runes.first)) {
      problems.add('word starts with a mark: $word');
      continue;
    }
    // Group each letter with the marks after it.
    final groups = <List<int>>[];
    for (final c in runes) {
      if (_isLetter(c)) {
        groups.add([c]);
      } else if (groups.isNotEmpty) {
        groups.last.add(c);
      }
    }
    for (final (i, g) in groups.indexed) {
      final marks = g.skip(1).toList();
      final vowels = marks.where(_vowels.contains).length;
      if (vowels > 1) problems.add('two vowels in $word');
      if (marks.toSet().length != marks.length) problems.add('repeat in $word');
      if (marks.contains(_shadda) && vowels != 1) {
        problems.add('shadda without one vowel in $word');
      }
      if (marks.contains(_sukun) && (vowels > 0 || marks.contains(_shadda))) {
        problems.add('sukun with a vowel in $word');
      }
      if (marks.any(_tanwin.contains) && i != groups.length - 1) {
        problems.add('tanwin inside $word');
      }
      if (marks.contains(_daggerAlef) && !marks.contains(_fatha)) {
        problems.add('dagger alef without fatha in $word');
      }
    }
  }
  return problems;
}

void main() {
  test('presets: unique ids, Arabic, sensible default targets', () {
    expect(kPresets.map((d) => d.id).toSet(), hasLength(kPresets.length));
    expect(kPresetsById.keys, _skeletons.keys);
    for (final d in kPresets) {
      expect(d.isCustom, isFalse, reason: d.id);
      expect(d.hasArabic, isTrue, reason: d.id);
      expect(d.target, anyOf(33, 100), reason: d.id);
    }
    // The tesbihat dhikr are presets, 33 each.
    for (final id in kGuidedSteps) {
      expect(kPresetsById[id]!.target, kGuidedPerStep);
    }
    expect(kPresetsById[kAfw], isNotNull);
  });

  test('the Arabic letters match a second, unvocalised copy', () {
    for (final d in kPresets) {
      expect(_strip(d.arabic!), _skeletons[d.id], reason: d.id);
    }
    expect(_strip(kClosingTehlil), _closingSkeleton);
  });

  test('the vowel marks are well formed', () {
    for (final text in [for (final d in kPresets) d.arabic!, kClosingTehlil]) {
      expect(_problems(text), isEmpty, reason: text);
    }
    // The checker itself catches slips.
    expect(_problems('سُبْحَانَ اللّهِ'), isNotEmpty); // shadda without vowel
    expect(_problems('سُبْحَاَنَ'), isEmpty);
    expect(_problems('سُبُحَانَ'), isEmpty);
    expect(_problems('سُُبْحَانَ'), isNotEmpty); // repeated damma
    expect(_problems('سَُبْحَانَ'), isNotEmpty); // two vowels
    expect(_problems('عَفُوٌّ تُحِبُّ'), isEmpty);
    expect(_problems('عَفٌوّ'), isNotEmpty); // tanwin inside a word
    expect(_problems('Allah'), isNotEmpty);
  });

  test('"Allah" always carries its shadda', () {
    final word = RegExp(
      '[البوفَ-ْ]*'
      'ل[َ-ْ]*ل[َ-ْ]*ه',
    );
    for (final text in [for (final d in kPresets) d.arabic!, kClosingTehlil]) {
      for (final m in word.allMatches(text)) {
        final w = m.group(0)!;
        if (!_strip(w).contains('لله')) continue;
        expect(w, contains('ّ'), reason: w);
      }
    }
  });

  test('every preset has a name and a meaning in every language', () {
    for (final lang in _languages) {
      final l10n = lookupAppLocalizations(Locale(lang));
      final names = <String>{};
      final meanings = <String>{};
      for (final d in kPresets) {
        final name = dhikrName(l10n, d);
        final meaning = dhikrMeaning(l10n, d);
        expect(name.trim(), isNotEmpty, reason: '$lang ${d.id}');
        expect(meaning?.trim(), isNotEmpty, reason: '$lang ${d.id}');
        expect(name, isNot(meaning), reason: '$lang ${d.id}');
        // Transliterations are Latin script, never the Arabic.
        expect(RegExp('[؀-ۿ]').hasMatch(name), isFalse);
        names.add(name);
        meanings.add(meaning!);
      }
      expect(names, hasLength(kPresets.length), reason: lang);
      expect(meanings, hasLength(kPresets.length), reason: lang);
      expect(l10n.closingTehlil, isNotEmpty);
      expect(l10n.closingTehlilMeaning, isNotEmpty);
    }
  });

  test('transliteration follows each language', () {
    String name(String lang, String id) =>
        dhikrName(lookupAppLocalizations(Locale(lang)), kPresetsById[id]!);
    expect(name('tr', kSubhanallah), 'Sübhânallah');
    expect(name('tr', kAlhamdulillah), 'Elhamdülillah');
    expect(name('tr', 'istighfar'), 'Estağfirullah');
    expect(name('en', kSubhanallah), 'SubhanAllah');
    expect(name('id', kSubhanallah), 'Subhanallah');
    expect(name('id', 'salawat'), "Allahumma shalli 'ala sayyidina Muhammad");
    expect(name('fr', kAllahuAkbar), 'Allahou akbar');
    // Meanings in the UI language.
    String meaning(String lang, String id) =>
        dhikrMeaning(lookupAppLocalizations(Locale(lang)), kPresetsById[id]!)!;
    expect(meaning('tr', kAllahuAkbar), 'Allah en büyüktür');
    expect(meaning('en', 'tahlil'), 'There is no god but Allah');
    expect(meaning('id', kAlhamdulillah), 'Segala puji bagi Allah');
    expect(meaning('de', 'istighfar'), 'Ich bitte Allah um Vergebung');
  });

  test('custom dhikr: names and Arabic are trimmed and clipped', () {
    final d = Dhikr.fromMap('c-1', {
      'name': '  ${'x' * 60}  ',
      'arabic': '   ',
      'target': -4,
      'createdAt': 1000,
    });
    expect(d.isCustom, isTrue);
    expect(d.name, hasLength(kMaxDhikrNameLength));
    expect(d.arabic, isNull);
    expect(d.hasArabic, isFalse);
    expect(d.target, kEndless);
    expect(Dhikr.fromMap('c-2', {'target': 50000}).target, kMaxTarget);
    const mine = Dhikr(
      id: 'c-3',
      name: 'Ya Latif',
      arabic: 'يَا لَطِيفُ',
      target: 129,
    );
    expect(Dhikr.fromMap(mine.id, mine.toMap()), mine);
    final l10n = lookupAppLocalizations(const Locale('en'));
    expect(dhikrName(l10n, mine), 'Ya Latif');
    expect(dhikrMeaning(l10n, mine), isNull);
    // Only Arabic: the Arabic is its name.
    expect(
      dhikrName(l10n, const Dhikr(id: 'c-4', arabic: 'يَا لَطِيفُ')),
      'يَا لَطِيفُ',
    );
  });

  test('custom dhikr: three free, then premium', () {
    expect(canAddCustomDhikr(customCount: 0, free: 3, premium: false), isTrue);
    expect(canAddCustomDhikr(customCount: 2, free: 3, premium: false), isTrue);
    expect(canAddCustomDhikr(customCount: 3, free: 3, premium: false), isFalse);
    expect(canAddCustomDhikr(customCount: 30, free: 3, premium: true), isTrue);
    expect(kDefaultFreeCustomDhikr, 3);
  });
}
