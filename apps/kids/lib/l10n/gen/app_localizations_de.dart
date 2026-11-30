// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Poffy';

  @override
  String get hubGreeting => 'Lass uns spielen!';

  @override
  String get gameMemory => 'Memory';

  @override
  String get gameMemorySub => 'Finde die Paare';

  @override
  String get gameBalloons => 'Ballonplatzen';

  @override
  String get gameBalloonsSub => 'Lerne die Farben';

  @override
  String get gameFeed => 'Tiere füttern';

  @override
  String get gameFeedSub => 'Wer frisst was?';

  @override
  String level(int n) {
    return 'Level $n';
  }

  @override
  String get great => 'Super gemacht!';

  @override
  String get amazing => 'Fantastisch!';

  @override
  String get wellDone => 'Gut gemacht!';

  @override
  String get playAgain => 'Nochmal';

  @override
  String get next => 'Weiter';

  @override
  String get home => 'Start';

  @override
  String popColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'red': 'Lass die roten Ballons platzen!',
      'blue': 'Lass die blauen Ballons platzen!',
      'yellow': 'Lass die gelben Ballons platzen!',
      'green': 'Lass die grünen Ballons platzen!',
      'purple': 'Lass die lila Ballons platzen!',
      'orange': 'Lass die orangefarbenen Ballons platzen!',
      'pink': 'Lass die rosa Ballons platzen!',
      'other': 'Lass die Ballons platzen!',
    });
    return '$_temp0';
  }

  @override
  String thisIsColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'red': 'Der ist rot!',
      'blue': 'Der ist blau!',
      'yellow': 'Der ist gelb!',
      'green': 'Der ist grün!',
      'purple': 'Der ist lila!',
      'orange': 'Der ist orange!',
      'pink': 'Der ist rosa!',
      'other': 'Schau dir diese Farbe an!',
    });
    return '$_temp0';
  }

  @override
  String feedPrompt(String animal) {
    String _temp0 = intl.Intl.selectLogic(animal, {
      'rabbit': 'Was frisst der Hase?',
      'dog': 'Was frisst der Hund?',
      'monkey': 'Was frisst der Affe?',
      'cat': 'Was frisst die Katze?',
      'bear': 'Was frisst der Bär?',
      'panda': 'Was frisst der Panda?',
      'mouse': 'Was frisst die Maus?',
      'chick': 'Was frisst das Küken?',
      'horse': 'Was frisst das Pferd?',
      'elephant': 'Was frisst der Elefant?',
      'squirrel': 'Was frisst das Eichhörnchen?',
      'cow': 'Was frisst die Kuh?',
      'other': 'Was frisst es?',
    });
    return '$_temp0';
  }

  @override
  String get yum => 'Lecker!';

  @override
  String get notThat => 'Hmm, das nicht!';

  @override
  String get parentsTitle => 'Für Eltern';

  @override
  String get gateTitle => 'Frag einen Erwachsenen';

  @override
  String gateBody(String numbers) {
    return 'Gib diese Zahlen ein: $numbers';
  }

  @override
  String get unlockTitle => 'Alle Spiele freischalten';

  @override
  String get unlockBody =>
      'Alle Level, alle Tiere und alle Farben. Einmaliger Kauf: kein Abo, keine Werbung.';

  @override
  String unlockCta(String price) {
    return 'Freischalten für $price';
  }

  @override
  String get unlocked => 'Alles ist freigeschaltet. Danke!';

  @override
  String get restore => 'Kauf wiederherstellen';

  @override
  String get sound => 'Soundeffekte';

  @override
  String get voice => 'Gesprochene Wörter';

  @override
  String get language => 'Sprache';

  @override
  String get privacy => 'Datenschutzerklärung';

  @override
  String get noAdsNote =>
      'Keine Werbung. Keine Datenerfassung. Mit Liebe für die Kleinen gemacht.';

  @override
  String get locked => 'Frag einen Erwachsenen, um mehr freizuschalten';

  @override
  String get moreSoon =>
      'Neue Level schalten Erwachsene im Elternbereich frei.';

  @override
  String get animal_lion => 'Löwe';

  @override
  String get animal_cat => 'Katze';

  @override
  String get animal_dog => 'Hund';

  @override
  String get animal_rabbit => 'Hase';

  @override
  String get animal_bear => 'Bär';

  @override
  String get animal_panda => 'Panda';

  @override
  String get animal_monkey => 'Affe';

  @override
  String get animal_frog => 'Frosch';

  @override
  String get animal_cow => 'Kuh';

  @override
  String get animal_fox => 'Fuchs';

  @override
  String get animal_tiger => 'Tiger';

  @override
  String get animal_koala => 'Koala';

  @override
  String get animal_chick => 'Küken';

  @override
  String get animal_penguin => 'Pinguin';

  @override
  String get animal_elephant => 'Elefant';

  @override
  String get animal_unicorn => 'Einhorn';

  @override
  String get animal_owl => 'Eule';

  @override
  String get animal_hamster => 'Hamster';

  @override
  String get animal_mouse => 'Maus';

  @override
  String get animal_horse => 'Pferd';

  @override
  String get animal_giraffe => 'Giraffe';

  @override
  String get animal_zebra => 'Zebra';

  @override
  String get animal_turtle => 'Schildkröte';

  @override
  String get animal_octopus => 'Krake';

  @override
  String get animal_whale => 'Wal';

  @override
  String get animal_bee => 'Biene';

  @override
  String get animal_butterfly => 'Schmetterling';

  @override
  String get animal_ladybug => 'Marienkäfer';

  @override
  String get animal_squirrel => 'Eichhörnchen';

  @override
  String get color_red => 'rot';

  @override
  String get color_blue => 'blau';

  @override
  String get color_yellow => 'gelb';

  @override
  String get color_green => 'grün';

  @override
  String get color_purple => 'lila';

  @override
  String get color_orange => 'orange';

  @override
  String get color_pink => 'rosa';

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
  String get gameCount => 'Zählen';

  @override
  String get gameCountSub => 'Lerne die Zahlen';

  @override
  String countPrompt(String item) {
    String _temp0 = intl.Intl.selectLogic(item, {
      'apple': 'Wie viele Äpfel sind es?',
      'strawberry': 'Wie viele Erdbeeren sind es?',
      'cookie': 'Wie viele Kekse sind es?',
      'fish': 'Wie viele Fische sind es?',
      'chick': 'Wie viele Küken sind es?',
      'ladybug': 'Wie viele Marienkäfer sind es?',
      'blossom': 'Wie viele Blumen sind es?',
      'star': 'Wie viele Sterne sind es?',
      'balloon': 'Wie viele Ballons sind es?',
      'other': 'Wie viele sind es?',
    });
    return '$_temp0';
  }

  @override
  String get countAgain => 'Nochmal zählen!';

  @override
  String get countHint => 'Tippe sie zum Zählen an';

  @override
  String get num10 => 'zehn';

  @override
  String get item_apple => 'Äpfel';

  @override
  String get item_strawberry => 'Erdbeeren';

  @override
  String get item_cookie => 'Kekse';

  @override
  String get item_fish => 'Fische';

  @override
  String get item_chick => 'Küken';

  @override
  String get item_ladybug => 'Marienkäfer';

  @override
  String get item_blossom => 'Blumen';

  @override
  String get item_star => 'Sterne';

  @override
  String get item_balloon => 'Ballons';
}
