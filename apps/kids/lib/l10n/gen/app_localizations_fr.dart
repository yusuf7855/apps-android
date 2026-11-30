// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Poffy';

  @override
  String get hubGreeting => 'On joue !';

  @override
  String get gameMemory => 'Mémoire';

  @override
  String get gameMemorySub => 'Trouve les paires';

  @override
  String get gameBalloons => 'Éclate-ballons';

  @override
  String get gameBalloonsSub => 'Les couleurs';

  @override
  String get gameFeed => 'Nourris les animaux';

  @override
  String get gameFeedSub => 'Qui mange quoi ?';

  @override
  String level(int n) {
    return 'Niveau $n';
  }

  @override
  String get great => 'Bravo !';

  @override
  String get amazing => 'Génial !';

  @override
  String get wellDone => 'Bien joué !';

  @override
  String get playAgain => 'Encore';

  @override
  String get next => 'Suivant';

  @override
  String get home => 'Accueil';

  @override
  String popColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'red': 'Éclate les ballons rouges !',
      'blue': 'Éclate les ballons bleus !',
      'yellow': 'Éclate les ballons jaunes !',
      'green': 'Éclate les ballons verts !',
      'purple': 'Éclate les ballons violets !',
      'orange': 'Éclate les ballons orange !',
      'pink': 'Éclate les ballons roses !',
      'other': 'Éclate les ballons !',
    });
    return '$_temp0';
  }

  @override
  String thisIsColor(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'red': 'Celui-ci est rouge !',
      'blue': 'Celui-ci est bleu !',
      'yellow': 'Celui-ci est jaune !',
      'green': 'Celui-ci est vert !',
      'purple': 'Celui-ci est violet !',
      'orange': 'Celui-ci est orange !',
      'pink': 'Celui-ci est rose !',
      'other': 'Regarde cette couleur !',
    });
    return '$_temp0';
  }

  @override
  String feedPrompt(String animal) {
    String _temp0 = intl.Intl.selectLogic(animal, {
      'rabbit': 'Que mange le lapin ?',
      'dog': 'Que mange le chien ?',
      'monkey': 'Que mange le singe ?',
      'cat': 'Que mange le chat ?',
      'bear': 'Que mange l\'ours ?',
      'panda': 'Que mange le panda ?',
      'mouse': 'Que mange la souris ?',
      'chick': 'Que mange le poussin ?',
      'horse': 'Que mange le cheval ?',
      'elephant': 'Que mange l\'éléphant ?',
      'squirrel': 'Que mange l\'écureuil ?',
      'cow': 'Que mange la vache ?',
      'other': 'Que mange-t-il ?',
    });
    return '$_temp0';
  }

  @override
  String get yum => 'Miam !';

  @override
  String get notThat => 'Hmm, pas celui-là !';

  @override
  String get parentsTitle => 'Pour les parents';

  @override
  String get gateTitle => 'Demande à un adulte';

  @override
  String gateBody(String numbers) {
    return 'Saisis ces nombres : $numbers';
  }

  @override
  String get unlockTitle => 'Débloquer tous les jeux';

  @override
  String get unlockBody =>
      'Tous les niveaux, tous les animaux et toutes les couleurs. Achat unique : sans abonnement, sans pub.';

  @override
  String unlockCta(String price) {
    return 'Débloquer pour $price';
  }

  @override
  String get unlocked => 'Tout est débloqué. Merci !';

  @override
  String get restore => 'Restaurer l\'achat';

  @override
  String get sound => 'Effets sonores';

  @override
  String get voice => 'Voix';

  @override
  String get language => 'Langue';

  @override
  String get privacy => 'Politique de confidentialité';

  @override
  String get noAdsNote =>
      'Pas de pub. Aucune collecte de données. Fait avec amour pour les petits.';

  @override
  String get locked => 'Demande à un adulte de débloquer la suite';

  @override
  String get moreSoon =>
      'Les adultes débloquent de nouveaux niveaux dans l\'espace parents.';

  @override
  String get animal_lion => 'Lion';

  @override
  String get animal_cat => 'Chat';

  @override
  String get animal_dog => 'Chien';

  @override
  String get animal_rabbit => 'Lapin';

  @override
  String get animal_bear => 'Ours';

  @override
  String get animal_panda => 'Panda';

  @override
  String get animal_monkey => 'Singe';

  @override
  String get animal_frog => 'Grenouille';

  @override
  String get animal_cow => 'Vache';

  @override
  String get animal_fox => 'Renard';

  @override
  String get animal_tiger => 'Tigre';

  @override
  String get animal_koala => 'Koala';

  @override
  String get animal_chick => 'Poussin';

  @override
  String get animal_penguin => 'Pingouin';

  @override
  String get animal_elephant => 'Éléphant';

  @override
  String get animal_unicorn => 'Licorne';

  @override
  String get animal_owl => 'Hibou';

  @override
  String get animal_hamster => 'Hamster';

  @override
  String get animal_mouse => 'Souris';

  @override
  String get animal_horse => 'Cheval';

  @override
  String get animal_giraffe => 'Girafe';

  @override
  String get animal_zebra => 'Zèbre';

  @override
  String get animal_turtle => 'Tortue';

  @override
  String get animal_octopus => 'Pieuvre';

  @override
  String get animal_whale => 'Baleine';

  @override
  String get animal_bee => 'Abeille';

  @override
  String get animal_butterfly => 'Papillon';

  @override
  String get animal_ladybug => 'Coccinelle';

  @override
  String get animal_squirrel => 'Écureuil';

  @override
  String get color_red => 'rouge';

  @override
  String get color_blue => 'bleu';

  @override
  String get color_yellow => 'jaune';

  @override
  String get color_green => 'vert';

  @override
  String get color_purple => 'violet';

  @override
  String get color_orange => 'orange';

  @override
  String get color_pink => 'rose';

  @override
  String get num0 => 'zéro';

  @override
  String get num1 => 'un';

  @override
  String get num2 => 'deux';

  @override
  String get num3 => 'trois';

  @override
  String get num4 => 'quatre';

  @override
  String get num5 => 'cinq';

  @override
  String get num6 => 'six';

  @override
  String get num7 => 'sept';

  @override
  String get num8 => 'huit';

  @override
  String get num9 => 'neuf';

  @override
  String get gameCount => 'On compte';

  @override
  String get gameCountSub => 'Les nombres';

  @override
  String countPrompt(String item) {
    String _temp0 = intl.Intl.selectLogic(item, {
      'apple': 'Combien de pommes ?',
      'strawberry': 'Combien de fraises ?',
      'cookie': 'Combien de biscuits ?',
      'fish': 'Combien de poissons ?',
      'chick': 'Combien de poussins ?',
      'ladybug': 'Combien de coccinelles ?',
      'blossom': 'Combien de fleurs ?',
      'star': 'Combien d\'étoiles ?',
      'balloon': 'Combien de ballons ?',
      'other': 'Combien ?',
    });
    return '$_temp0';
  }

  @override
  String get countAgain => 'On recompte !';

  @override
  String get countHint => 'Touche-les pour compter';

  @override
  String get num10 => 'dix';

  @override
  String get item_apple => 'pommes';

  @override
  String get item_strawberry => 'fraises';

  @override
  String get item_cookie => 'biscuits';

  @override
  String get item_fish => 'poissons';

  @override
  String get item_chick => 'poussins';

  @override
  String get item_ladybug => 'coccinelles';

  @override
  String get item_blossom => 'fleurs';

  @override
  String get item_star => 'étoiles';

  @override
  String get item_balloon => 'ballons';
}
