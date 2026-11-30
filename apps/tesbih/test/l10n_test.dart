import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tesbih_app/data/palettes.dart';
import 'package:tesbih_app/l10n/gen/app_localizations.dart';
import 'package:tesbih_app/ui/format.dart';

const _languages = ['en', 'tr', 'de', 'es', 'fr', 'pt', 'id'];

Map<String, Object?> _arb(String lang) =>
    jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync())
        as Map<String, Object?>;

Set<String> _keys(Map<String, Object?> arb) => {
  for (final k in arb.keys)
    if (!k.startsWith('@')) k,
};

/// `{name}` placeholders (plural/select bodies included).
Set<String> _placeholders(String text) => {
  for (final m in RegExp(r'\{(\w+)[,}]').allMatches(text)) m.group(1)!,
};

void main() {
  final en = _arb('en');

  test('the app ships the seven portfolio languages', () {
    expect(
      AppLocalizations.supportedLocales.map((l) => l.languageCode).toSet(),
      _languages.toSet(),
    );
  });

  for (final lang in _languages.skip(1)) {
    test('$lang: every key, with the same placeholders', () {
      final arb = _arb(lang);
      expect(arb['@@locale'], lang);
      expect(_keys(arb).difference(_keys(en)), isEmpty, reason: 'extra');
      expect(_keys(en).difference(_keys(arb)), isEmpty, reason: 'missing');
      for (final key in _keys(en)) {
        final text = arb[key]! as String;
        expect(text.trim(), isNotEmpty, reason: key);
        expect(
          _placeholders(text),
          _placeholders(en[key]! as String),
          reason: '$lang $key',
        );
      }
    });
  }

  test('every theme has its own name in every language', () {
    for (final lang in _languages) {
      final l10n = lookupAppLocalizations(Locale(lang));
      final names = {
        for (final p in TesbihPalette.values) paletteName(l10n, p),
      };
      expect(names, hasLength(TesbihPalette.values.length), reason: lang);
    }
  });

  test('names, rounds and the closing blessing', () {
    final tr = lookupAppLocalizations(const Locale('tr'));
    final en = lookupAppLocalizations(const Locale('en'));
    final id = lookupAppLocalizations(const Locale('id'));
    expect(tr.appTitle, 'Tesbih');
    expect(en.appTitle, 'Tasbih');
    expect(tr.roundLabel(2), '2. tur');
    expect(en.roundLabel(2), 'Round 2');
    expect(tr.ramadanDay(5), "Ramazan'ın 5. günü");
    expect(id.ramadanDay(5), 'Hari ke-5 Ramadan');
    expect(tr.guidedAccept, 'Allah kabul etsin');
    expect(tr.reminderBody, 'Bugünkü zikrin seni bekliyor');
    expect(en.streakChip(1), '1-day streak');
    expect(en.customFreeLeft(0), 'No free custom dhikr left');
    expect(
      lookupAppLocalizations(const Locale('de')).customFreeLeft(2),
      'Noch 2 kostenlose eigene Dhikr',
    );
  });
}
