import 'dart:convert';
import 'dart:io';

import 'package:budget_app/data/models.dart';
import 'package:budget_app/l10n/gen/app_localizations.dart';
import 'package:budget_app/ui/format.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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

  test('built-in categories have their own name in every language', () {
    for (final lang in _languages) {
      final l10n = lookupAppLocalizations(Locale(lang));
      final names = {for (final c in kBuiltInCategories) categoryName(l10n, c)};
      expect(names, hasLength(kBuiltInCategories.length), reason: lang);
      expect(names, everyElement(isNotEmpty));
    }
  });

  test('Turkish and English names', () {
    final tr = lookupAppLocalizations(const Locale('tr'));
    final en = lookupAppLocalizations(const Locale('en'));
    expect(tr.appTitle, 'Kumbara');
    expect(en.appTitle, 'Thrift');
    expect(
      tr.perDayHint('₺450', 15),
      'Önümüzdeki 15 gün, günde ₺450 harcayabilirsin',
    );
    expect(en.perDayHint(r'$62', 1), r'$62 left for today');
    expect(en.freeCategoriesLeft(1), '1 free custom category left');
    expect(
      lookupAppLocalizations(const Locale('de')).freeCategoriesLeft(3),
      'Noch 3 kostenlose eigene Kategorien',
    );
  });
}
