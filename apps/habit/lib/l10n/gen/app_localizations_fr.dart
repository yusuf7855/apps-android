// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Streak';

  @override
  String get navToday => 'Aujourd\'hui';

  @override
  String get navStats => 'Stats';

  @override
  String get navSettings => 'Réglages';

  @override
  String get greetingMorning => 'Bonjour';

  @override
  String get greetingAfternoon => 'Bon après-midi';

  @override
  String get greetingEvening => 'Bonsoir';

  @override
  String get greetingNight => 'Bonne nuit';

  @override
  String todayProgress(int done, int total) {
    return '$done sur $total terminées';
  }

  @override
  String get todayAllDone => 'Journée parfaite ! 🎉';

  @override
  String get todayKeepGoing => 'Continue comme ça, tu assures.';

  @override
  String get todayStart => 'Chaque série commence par une première coche.';

  @override
  String get todayNothingScheduled => 'Rien de prévu ce jour-là.';

  @override
  String get restDay => 'Jour de repos';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Série de $count jours',
      one: 'Série de 1 jour',
      zero: 'Pas encore de série',
    );
    return '$_temp0';
  }

  @override
  String goalProgress(int count, int goal) {
    return '$count/$goal aujourd\'hui';
  }

  @override
  String markDone(String name) {
    return 'Marquer $name comme fait';
  }

  @override
  String get emptyTitle => 'Plante ta première habitude';

  @override
  String get emptyBody =>
      'Les petites actions du quotidien mènent à de grands résultats. Commence par une seule.';

  @override
  String get addHabit => 'Ajouter une habitude';

  @override
  String get newHabit => 'Nouvelle habitude';

  @override
  String get editHabit => 'Modifier l\'habitude';

  @override
  String get habitName => 'Nom';

  @override
  String get habitNameHint => 'ex. : Lire 10 pages';

  @override
  String get nameRequired => 'Donne un nom à ton habitude';

  @override
  String get templates => 'Démarrage rapide';

  @override
  String get icon => 'Icône';

  @override
  String get color => 'Couleur';

  @override
  String get lockedColor => 'Couleur Premium';

  @override
  String get frequency => 'Fréquence';

  @override
  String get everyDay => 'Tous les jours';

  @override
  String get specificDays => 'Certains jours';

  @override
  String get pickAtLeastOneDay => 'Choisis au moins un jour';

  @override
  String get dailyGoal => 'Objectif quotidien';

  @override
  String timesPerDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fois par jour',
      one: 'Une fois par jour',
    );
    return '$_temp0';
  }

  @override
  String get reminder => 'Rappel';

  @override
  String get reminderOff => 'Désactivé';

  @override
  String get deleteHabit => 'Supprimer l\'habitude';

  @override
  String get deleteConfirm =>
      'L\'habitude et tout son historique seront supprimés.';

  @override
  String get archive => 'Archiver';

  @override
  String get unarchive => 'Restaurer';

  @override
  String get archived => 'Habitudes archivées';

  @override
  String get archivedEmpty => 'Aucune habitude archivée.';

  @override
  String get details => 'Détails';

  @override
  String get habitsSection => 'Habitudes';

  @override
  String get reorderHabits => 'Réorganiser les habitudes';

  @override
  String get reorderHint =>
      'Fais glisser pour changer l\'ordre sur l\'écran Aujourd\'hui.';

  @override
  String get limitTitle => 'Tu as atteint la limite gratuite';

  @override
  String limitBody(int limit) {
    return 'La version gratuite comprend $limit habitudes actives. Passe à Premium pour des habitudes illimitées, ou regarde une courte pub pour débloquer une place de plus.';
  }

  @override
  String get limitPremium => 'Passer en illimité';

  @override
  String get limitWatchAd => 'Regarder une pub : +1 place';

  @override
  String get slotUnlocked => 'Nouvelle place débloquée !';

  @override
  String get currentStreak => 'Série en cours';

  @override
  String get bestStreak => 'Meilleure série';

  @override
  String get successRate => 'Réussite sur 30 jours';

  @override
  String get totalDone => 'Total accompli';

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
  String get history => 'Historique';

  @override
  String get bestDays => 'Tes meilleurs jours';

  @override
  String get less => 'Moins';

  @override
  String get more => 'Plus';

  @override
  String get statsTitle => 'Statistiques';

  @override
  String get lastSevenDays => '7 derniers jours';

  @override
  String get consistency => 'Les plus régulières';

  @override
  String get statToday => 'Aujourd\'hui';

  @override
  String get statWeek => 'Cette semaine';

  @override
  String get statLongest => 'Plus longue série';

  @override
  String get statTotal => 'Validations';

  @override
  String get trendTitle => 'Tendance sur 30 jours';

  @override
  String get unlockStats => 'Débloque les statistiques détaillées avec Premium';

  @override
  String milestone(int count) {
    return '🔥 Série de $count jours ! Continue comme ça !';
  }

  @override
  String get dayComplete => 'Tout est fait pour aujourd\'hui ! 🎉';

  @override
  String get undo => 'Annuler';

  @override
  String get progressReset => 'Progression réinitialisée';

  @override
  String get reminderBody =>
      'C\'est l\'heure de ton habitude. Garde ta série en vie !';

  @override
  String get eveningTitle => 'Ne casse pas ta série 🔥';

  @override
  String eveningBodyToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count habitudes t\'attendent encore aujourd\'hui.',
      one: '1 habitude t\'attend encore aujourd\'hui.',
      zero: 'Des habitudes t\'attendent encore aujourd\'hui.',
    );
    return '$_temp0';
  }

  @override
  String get eveningBodyGeneric =>
      'Prends une minute pour cocher tes habitudes du jour.';

  @override
  String get eveningReminder => 'Rappel du soir';

  @override
  String get eveningReminderSub => 'Un petit rappel s\'il reste des habitudes';

  @override
  String get onboarding1Title => 'Des habitudes qui durent';

  @override
  String get onboarding1Body =>
      'Coche tes habitudes du jour en quelques secondes et regarde tes séries grandir.';

  @override
  String get onboarding2Title => 'Ne rate plus aucun jour';

  @override
  String get onboarding2Body =>
      'Des rappels intelligents te préviennent au bon moment, et seulement quand c\'est utile.';

  @override
  String get onboarding3Title => 'Vois le chemin parcouru';

  @override
  String get onboarding3Body =>
      'De belles statistiques et cartes de chaleur transforment tes progrès en motivation.';

  @override
  String get paywallF1 => 'Habitudes illimitées';

  @override
  String get paywallF2 => 'Zéro pub, pour toujours';

  @override
  String get paywallF3 => 'Statistiques et tendances détaillées';

  @override
  String get paywallF4 => 'Toutes les couleurs débloquées';

  @override
  String get tplWater => 'Boire de l\'eau';

  @override
  String get tplRead => 'Lire 10 pages';

  @override
  String get tplWalk => 'Marcher 30 minutes';

  @override
  String get tplMeditate => 'Méditer';

  @override
  String get tplWakeUp => 'Se lever tôt';

  @override
  String get tplStretch => 'S\'étirer';

  @override
  String get tplJournal => 'Écrire son journal';

  @override
  String get tplNoPhone => 'Pas d\'écran avant de dormir';

  @override
  String get tplVitamins => 'Prendre ses vitamines';

  @override
  String get tplLanguage => 'Pratiquer une langue';

  @override
  String get reminderBlocked => 'Les notifications de cette app sont bloquées';

  @override
  String get reminderNeedsPermission =>
      'Le rappel a besoin des notifications. Autorise-les quand ton téléphone le demande.';

  @override
  String get notificationsOffTitle => 'Notifications désactivées';

  @override
  String notificationsOffAndroid(String app) {
    return 'Ton téléphone ne le demandera plus. Pour recevoir le rappel, autorise les notifications dans Paramètres › Applications › $app › Notifications.';
  }

  @override
  String notificationsOffIos(String app) {
    return 'Ton téléphone ne le demandera plus. Pour recevoir le rappel, autorise les notifications dans Réglages › $app › Notifications.';
  }

  @override
  String get discardHabitTitle => 'Abandonner cette habitude ?';

  @override
  String get discardChangesTitle => 'Abandonner les modifications ?';

  @override
  String get discardBody => 'Ce que tu as saisi ne sera pas enregistré.';

  @override
  String get discard => 'Abandonner';

  @override
  String get keepEditing => 'Continuer la saisie';

  @override
  String get habitDeleted => 'Habitude supprimée';

  @override
  String get habitArchived => 'Habitude archivée';

  @override
  String get backToToday => 'Revenir à aujourd\'hui';
}
