// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Drift';

  @override
  String get navTonight => 'Ce soir';

  @override
  String get navHistory => 'Historique';

  @override
  String get navInsights => 'Analyses';

  @override
  String get navSettings => 'Réglages';

  @override
  String get greetingMorning => 'Bonjour';

  @override
  String get greetingAfternoon => 'Bon après-midi';

  @override
  String get greetingEvening => 'Bonsoir';

  @override
  String get greetingNight => 'Salut, oiseau de nuit';

  @override
  String get titleAsleep => 'Bonne nuit';

  @override
  String hoursShort(int hours) {
    return '$hours h';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String durationHm(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String hoursValue(String value) {
    return '$value h';
  }

  @override
  String nights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nuits',
      one: '1 nuit',
    );
    return '$_temp0';
  }

  @override
  String get qualityTerrible => 'Horrible';

  @override
  String get qualityPoor => 'Mauvaise';

  @override
  String get qualityOkay => 'Moyenne';

  @override
  String get qualityGood => 'Bonne';

  @override
  String get qualityGreat => 'Super';

  @override
  String get tagCaffeine => 'Caféine tardive';

  @override
  String get tagScreen => 'Écran au lit';

  @override
  String get tagExercise => 'Sport';

  @override
  String get tagAlcohol => 'Alcool';

  @override
  String get tagStress => 'Stress';

  @override
  String get tagNap => 'Sieste';

  @override
  String get tagNoise => 'Bruit';

  @override
  String get targetBedtime => 'Heure du coucher';

  @override
  String get targetWake => 'Heure du lever';

  @override
  String bedtimeIn(String duration) {
    return 'Coucher dans $duration';
  }

  @override
  String get bedtimeNow => 'C’est l’heure du coucher 🌙';

  @override
  String get pastBedtime => 'L’heure du coucher est passée. Place au calme 🌙';

  @override
  String get goingToBed => 'Je vais dormir';

  @override
  String get logPastNight => 'Ajouter une nuit passée';

  @override
  String get sleepWellToast =>
      'Bonne nuit 🌙 Touche « Je suis réveillé » demain matin.';

  @override
  String asleepSince(String time) {
    return 'Endormi depuis $time';
  }

  @override
  String percentOfGoal(String percent) {
    return '$percent de ton objectif';
  }

  @override
  String get wentToBed => 'Couché à';

  @override
  String get goalWakeUp => 'Objectif atteint à';

  @override
  String get wokeUp => 'Je suis réveillé';

  @override
  String get tooShortTitle => 'C’était rapide';

  @override
  String tooShortBody(int minutes) {
    return 'Moins de $minutes minutes depuis le coucher. Supprimer cette nuit ?';
  }

  @override
  String get forgotWakeTitle => 'Quand t’es-tu réveillé ?';

  @override
  String get goodMorning => 'Bonjour ! Tu as dormi';

  @override
  String get goalReached => 'Objectif atteint';

  @override
  String underGoal(String duration) {
    return '$duration sous ton objectif';
  }

  @override
  String get howDidYouSleep => 'Comment as-tu dormi ?';

  @override
  String get tagsQuestion => 'Quelque chose a pu jouer ?';

  @override
  String get tagsTitle => 'Étiquettes';

  @override
  String get noteHint => 'Ajouter une note…';

  @override
  String get notePrivate =>
      'Privé : ton journal de sommeil reste sur cet appareil';

  @override
  String get done => 'Terminé';

  @override
  String goalStreakToast(int nights) {
    return '$nights nuits de suite à l’objectif ! 🎉';
  }

  @override
  String get lastNight => 'La nuit dernière';

  @override
  String get thisWeek => 'Cette semaine';

  @override
  String goalLine(String duration) {
    return 'Ton objectif : $duration par nuit';
  }

  @override
  String get logLastNight => 'Ajouter la nuit dernière';

  @override
  String get logLastNightBody =>
      'Oublié de toucher ? Ajoute-la en quelques secondes.';

  @override
  String get streakTooltip => 'Nuits notées d’affilée';

  @override
  String get newNightTitle => 'Ajouter une nuit';

  @override
  String get editNightTitle => 'Modifier la nuit';

  @override
  String get editBedtimeTitle => 'Quand t’es-tu couché ?';

  @override
  String get wokeUpOn => 'Réveil le';

  @override
  String get previousDay => 'Jour précédent';

  @override
  String get nextDay => 'Jour suivant';

  @override
  String get bedtime => 'Coucher';

  @override
  String get wakeUp => 'Lever';

  @override
  String asleepFor(String duration) {
    return 'Sommeil : $duration';
  }

  @override
  String get errorFuture => 'Une nuit ne peut pas être dans le futur.';

  @override
  String errorTooShort(int minutes) {
    return 'Une nuit doit durer au moins $minutes minutes.';
  }

  @override
  String errorTooLong(int hours) {
    return 'Plus de $hours heures. Vérifie les heures.';
  }

  @override
  String get errorOverlap => 'Chevauche une autre nuit.';

  @override
  String get deleteNight => 'Supprimer la nuit';

  @override
  String get discardChangesTitle => 'Abandonner les modifications ?';

  @override
  String get discardBody => 'Ce que tu as saisi ne sera pas enregistré.';

  @override
  String get discard => 'Abandonner';

  @override
  String get keepEditing => 'Continuer la saisie';

  @override
  String get discardNewNightTitle => 'Abandonner cette nuit ?';

  @override
  String get deleteNightTitle => 'Supprimer cette nuit ?';

  @override
  String get deleteNightBody =>
      'Ses horaires, sa note, ses étiquettes et son commentaire seront effacés.';

  @override
  String get discardNight => 'Supprimer la nuit';

  @override
  String get nightSaved => 'Nuit enregistrée';

  @override
  String get nightUpdated => 'Nuit modifiée';

  @override
  String get nightDeleted => 'Nuit supprimée';

  @override
  String get nightDiscarded => 'Nuit supprimée';

  @override
  String get undo => 'Annuler';

  @override
  String get historyTitle => 'Historique';

  @override
  String get logNight => 'Ajouter une nuit';

  @override
  String get nightsTitle => 'Nuits';

  @override
  String weekSummary(String average, int met, int days) {
    return 'Moyenne $average · objectif $met sur $days';
  }

  @override
  String get emptyHistoryTitle => 'Aucune nuit pour l’instant';

  @override
  String get emptyHistoryBody =>
      'Touche « Je vais dormir » ce soir, ou ajoute une nuit passée.';

  @override
  String get insightsTitle => 'Analyses';

  @override
  String get rangeWeek => '7 jours';

  @override
  String get rangeMonth => '30 jours';

  @override
  String get rangeQuarter => '90 jours';

  @override
  String get statAverage => 'Sommeil moyen';

  @override
  String get statQuality => 'Qualité moyenne';

  @override
  String get statConsistency => 'Régularité du coucher';

  @override
  String get statDebt => 'Dette de sommeil';

  @override
  String get statStreak => 'Notées d’affilée';

  @override
  String get statGoalMet => 'Nuits à l’objectif';

  @override
  String plusMinusMinutes(int minutes) {
    return '± $minutes min';
  }

  @override
  String get durationTitle => 'Sommeil par nuit';

  @override
  String get windowTitle => 'Coucher et lever';

  @override
  String usuallyBedWake(String bedtime, String wake) {
    return 'Habituellement $bedtime → $wake';
  }

  @override
  String get affectsTitle => 'Ce qui influence ton sommeil';

  @override
  String affectsSubtitle(int days) {
    return 'Tes nuits avec et sans chaque étiquette ($days derniers jours)';
  }

  @override
  String get affectsEmpty =>
      'Ajoute des étiquettes à quelques nuits de plus pour voir des tendances ici.';

  @override
  String get affectsWorse => 'Nuits moins bonnes avec';

  @override
  String get affectsBetter => 'Meilleures nuits avec';

  @override
  String get affectsLockedTitle => 'Découvre ce qui influence ton sommeil';

  @override
  String get affectsLockedBody =>
      'Vois quelles habitudes accompagnent tes meilleures et tes pires nuits.';

  @override
  String qualityWithWithout(String withValue, String withoutValue) {
    return 'Qualité $withValue avec · $withoutValue sans';
  }

  @override
  String durationWithWithout(String withValue, String withoutValue) {
    return '$withValue avec · $withoutValue sans';
  }

  @override
  String get unlock => 'Débloquer';

  @override
  String get emptyInsightsTitle => 'Aucune nuit pour l’instant';

  @override
  String get emptyInsightsBody =>
      'Note quelques nuits et tes tendances apparaîtront ici.';

  @override
  String get disclaimer =>
      'Drift est un journal de sommeil, pas un dispositif médical. Il ne pose aucun diagnostic et ne soigne rien. Si ton sommeil t’inquiète, parles-en à un médecin.';

  @override
  String get sleepSection => 'Sommeil';

  @override
  String get sleepGoal => 'Objectif de sommeil';

  @override
  String get sleepGoalSub => 'Combien de temps tu aimerais dormir chaque nuit';

  @override
  String get goalHint =>
      'La plupart des adultes se sentent mieux avec 7 à 9 heures.';

  @override
  String get less => 'Moins';

  @override
  String get more => 'Plus';

  @override
  String get bedtimeReminder => 'Rappel du coucher';

  @override
  String bedtimeReminderSub(int minutes, String time) {
    return '$minutes min avant le coucher ($time)';
  }

  @override
  String bedtimeReminderAtSub(String time) {
    return 'À l’heure du coucher ($time)';
  }

  @override
  String get reminderLead => 'Me rappeler';

  @override
  String leadMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get atBedtime => 'À l’heure du coucher';

  @override
  String leadBefore(int minutes) {
    return '$minutes min avant';
  }

  @override
  String get morningNudge => 'Rappel du matin';

  @override
  String morningNudgeSub(String time) {
    return 'À $time si la nuit n’est pas notée';
  }

  @override
  String get reminderBlocked =>
      'Les notifications de cette app sont désactivées';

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
  String get notMedicalTitle => 'Pas un dispositif médical';

  @override
  String get notMedicalBody =>
      'Drift est un journal. Si ton sommeil t’inquiète, parles-en à un médecin.';

  @override
  String bedtimeTitle(int minutes) {
    return 'Coucher dans $minutes min 🌙';
  }

  @override
  String get bedtimeNowTitle => 'C’est l’heure du coucher 🌙';

  @override
  String bedtimeAt(String time) {
    return 'Extinction des feux à $time.';
  }

  @override
  String get bedtimeBody1 => 'Le moment de ralentir et de poser le téléphone.';

  @override
  String get bedtimeBody2 => 'Tamise la lumière et installe-toi bien.';

  @override
  String get bedtimeBody3 => 'Une soirée calme fait une meilleure nuit.';

  @override
  String get morningTitle => 'Bonjour ☀️';

  @override
  String get morningBody1 =>
      'Comment as-tu dormi ? Note ta nuit en quelques secondes.';

  @override
  String get morningBody2 =>
      'Touche pour ajouter la nuit dernière à ton journal.';

  @override
  String get onboarding1Title => 'Suis ton sommeil en deux gestes';

  @override
  String get onboarding1Body =>
      '« Je vais dormir » le soir, « Je suis réveillé » le matin. Note la nuit et ce qui a pu jouer.';

  @override
  String get onboarding2Title => 'Découvre tes tendances';

  @override
  String get onboarding2Body =>
      'Graphiques de la semaine, ton objectif, ta régularité, ta dette de sommeil et ce qui influence tes nuits.';

  @override
  String get onboarding3Title => 'Un doux rappel du coucher';

  @override
  String get onboarding3Body =>
      'Un petit signal pour ralentir avant de dormir. Ton journal de sommeil reste sur ton appareil.';

  @override
  String get paywallF1 => 'Ce qui influence ton sommeil';

  @override
  String get paywallF2 => 'Analyses sur 30 et 90 jours';

  @override
  String get paywallF3 => 'Tes horaires sur plusieurs mois';

  @override
  String get paywallF4 => 'Sans publicité';
}
