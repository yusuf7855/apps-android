// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Happs Happs';

  @override
  String get play => 'Spielen';

  @override
  String get worldMeadow => 'Sonnenwiese';

  @override
  String get worldClouds => 'Zuckerwolken';

  @override
  String get worldBeach => 'Sonnenstrand';

  @override
  String levelN(int n) {
    return 'Level $n';
  }

  @override
  String starsOf(int count) {
    return '$count von 3 Sternen';
  }

  @override
  String totalStars(int count) {
    return '$count Sterne';
  }

  @override
  String get win3 => 'Köstlich!';

  @override
  String get win2 => 'Lecker!';

  @override
  String get win1 => 'Mjam!';

  @override
  String get oops => 'Hoppla!';

  @override
  String get tryAgain => 'Nochmal versuchen';

  @override
  String get next => 'Weiter';

  @override
  String get again => 'Nochmal';

  @override
  String get map => 'Karte';

  @override
  String get back => 'Zurück';

  @override
  String get locked => 'Gesperrt';

  @override
  String get askGrownUp => 'Frag einen Erwachsenen';

  @override
  String get parentsTitle => 'Für Eltern';

  @override
  String get gateTitle => 'Frag einen Erwachsenen';

  @override
  String gateBody(String numbers) {
    return 'Gib diese Zahlen ein: $numbers';
  }

  @override
  String get num0 => 'null';

  @override
  String get num1 => 'eins';

  @override
  String get num2 => 'zwei';

  @override
  String get num3 => 'drei';

  @override
  String get num4 => 'vier';

  @override
  String get num5 => 'fünf';

  @override
  String get num6 => 'sechs';

  @override
  String get num7 => 'sieben';

  @override
  String get num8 => 'acht';

  @override
  String get num9 => 'neun';

  @override
  String get unlockTitle => 'Alle Welten freischalten';

  @override
  String get unlockBody =>
      'Zuckerwolken und Sonnenstrand: 24 weitere Level mit Ballons, Wippen, Pustewolken und Seifenblasen. Einmaliger Kauf: kein Abo, keine Werbung.';

  @override
  String unlockCta(String price) {
    return 'Für $price freischalten';
  }

  @override
  String get unlocked => 'Alle Welten sind frei. Danke!';

  @override
  String get restore => 'Kauf wiederherstellen';

  @override
  String get sound => 'Soundeffekte';

  @override
  String get language => 'Sprache';

  @override
  String get systemLanguage => 'Sprache des Telefons';

  @override
  String get backup => 'Fortschritt aufs neue Telefon mitnehmen';

  @override
  String get privacy => 'Datenschutzerklärung';

  @override
  String get terms => 'Nutzungsbedingungen';

  @override
  String get noAdsNote =>
      'Keine Werbung. Kein Tracking. Keine Konten. Mit Liebe für die Kleinen gemacht.';

  @override
  String get credits => 'Mitwirkende';

  @override
  String get creditsBody =>
      '3D-Grafiken: Microsoft Fluent Emoji (MIT-Lizenz). Schrift: Baloo 2 (SIL Open Font License). Die Freunde, die Landschaften, die Klänge und die Physik wurden für dieses Spiel gemacht.';

  @override
  String get aboutGame =>
      'Ein sanftes Physik-Rätsel für 4- bis 8-Jährige: Ranken durchschneiden, Ballons und Blasen platzen lassen, Bretter wegnehmen und Wolken pusten, damit der Snack beim hungrigen Freund ankommt. Keine Zeit, keine Leben: Jeder Versuch ist gut.';
}
