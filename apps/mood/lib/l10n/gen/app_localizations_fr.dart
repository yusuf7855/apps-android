// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Hue';

  @override
  String get navToday => 'Aujourd’hui';

  @override
  String get navCalendar => 'Calendrier';

  @override
  String get navInsights => 'Analyses';

  @override
  String get navSettings => 'Réglages';

  @override
  String get moodAwful => 'Horrible';

  @override
  String get moodBad => 'Mauvais';

  @override
  String get moodOkay => 'Bof';

  @override
  String get moodGood => 'Bien';

  @override
  String get moodGreat => 'Super';

  @override
  String get greetingMorning => 'Bonjour';

  @override
  String get greetingAfternoon => 'Bon après-midi';

  @override
  String get greetingEvening => 'Bonsoir';

  @override
  String get greetingNight => 'Salut, oiseau de nuit';

  @override
  String get howAreYou => 'Comment te sens-tu ?';

  @override
  String get tapToCheckIn => 'Touche un visage pour noter ton humeur';

  @override
  String get reactionGreat => 'Trop bien ! ✨';

  @override
  String get reactionGood => 'Ça fait plaisir 🙂';

  @override
  String get reactionOkay => 'Merci d’avoir pris un moment';

  @override
  String get reactionLow => 'Merci de l’avoir partagé. Prends soin de toi 💛';

  @override
  String savedAt(String time) {
    return 'Enregistré à $time';
  }

  @override
  String get whatsUp => 'Qu’as-tu fait ?';

  @override
  String get noteHint => 'Ajouter une note…';

  @override
  String get notePrivate => 'Privé : ton journal reste sur cet appareil';

  @override
  String get done => 'Terminé';

  @override
  String get thisWeek => 'Cette semaine';

  @override
  String get todayTitle => 'Aujourd’hui';

  @override
  String averageValue(String value) {
    return 'moy. $value';
  }

  @override
  String get noEntriesToday => 'Tes humeurs du jour s’afficheront ici.';

  @override
  String get streakTooltip => 'Série de jours';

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
  String milestoneToast(int days) {
    return '$days jours d’affilée ! 🎉';
  }

  @override
  String milestoneGentle(int days) {
    return '$days jours d’affilée. Prends soin de toi aujourd’hui 💛';
  }

  @override
  String get entrySaved => 'Humeur enregistrée';

  @override
  String get entryUpdated => 'Humeur mise à jour';

  @override
  String get entryDeleted => 'Humeur supprimée';

  @override
  String get undo => 'Annuler';

  @override
  String get newEntryTitle => 'Nouvelle humeur';

  @override
  String get editEntryTitle => 'Modifier l’humeur';

  @override
  String get time => 'Heure';

  @override
  String get errorFuture => 'Une humeur ne peut pas être dans le futur.';

  @override
  String get tagsTitle => 'Activités';

  @override
  String get deleteEntry => 'Supprimer';

  @override
  String get discardEntryTitle => 'Abandonner cette humeur ?';

  @override
  String get discardChangesTitle => 'Abandonner les modifications ?';

  @override
  String get discardBody => 'Ce que tu as saisi ne sera pas enregistré.';

  @override
  String get discard => 'Abandonner';

  @override
  String get keepEditing => 'Continuer la saisie';

  @override
  String get tagSleep => 'Bien dormi';

  @override
  String get tagExercise => 'Sport';

  @override
  String get tagNature => 'Nature';

  @override
  String get tagFriends => 'Amis';

  @override
  String get tagFamily => 'Famille';

  @override
  String get tagLove => 'Amour';

  @override
  String get tagWork => 'Travail';

  @override
  String get tagReading => 'Lecture';

  @override
  String get tagRest => 'Repos';

  @override
  String get tagFood => 'Bon repas';

  @override
  String get tagMusic => 'Musique';

  @override
  String get tagCreative => 'Créativité';

  @override
  String get tagSelfcare => 'Prendre soin de soi';

  @override
  String get tagUnwell => 'Pas en forme';

  @override
  String get newTag => 'Nouvelle';

  @override
  String get newTagTitle => 'Nouvelle activité';

  @override
  String get tagNameHint => 'Nom, ex. Yoga';

  @override
  String get createTag => 'Ajouter l’activité';

  @override
  String tagCreated(String name) {
    return '$name ajoutée';
  }

  @override
  String get manageTags => 'Activités';

  @override
  String get manageTagsSub =>
      'Masque celles de base, ajoute ou supprime les tiennes';

  @override
  String get yourTags => 'Tes activités';

  @override
  String get noCustomTags => 'Tu n’en as pas encore ajouté.';

  @override
  String get builtInTags => 'De base';

  @override
  String freeTagsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count activités perso gratuites',
      one: 'Encore 1 activité perso gratuite',
      zero: 'Plus d’activité perso gratuite. Illimité avec Premium.',
    );
    return '$_temp0';
  }

  @override
  String deleteTagTitle(String name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String get deleteTagBody =>
      'Elle disparaît de tes humeurs notées. Tes humeurs et tes notes restent.';

  @override
  String get tagDeleted => 'Activité supprimée';

  @override
  String get calendarTitle => 'Calendrier';

  @override
  String get viewMonth => 'Mois';

  @override
  String get viewYear => 'Année';

  @override
  String get previousMonth => 'Précédent';

  @override
  String get nextMonth => 'Suivant';

  @override
  String get monthEntriesTitle => 'Humeurs du mois';

  @override
  String get noEntriesMonth => 'Aucune humeur ce mois-ci.';

  @override
  String get monthAverage => 'Moyenne du mois';

  @override
  String get daysLogged => 'Jours notés';

  @override
  String daysLoggedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours notés',
      one: '1 jour noté',
    );
    return '$_temp0';
  }

  @override
  String get lockedMonthTitle => 'Chaque mois en couleur';

  @override
  String get lockedMonthBody =>
      'Tes humeurs sont en sécurité et listées ci-dessous. Premium les affiche toutes dans le calendrier.';

  @override
  String get lockedYearBody => 'Premium affiche toute ton année en pixels.';

  @override
  String get unlock => 'Débloquer';

  @override
  String get dayEmpty => 'Rien de noté ce jour-là.';

  @override
  String checkIns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count humeurs',
      one: '1 humeur',
    );
    return '$_temp0';
  }

  @override
  String get addForDay => 'Ajouter une humeur';

  @override
  String get insightsTitle => 'Analyses';

  @override
  String get rangeMonth => '30 jours';

  @override
  String get rangeQuarter => '90 jours';

  @override
  String get rangeYear => 'Année';

  @override
  String get statStreak => 'Série actuelle';

  @override
  String get statBestStreak => 'Meilleure série';

  @override
  String get statCheckIns => 'Humeurs notées';

  @override
  String get statAverage => 'Humeur moyenne';

  @override
  String get trendTitle => 'Ton humeur au fil du temps';

  @override
  String get weekdayTitle => 'Par jour de la semaine';

  @override
  String get distributionTitle => 'Répartition des humeurs';

  @override
  String get liftsTitle => 'Ce qui te remonte le moral';

  @override
  String get liftsSubtitle => 'Ton humeur moyenne avec et sans chaque activité';

  @override
  String get liftsEmpty =>
      'Ajoute des activités à quelques humeurs de plus pour voir des tendances.';

  @override
  String get lowsTitle => 'Souvent les jours difficiles';

  @override
  String get liftsLockedTitle => 'Découvre ce qui te fait du bien';

  @override
  String get liftsLockedBody =>
      'Vois quelles activités accompagnent tes meilleurs jours.';

  @override
  String withVsWithout(String withValue, String withoutValue) {
    return '$withValue avec · $withoutValue sans';
  }

  @override
  String get emptyInsightsTitle => 'Aucune humeur pour l’instant';

  @override
  String get emptyInsightsBody =>
      'Note ton humeur quelques jours et tes tendances apparaîtront ici.';

  @override
  String get disclaimer =>
      'Hue est un journal personnel, pas un outil médical ni de santé mentale. Si tu traverses une période difficile, parles-en à une personne de confiance ou à un professionnel de santé.';

  @override
  String get journalSection => 'Journal';

  @override
  String get reminder => 'Rappel quotidien';

  @override
  String reminderSub(String time) {
    return 'Un petit rappel à $time';
  }

  @override
  String get reminderTime => 'Heure du rappel';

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
  String get notMedicalTitle => 'Pas un outil médical';

  @override
  String get notMedicalBody =>
      'Si tu traverses une période difficile, parles-en à une personne de confiance ou à un professionnel.';

  @override
  String get reminderTitle => 'Comment te sens-tu ? 🌤️';

  @override
  String get reminderBody1 => 'Prends dix secondes pour faire le point.';

  @override
  String get reminderBody2 => 'Une note rapide fait durer ta série.';

  @override
  String get reminderBody3 =>
      'Comment s’est passée ta journée ? Ajoute-la à ton journal.';

  @override
  String get onboarding1Title => 'Écoute ce que tu ressens';

  @override
  String get onboarding1Body =>
      'Note ton humeur d’un geste. Ajoute tes activités et une note si tu veux.';

  @override
  String get onboarding2Title => 'Découvre tes tendances';

  @override
  String get onboarding2Body =>
      'Tes jours en couleur, des graphiques hebdo et ce qui te remonte le moral.';

  @override
  String get onboarding3Title => 'Privé par nature';

  @override
  String get onboarding3Body =>
      'Ton journal reste sur ton appareil. Un petit rappel quotidien t’aide à continuer.';

  @override
  String get paywallF1 => 'Tout ton historique en couleur + l’année en pixels';

  @override
  String get paywallF2 => 'Ce qui te remonte le moral';

  @override
  String get paywallF3 => 'Tendances sur 90 jours et sur l’année';

  @override
  String get paywallF4 => 'Activités perso illimitées';

  @override
  String get paywallF5 => 'Sans publicité';
}
