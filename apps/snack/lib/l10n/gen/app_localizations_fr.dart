// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Miam Miam';

  @override
  String get play => 'Jouer';

  @override
  String get worldMeadow => 'Prairie ensoleillée';

  @override
  String get worldClouds => 'Nuages sucrés';

  @override
  String get worldBeach => 'Plage ensoleillée';

  @override
  String levelN(int n) {
    return 'Niveau $n';
  }

  @override
  String starsOf(int count) {
    return '$count étoiles sur 3';
  }

  @override
  String totalStars(int count) {
    return '$count étoiles';
  }

  @override
  String get win3 => 'Délicieux !';

  @override
  String get win2 => 'Trop bon !';

  @override
  String get win1 => 'Miam !';

  @override
  String get oops => 'Oups !';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get next => 'Suivant';

  @override
  String get again => 'Encore';

  @override
  String get map => 'Carte';

  @override
  String get back => 'Retour';

  @override
  String get locked => 'Verrouillé';

  @override
  String get askGrownUp => 'Demande à un adulte';

  @override
  String get parentsTitle => 'Pour les parents';

  @override
  String get gateTitle => 'Demande à un adulte';

  @override
  String gateBody(String numbers) {
    return 'Saisis ces nombres : $numbers';
  }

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
  String get unlockTitle => 'Débloquer tous les mondes';

  @override
  String get unlockBody =>
      'Nuages sucrés et Plage ensoleillée : 24 niveaux de plus avec des ballons, des balançoires, des nuages souffleurs et des bulles de savon. Achat unique : sans abonnement, sans pub.';

  @override
  String unlockCta(String price) {
    return 'Débloquer pour $price';
  }

  @override
  String get unlocked => 'Tous les mondes sont débloqués. Merci !';

  @override
  String get restore => 'Restaurer l\'achat';

  @override
  String get sound => 'Effets sonores';

  @override
  String get language => 'Langue';

  @override
  String get systemLanguage => 'Langue du téléphone';

  @override
  String get backup => 'Passer la progression sur un nouveau téléphone';

  @override
  String get privacy => 'Politique de confidentialité';

  @override
  String get terms => 'Conditions d\'utilisation';

  @override
  String get noAdsNote =>
      'Pas de pub. Pas de pistage. Pas de compte. Fait avec amour pour les petits.';

  @override
  String get credits => 'Crédits';

  @override
  String get creditsBody =>
      'Images 3D : Microsoft Fluent Emoji (licence MIT). Police : Baloo 2 (SIL Open Font License). Les amis, les décors, les sons et la physique ont été créés pour ce jeu.';

  @override
  String get aboutGame =>
      'Un doux casse-tête de physique pour les 4–8 ans : coupe les lianes, éclate les ballons et les bulles, retire les planches et fais souffler les nuages pour que le goûter arrive à un ami affamé. Pas de chrono, pas de vies : chaque essai compte.';
}
