import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:snack_app/l10n/gen/app_localizations.dart';
import 'package:snack_app/ui/parents.dart';

Map<String, Object?> _arb(String locale) =>
    jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
        as Map<String, Object?>;

void main() {
  final template = _arb('en');
  final keys = template.keys.where((k) => !k.startsWith('@')).toSet();

  test('the game speaks seven languages', () {
    expect(
      AppLocalizations.supportedLocales.map((l) => l.languageCode).toSet(),
      {'en', 'tr', 'de', 'es', 'fr', 'pt', 'id'},
    );
  });

  for (final locale in AppLocalizations.supportedLocales) {
    final code = locale.languageCode;
    test('$code: every string is translated', () {
      final arb = _arb(code);
      final own = arb.keys.where((k) => !k.startsWith('@')).toSet();
      expect(own, keys, reason: 'missing or extra keys in app_$code.arb');
      for (final k in own) {
        expect((arb[k] as String).trim(), isNotEmpty, reason: '$code.$k');
      }
      if (code != 'en') {
        // Strings that must differ from English (a forgotten copy).
        for (final k in ['play', 'parentsTitle', 'unlockBody', 'creditsBody']) {
          expect(arb[k], isNot(template[k]), reason: '$code.$k');
        }
      }
    });

    test('$code: the parental gate words are ten different numbers', () {
      final l10n = lookupAppLocalizations(locale);
      final words = [for (var d = 0; d < 10; d++) numberWord(l10n, d)];
      expect(words.toSet(), hasLength(10));
      expect(l10n.gateBody(words.take(3).join(', ')), contains(words[2]));
    });
  }

  test('store names per language', () {
    String name(String code) => lookupAppLocalizations(Locale(code)).appTitle;
    expect(name('tr'), 'Hapır Hupur');
    expect(name('en'), 'Yum Drop');
    expect(name('de'), 'Happs Happs');
    expect(name('es'), 'Ñam Ñam');
    expect(name('fr'), 'Miam Miam');
    expect(name('pt'), 'Nham Nham');
    expect(name('id'), 'Nyam Nyam');
  });
}
