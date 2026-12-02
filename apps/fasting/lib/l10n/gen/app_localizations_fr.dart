// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Window';

  @override
  String get navTimer => 'Minuteur';

  @override
  String get navHistory => 'Historique';

  @override
  String get navSettings => 'Réglages';

  @override
  String get titleFasting => 'Tu jeûnes';

  @override
  String get titleEating => 'Fenêtre repas';

  @override
  String get titleReady => 'On commence le jeûne ?';

  @override
  String get changePlan => 'Changer de plan';

  @override
  String get elapsed => 'Écoulé';

  @override
  String get eatingWindow => 'Fenêtre repas';

  @override
  String get yourPlan => 'Ton plan';

  @override
  String get timeToFast => 'L\'heure de jeûner';

  @override
  String get readyWhenYouAre => 'Commence quand tu veux';

  @override
  String nextFastAt(String time) {
    return 'Prochain jeûne à $time';
  }

  @override
  String percentOfGoal(String percent) {
    return '$percent de l\'objectif';
  }

  @override
  String get goalReached => 'Objectif atteint ! 🎉';

  @override
  String get started => 'Début';

  @override
  String get goal => 'Objectif';

  @override
  String get left => 'Restant';

  @override
  String get extra => 'En plus';

  @override
  String get plan => 'Plan';

  @override
  String get eating => 'Repas';

  @override
  String get streak => 'Série';

  @override
  String get startFast => 'Commencer le jeûne';

  @override
  String get endFast => 'Terminer le jeûne';

  @override
  String get editStart => 'Modifier l\'heure de début';

  @override
  String fastStartedToast(String time) {
    return 'Jeûne commencé. Objectif à $time';
  }

  @override
  String fastCompleteToast(String duration) {
    return 'Jeûne réussi : $duration. Bravo ! 🎉';
  }

  @override
  String fastEndedToast(String duration) {
    return 'Jeûne terminé après $duration';
  }

  @override
  String goalReachedToast(String goal) {
    return 'Tu as atteint ton objectif de $goal ! 🎉';
  }

  @override
  String get endEarlyTitle => 'Terminer le jeûne plus tôt ?';

  @override
  String endEarlyBody(String elapsed, String goal) {
    return 'Tu as jeûné $elapsed sur ton objectif de $goal. Il sera enregistré comme non réussi.';
  }

  @override
  String get stagesTitle => 'Étapes du jeûne';

  @override
  String stageRange(int from, int to) {
    return '$from–$to h';
  }

  @override
  String stageFrom(int from) {
    return '$from h et +';
  }

  @override
  String get stageNow => 'Maintenant';

  @override
  String get stageDigestingTitle => 'Digestion';

  @override
  String get stageDigestingBody =>
      'Ton corps s\'occupe encore de ton dernier repas.';

  @override
  String get stageSettlingTitle => 'Mise en route';

  @override
  String get stageSettlingBody =>
      'La digestion ralentit. La faim peut venir par vagues ; eau, thé ou café noir peuvent aider.';

  @override
  String get stageFastingTitle => 'Jeûne';

  @override
  String get stageFastingBody =>
      'Beaucoup de gens sentent la faim s\'apaiser vers ce moment. Continue de boire de l\'eau.';

  @override
  String get stageDeepTitle => 'Jeûne profond';

  @override
  String get stageDeepBody =>
      'Tu as dépassé le cap classique des 16 heures. Écoute ton corps.';

  @override
  String get stageExtendedTitle => 'Jeûne prolongé';

  @override
  String get stageExtendedBody =>
      'Les longs jeûnes ne conviennent pas à tout le monde. Arrête si tu te sens mal.';

  @override
  String get disclaimer =>
      'À titre informatif uniquement, ce n\'est pas un avis médical. Parle à un médecin avant de jeûner si tu es enceinte ou allaites, si tu as du diabète ou un autre problème de santé, si tu prends des médicaments ou si tu as eu des troubles alimentaires.';

  @override
  String get choosePlan => 'Choisis ton plan';

  @override
  String get planGentle => 'Début en douceur';

  @override
  String get planEasy => 'Facile';

  @override
  String get planPopular => 'Le plus populaire';

  @override
  String get planIntermediate => 'Intermédiaire';

  @override
  String get planAdvanced => 'Avancé';

  @override
  String get planOmad => 'Un repas par jour';

  @override
  String get planCustom => 'Personnalisé';

  @override
  String get planCustomDesc => 'Tes propres horaires';

  @override
  String get customPlanTitle => 'Plan personnalisé';

  @override
  String get usePlan => 'Utiliser ce plan';

  @override
  String planChangedToast(String plan) {
    return 'Plan changé : $plan';
  }

  @override
  String fastHoursLabel(int hours) {
    return '$hours h de jeûne';
  }

  @override
  String eatHoursLabel(int hours) {
    return '$hours h de repas';
  }

  @override
  String get editStartTitle => 'Modifier l\'heure de début';

  @override
  String get editFastTitle => 'Modifier le jeûne';

  @override
  String get start => 'Début';

  @override
  String get end => 'Fin';

  @override
  String durationOfGoal(String duration, String goal) {
    return '$duration sur $goal';
  }

  @override
  String get completed => 'Réussi';

  @override
  String get notCompleted => 'Non réussi';

  @override
  String get errorEndBeforeStart => 'La fin doit être après le début.';

  @override
  String get errorFuture => 'Les heures ne peuvent pas être dans le futur.';

  @override
  String get errorOverlap => 'Chevauche un autre jeûne.';

  @override
  String get deleteFast => 'Supprimer le jeûne';

  @override
  String get discardFast => 'Abandonner ce jeûne';

  @override
  String get deleteFastTitle => 'Supprimer ce jeûne ?';

  @override
  String get deleteFastBody => 'Il sera retiré de ton historique.';

  @override
  String get discardFastBody =>
      'Le minuteur s\'arrête et ce jeûne n\'est pas enregistré.';

  @override
  String get fastDeleted => 'Jeûne supprimé';

  @override
  String get fastUpdated => 'Jeûne mis à jour';

  @override
  String get undo => 'Annuler';

  @override
  String get historyTitle => 'Historique';

  @override
  String get rangeWeek => '7 jours';

  @override
  String get rangeMonth => '30 jours';

  @override
  String get rangeQuarter => '90 jours';

  @override
  String get rangeAll => 'Tout';

  @override
  String get statStreak => 'Série actuelle';

  @override
  String get statLongest => 'Jeûne le plus long';

  @override
  String get statAverage => 'Jeûne moyen';

  @override
  String get statSuccess => 'Objectifs atteints';

  @override
  String get lastSevenDays => '7 derniers jours';

  @override
  String get lastThirtyDays => '30 derniers jours';

  @override
  String get fastsTitle => 'Tes jeûnes';

  @override
  String get emptyHistoryTitle => 'Pas encore de jeûne';

  @override
  String get emptyHistoryBody =>
      'Termine ton premier jeûne et il apparaîtra ici.';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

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
  String hoursValue(String hours) {
    return '$hours h';
  }

  @override
  String get fastingSection => 'Jeûne';

  @override
  String get notifyComplete => 'Alerte de jeûne réussi';

  @override
  String get notifyCompleteSub => 'Quand tu atteins ton objectif';

  @override
  String get notifyHalfway => 'Coup de pouce à mi-parcours';

  @override
  String get notifyHalfwaySub => 'Un petit encouragement au milieu du jeûne';

  @override
  String get notifyStart => 'Rappel de début de jeûne';

  @override
  String get notifyStartSub => 'Quand ta fenêtre repas se termine';

  @override
  String get notifCompleteTitle => 'Jeûne réussi 🎉';

  @override
  String notifCompleteBody(String goal) {
    return 'Tu as atteint ton objectif de $goal. Termine ton jeûne quand tu veux.';
  }

  @override
  String get notifHalfwayTitle => 'À mi-chemin 💪';

  @override
  String notifHalfwayBody(String done, String left) {
    return 'Déjà $done, encore $left. Tu peux le faire.';
  }

  @override
  String get notifStartTitle => 'C\'est l\'heure de commencer ton jeûne';

  @override
  String notifStartBody(String plan) {
    return 'Ta fenêtre repas $plan est terminée. Touche pour lancer le minuteur.';
  }

  @override
  String get onboarding1Title => 'Le jeûne, tout simplement';

  @override
  String get onboarding1Body =>
      'Lance un jeûne d\'un seul geste et regarde ton anneau de progression se remplir.';

  @override
  String get onboarding2Title => 'Trouve ta fenêtre';

  @override
  String get onboarding2Body =>
      '13:11, 16:8, 18:6 ou un repas par jour. Change de plan quand tu veux.';

  @override
  String get onboarding3Title => 'Des rappels en douceur';

  @override
  String get onboarding3Body =>
      'On te prévient quand ton jeûne est réussi. Tes données restent sur ton appareil.';

  @override
  String get paywallF1 => 'Tous les plans : 18:6, 20:4 et OMAD';

  @override
  String get paywallF2 => 'Durées de jeûne personnalisées';

  @override
  String get paywallF3 => 'Historique et statistiques complets';

  @override
  String get paywallF4 => 'Sans publicité';

  @override
  String get reminderBlocked => 'Les notifications de cette app sont bloquées';

  @override
  String get reminderNeedsPermission =>
      'Les alertes de jeûne ont besoin des notifications. Autorise-les quand ton téléphone le demande.';

  @override
  String get notificationsOffTitle => 'Notifications désactivées';

  @override
  String notificationsOffAndroid(String app) {
    return 'Ton téléphone ne le demandera plus. Pour recevoir les alertes de jeûne, autorise les notifications dans Paramètres › Applications › $app › Notifications.';
  }

  @override
  String notificationsOffIos(String app) {
    return 'Ton téléphone ne le demandera plus. Pour recevoir les alertes de jeûne, autorise les notifications dans Réglages › $app › Notifications.';
  }

  @override
  String fastStartedNoAlerts(String time) {
    return 'Jeûne commencé. Les notifications sont désactivées : pas d\'alerte à $time.';
  }
}
