// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Drop';

  @override
  String get navToday => 'Aujourd\'hui';

  @override
  String get navHistory => 'Historique';

  @override
  String get navSettings => 'Réglages';

  @override
  String get headline => 'Hydrate-toi';

  @override
  String ofGoal(String goal) {
    return 'sur $goal';
  }

  @override
  String remaining(String amount) {
    return 'Encore $amount';
  }

  @override
  String get goalReached => 'Objectif atteint ! 🎉';

  @override
  String get goalReachedToast =>
      'Objectif du jour atteint ! Ton corps te dit merci 💧';

  @override
  String get quickAdd => 'Ajout rapide';

  @override
  String get custom => 'Sur mesure';

  @override
  String get todayLog => 'Journal du jour';

  @override
  String get emptyLog =>
      'Rien de noté aujourd\'hui. Commence par un verre d\'eau !';

  @override
  String get entryDeleted => 'Entrée supprimée';

  @override
  String get undo => 'Annuler';

  @override
  String addAmount(String amount) {
    return 'Ajouter $amount';
  }

  @override
  String get drink => 'Boisson';

  @override
  String get drinkWater => 'Eau';

  @override
  String get drinkTea => 'Thé';

  @override
  String get drinkCoffee => 'Café';

  @override
  String get drinkJuice => 'Jus';

  @override
  String get drinkMilk => 'Lait';

  @override
  String get drinkSparkling => 'Eau gazeuse';

  @override
  String get lockedDrink => 'Boisson Premium';

  @override
  String get unlockDrinks =>
      'Regarde une pub : toutes les boissons pendant 24 h';

  @override
  String get drinksUnlocked =>
      'Toutes les boissons sont débloquées pour 24 heures !';

  @override
  String get cupSizeTitle => 'Taille du verre';

  @override
  String get cupSizeHint =>
      'Choisis la quantité ajoutée par ce bouton d\'ajout rapide.';

  @override
  String get cupSizesReset => 'Rétablir les tailles par défaut';

  @override
  String get editEntry => 'Modifier l\'entrée';

  @override
  String get entryTime => 'Heure';

  @override
  String get entryUpdated => 'Entrée modifiée';

  @override
  String get historyTitle => 'Historique';

  @override
  String get lastSevenDays => '7 derniers jours';

  @override
  String get average => 'Moyenne par jour';

  @override
  String get goalDays => 'Jours réussis (30 j)';

  @override
  String get streak => 'Série d\'objectifs';

  @override
  String get bestDay => 'Meilleur jour';

  @override
  String get trendTitle => 'Tendance sur 30 jours';

  @override
  String get unlockStats => 'Débloque tout l\'historique avec Premium';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
      zero: '0 jour',
    );
    return '$_temp0';
  }

  @override
  String get hydrationSection => 'Hydratation';

  @override
  String get dailyGoal => 'Objectif quotidien';

  @override
  String get unit => 'Unité';

  @override
  String get reminders => 'Rappels';

  @override
  String remindersSub(int hours, String start, String end) {
    return 'Toutes les $hours h, de $start à $end';
  }

  @override
  String get interval => 'Intervalle';

  @override
  String everyHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Toutes les $count heures',
      one: 'Toutes les heures',
    );
    return '$_temp0';
  }

  @override
  String get startTime => 'Début';

  @override
  String get endTime => 'Fin';

  @override
  String get goalCalcTitle => 'Personnalise ton objectif';

  @override
  String get goalCalcBody =>
      'Indique ton poids et nous te proposerons un objectif quotidien adapté.';

  @override
  String get weight => 'Poids';

  @override
  String get active => 'Je fais du sport régulièrement';

  @override
  String suggested(String amount) {
    return 'Suggestion : $amount';
  }

  @override
  String get useGoal => 'Choisir cet objectif';

  @override
  String get setGoal => 'Définir l\'objectif';

  @override
  String get reminderTitle => 'Drop 💧';

  @override
  String get reminder1 => 'C\'est l\'heure d\'un verre d\'eau.';

  @override
  String get reminder2 => 'Ton corps te remerciera. Bois quelques gorgées !';

  @override
  String get reminder3 =>
      'Garde l\'esprit vif : l\'eau t\'aide à te concentrer.';

  @override
  String reminderRemaining(String amount) {
    return 'Encore $amount pour atteindre ton objectif du jour.';
  }

  @override
  String get onboarding1Title => 'Bois plus, sens-toi mieux';

  @override
  String get onboarding1Body =>
      'Bien s\'hydrater booste l\'énergie, la concentration et le moral. Drop te simplifie la vie.';

  @override
  String get onboarding2Title => 'Note en un geste';

  @override
  String get onboarding2Body =>
      'Ajoute ton verre ou ta bouteille habituels en un instant et regarde la vague monter.';

  @override
  String get onboarding3Title => 'Des rappels tout en douceur';

  @override
  String get onboarding3Body =>
      'Un petit rappel bienveillant dans la journée, mais jamais une fois ton objectif atteint.';

  @override
  String get paywallF1 => 'Tous les types de boissons';

  @override
  String get paywallF2 => 'Sans pub';

  @override
  String get paywallF3 => 'Historique complet et tendances';

  @override
  String get paywallF4 => 'Soutiens un développeur indépendant';

  @override
  String get quickAddHint =>
      'Appuie longuement sur un verre pour changer sa taille';

  @override
  String get paywallF5 => 'Tes propres tailles de verre';

  @override
  String get reminderBlocked => 'Les notifications de cette app sont bloquées';

  @override
  String get reminderNeedsPermission =>
      'Les rappels ont besoin des notifications. Autorise-les quand ton téléphone le demande.';

  @override
  String get notificationsOffTitle => 'Notifications désactivées';

  @override
  String notificationsOffAndroid(String app) {
    return 'Ton téléphone ne le demandera plus. Pour recevoir les rappels, autorise les notifications dans Paramètres › Applications › $app › Notifications.';
  }

  @override
  String notificationsOffIos(String app) {
    return 'Ton téléphone ne le demandera plus. Pour recevoir les rappels, autorise les notifications dans Réglages › $app › Notifications.';
  }

  @override
  String get reminderWindowInvalid => 'Le début doit être avant la fin.';

  @override
  String get entryTimeFuture => 'Cette heure n\'est pas encore arrivée.';
}
