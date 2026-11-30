import 'package:flutter_test/flutter_test.dart';
import 'package:kids_app/game/catalog.dart';
import 'package:kids_app/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // Every color, animal and counted item the games use has its own sentence
  // in every language (none falls back to the generic "other" case, which
  // would read oddly when spoken).
  for (final locale in AppLocalizations.supportedLocales) {
    test('${locale.languageCode}: game sentences cover every case', () {
      final l10n = lookupAppLocalizations(locale);
      for (final c in kBalloonColors) {
        expect(l10n.popColor(c.id), isNot(l10n.popColor('?')), reason: c.id);
        expect(
          l10n.thisIsColor(c.id),
          isNot(l10n.thisIsColor('?')),
          reason: c.id,
        );
      }
      for (final p in kFeedPairs) {
        expect(
          l10n.feedPrompt(p.animal),
          isNot(l10n.feedPrompt('?')),
          reason: p.animal,
        );
      }
      for (final item in kCountItems) {
        expect(
          l10n.countPrompt(item),
          isNot(l10n.countPrompt('?')),
          reason: item,
        );
      }
    });
  }

  test('sentences follow each language\'s grammar', () {
    String pop(String lang, String c) =>
        lookupAppLocalizations(Locale(lang)).popColor(c);
    expect(pop('en', 'red'), 'Pop the red balloons!');
    expect(pop('de', 'red'), 'Lass die roten Ballons platzen!');
    expect(pop('es', 'purple'), '¡Revienta los globos morados!');
    expect(
      lookupAppLocalizations(const Locale('es')).feedPrompt('cow'),
      '¿Qué come la vaca?',
    );
    expect(
      lookupAppLocalizations(const Locale('fr')).countPrompt('star'),
      "Combien d'étoiles ?",
    );
    expect(
      lookupAppLocalizations(const Locale('pt')).countPrompt('apple'),
      'Quantas maçãs você vê?',
    );
  });
}
