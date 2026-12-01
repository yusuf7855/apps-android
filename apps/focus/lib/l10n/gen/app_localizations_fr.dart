// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Tempo';

  @override
  String get navTimer => 'Minuteur';

  @override
  String get navHistory => 'Historique';

  @override
  String get navStats => 'Stats';

  @override
  String get navSettings => 'Réglages';

  @override
  String get phaseFocus => 'Concentration';

  @override
  String get phaseShortBreak => 'Pause courte';

  @override
  String get phaseLongBreak => 'Pause longue';

  @override
  String get titleReady => 'On s’y met ?';

  @override
  String get titleFocusing => 'En pleine concentration';

  @override
  String get titleOnBreak => 'C’est la pause';

  @override
  String get titleBreakNext => 'L’heure d’une pause';

  @override
  String get titlePaused => 'En pause';

  @override
  String get startFocus => 'Me concentrer';

  @override
  String get startBreak => 'Lancer la pause';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Reprendre';

  @override
  String get skip => 'Passer';

  @override
  String get stop => 'Arrêter';

  @override
  String get skipBreak => 'Passer la pause';

  @override
  String get pausedLabel => 'En pause';

  @override
  String endsAt(String time) {
    return 'Fin à $time';
  }

  @override
  String sessionOfSet(int number, int total) {
    return 'Séance $number sur $total';
  }

  @override
  String setProgress(int done, int total) {
    return '$done sur $total faites';
  }

  @override
  String get setDone => 'Cycle terminé 🎉';

  @override
  String get shortBreakHint => 'Lève-toi, étire-toi, regarde par la fenêtre.';

  @override
  String get longBreakHint =>
      'Cycle terminé. Prends une vraie pause, tu l’as méritée.';

  @override
  String get stopTitle => 'Arrêter cette séance ?';

  @override
  String get skipTitle => 'Passer à la pause ?';

  @override
  String endEarlyBody(String time) {
    return 'Tes $time de concentration seront enregistrées comme séance écourtée.';
  }

  @override
  String get endEarlyNothingBody =>
      'Moins d’une minute : rien ne sera enregistré.';

  @override
  String savedPartial(String time) {
    return '$time de concentration enregistrées';
  }

  @override
  String get focusDoneToast => 'Séance terminée ✓ C’est l’heure de la pause.';

  @override
  String focusDoneBreakToast(int minutes) {
    return 'Séance terminée ✓ Ta pause de $minutes minutes a commencé.';
  }

  @override
  String get breakOverToast => 'Fin de la pause. On enchaîne ?';

  @override
  String get backToFocusToast => 'On se reconcentre 💪';

  @override
  String get goalReachedToast => 'Objectif du jour atteint ! 🎉';

  @override
  String get awayTitle => 'Pendant ton absence';

  @override
  String awayFocusDone(String time, String length) {
    return 'Séance terminée à $time ($length)';
  }

  @override
  String awayBreakDone(String phase, String time) {
    return '$phase finie à $time';
  }

  @override
  String get today => 'Aujourd’hui';

  @override
  String get yesterday => 'Hier';

  @override
  String goalProgress(int done, int goal) {
    String _temp0 = intl.Intl.pluralLogic(
      goal,
      locale: localeName,
      other: '$done séances sur $goal',
      one: '$done séance sur 1',
    );
    return '$_temp0';
  }

  @override
  String toGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Plus que $count pour ton objectif',
      one: 'Plus qu’une pour ton objectif',
    );
    return '$_temp0';
  }

  @override
  String get goalReachedLine => 'Objectif du jour atteint 🎉';

  @override
  String get focused => 'de concentration';

  @override
  String focusedTime(String time) {
    return '$time de concentration';
  }

  @override
  String get streakTooltip => 'Jours d’affilée avec l’objectif atteint';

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
  String sessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séances',
      one: '1 séance',
      zero: 'Aucune séance',
    );
    return '$_temp0';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String hoursShort(int hours) {
    return '$hours h';
  }

  @override
  String durationHm(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get whatAreYouWorkingOn => 'Sur quoi travailles-tu ?';

  @override
  String get noLabel => 'Sans étiquette';

  @override
  String get addLabel => 'Ajouter une étiquette';

  @override
  String get labelWork => 'Travail';

  @override
  String get labelStudy => 'Études';

  @override
  String get labelReading => 'Lecture';

  @override
  String get labelWriting => 'Écriture';

  @override
  String get labelCode => 'Code';

  @override
  String get labelCreative => 'Créatif';

  @override
  String get newLabel => 'Nouvelle';

  @override
  String get newLabelTitle => 'Nouvelle étiquette';

  @override
  String get labelNameHint => 'ex. Mémoire, Espagnol, Guitare';

  @override
  String get createLabel => 'Créer l’étiquette';

  @override
  String labelCreated(String name) {
    return 'Étiquette « $name » ajoutée';
  }

  @override
  String get manageLabels => 'Étiquettes';

  @override
  String labelsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'De base + $count à toi',
      one: 'De base + 1 à toi',
      zero: 'Étiquettes de base, ajoute les tiennes',
    );
    return '$_temp0';
  }

  @override
  String get yourLabels => 'Tes étiquettes';

  @override
  String get builtInLabels => 'De base';

  @override
  String get noCustomLabels => 'Tu n’en as pas encore ajouté.';

  @override
  String freeLabelsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count étiquettes perso gratuites',
      one: 'Encore 1 étiquette perso gratuite',
      zero: 'Plus d’étiquettes perso gratuites. Illimitées avec Premium.',
    );
    return '$_temp0';
  }

  @override
  String deleteLabelTitle(String name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String get deleteLabelBody =>
      'Ses séances gardent leur durée et apparaissent sans étiquette.';

  @override
  String get labelDeleted => 'Étiquette supprimée';

  @override
  String get undo => 'Annuler';

  @override
  String get historyTitle => 'Historique';

  @override
  String get addSession => 'Ajouter une séance';

  @override
  String get emptyHistoryTitle => 'Pas encore de séance';

  @override
  String get emptyHistoryBody =>
      'Tes séances terminées apparaissent ici. Une séance loin du téléphone ? Ajoute-la à la main.';

  @override
  String get partial => 'Écourtée';

  @override
  String get manualTag => 'Ajoutée';

  @override
  String get editSessionTitle => 'Modifier la séance';

  @override
  String get newSessionTitle => 'Ajouter une séance';

  @override
  String get newSessionHint => 'Une séance loin du téléphone ? Note-la ici.';

  @override
  String get startedAt => 'Début';

  @override
  String get lengthLabel => 'Durée';

  @override
  String get less => 'Moins';

  @override
  String get more => 'Plus';

  @override
  String get previousDay => 'Jour précédent';

  @override
  String get nextDay => 'Jour suivant';

  @override
  String get sessionUpdated => 'Séance modifiée';

  @override
  String get sessionAdded => 'Séance ajoutée';

  @override
  String get sessionDeleted => 'Séance supprimée';

  @override
  String get deleteSession => 'Supprimer la séance';

  @override
  String get deleteSessionTitle => 'Supprimer cette séance ?';

  @override
  String get deleteSessionBody =>
      'Son temps de concentration sera retiré de tes stats.';

  @override
  String get errorFuture => 'C’est dans le futur.';

  @override
  String errorTooShort(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Une séance dure au moins $minutes minutes.',
      one: 'Une séance dure au moins 1 minute.',
    );
    return '$_temp0';
  }

  @override
  String errorTooLong(int hours) {
    return 'Une séance dure au plus $hours heures.';
  }

  @override
  String get errorOverlap => 'Elle chevauche une autre séance.';

  @override
  String get statsTitle => 'Statistiques';

  @override
  String get rangeWeek => '7 jours';

  @override
  String get rangeMonth => '30 jours';

  @override
  String get rangeQuarter => '90 jours';

  @override
  String get statToday => 'Concentration du jour';

  @override
  String get statTodaySessions => 'Séances du jour';

  @override
  String get statStreak => 'Série d’objectifs';

  @override
  String get statGoalDays => 'Jours avec objectif';

  @override
  String get statTotal => 'Concentration totale';

  @override
  String get statAverage => 'Moyenne par jour';

  @override
  String get chartSessions => 'Séances par jour';

  @override
  String chartLegend(int goal) {
    return 'Pointillés : ton objectif de $goal par jour';
  }

  @override
  String chartLegendWeekly(int goal) {
    return 'Moyennes par semaine · pointillés : ton objectif de $goal par jour';
  }

  @override
  String get byLabelTitle => 'Concentration par étiquette';

  @override
  String get byLabelEmpty => 'Pas encore de concentration sur cette période.';

  @override
  String get bestHoursTitle => 'Tes meilleures heures';

  @override
  String bestHoursLine(String from, String to) {
    return 'Tu te concentres le plus entre $from et $to.';
  }

  @override
  String get bestHoursEmpty =>
      'Termine quelques séances pour voir tes meilleures heures.';

  @override
  String get bestHoursLockedTitle => 'Trouve tes meilleures heures';

  @override
  String get bestHoursLockedBody =>
      'Vois à quels moments de la journée tu te concentres le plus, sur 90 jours.';

  @override
  String get unlock => 'Débloquer';

  @override
  String get emptyStatsTitle => 'Pas encore de stats';

  @override
  String get emptyStatsBody =>
      'Termine ta première séance pour voir ta semaine.';

  @override
  String get timerSection => 'Minuteur';

  @override
  String get durations => 'Durée des séances';

  @override
  String get durationsSub =>
      'Concentration · pause courte · pause longue (min)';

  @override
  String longBreakNote(int count) {
    return 'Une pause longue arrive toutes les $count séances.';
  }

  @override
  String get resetDurations => 'Revenir à 25 / 5 / 15';

  @override
  String get dailyGoal => 'Objectif du jour';

  @override
  String get dailyGoalSub => 'Séances de concentration par jour';

  @override
  String get goalHint =>
      'Quatre séances, c’est une belle matinée de travail en profondeur.';

  @override
  String goalAbout(String time) {
    return 'Environ $time de concentration';
  }

  @override
  String get autoStartBreaks => 'Lancer les pauses toutes seules';

  @override
  String get autoStartBreaksSub =>
      'La pause commence dès qu’une séance se termine.';

  @override
  String get autoStartFocus => 'Lancer les séances toutes seules';

  @override
  String get autoStartFocusSub =>
      'La séance suivante démarre à la fin de la pause, si l’app est ouverte.';

  @override
  String get alerts => 'Alertes de séance';

  @override
  String get alertsSub =>
      'Une notification à la fin d’une séance ou d’une pause, même app fermée.';

  @override
  String get alertsBlocked => 'Les notifications de cette app sont désactivées';

  @override
  String get alertsNeedPermission =>
      'Les alertes de séance ont besoin des notifications. Autorise-les quand ton téléphone le demande.';

  @override
  String get notificationsOffTitle => 'Notifications désactivées';

  @override
  String notificationsOffAndroid(String app) {
    return 'Ton téléphone ne le demandera plus. Pour recevoir les alertes de séance, autorise les notifications dans Paramètres › Applications › $app › Notifications.';
  }

  @override
  String notificationsOffIos(String app) {
    return 'Ton téléphone ne le demandera plus. Pour recevoir les alertes de séance, autorise les notifications dans Réglages › $app › Notifications.';
  }

  @override
  String get silentSessionHint =>
      'Notifications désactivées : pas d’alerte à la fin du temps.';

  @override
  String get allowNotifications => 'Autoriser';

  @override
  String get alertFocusDoneTitle => 'Séance terminée ✓';

  @override
  String get alertGoalTitle => 'Objectif du jour atteint ! 🎉';

  @override
  String alertProgress(int done, int goal) {
    return '$done sur $goal aujourd’hui.';
  }

  @override
  String alertSessionsToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séances aujourd’hui.',
      one: '1 séance aujourd’hui.',
    );
    return '$_temp0';
  }

  @override
  String alertBreakStarted(int minutes) {
    return 'Ta pause de $minutes minutes a commencé.';
  }

  @override
  String alertBreakNext(int minutes) {
    return 'C’est l’heure d’une pause de $minutes minutes.';
  }

  @override
  String alertLongBreakStarted(int minutes) {
    return 'Cycle terminé : profite de $minutes minutes de pause.';
  }

  @override
  String alertLongBreakNext(int minutes) {
    return 'Cycle terminé : c’est l’heure de $minutes minutes de pause.';
  }

  @override
  String get alertBreakDoneTitle => 'Fin de la pause';

  @override
  String get alertBreakDoneBody => 'On enchaîne avec la séance suivante ?';

  @override
  String get onboarding1Title => 'Concentre-toi par sprints';

  @override
  String get onboarding1Body =>
      '25 minutes de concentration, puis une petite pause. Simple, et ça marche.';

  @override
  String get onboarding2Title => 'Vois où passe ton temps';

  @override
  String get onboarding2Body =>
      'Étiquette tes séances, fixe-toi un objectif du jour et garde ta série.';

  @override
  String get onboarding3Title => 'On te prévient';

  @override
  String get onboarding3Body =>
      'Une douce alerte à la fin d’une séance ou d’une pause, même app fermée.';

  @override
  String get paywallF1 => 'Tes propres durées de séance et de pause';

  @override
  String get paywallF2 => 'Étiquettes perso illimitées';

  @override
  String get paywallF3 => 'Stats sur 30 et 90 jours + tes meilleures heures';

  @override
  String get paywallF4 => 'Sans publicité';
}
