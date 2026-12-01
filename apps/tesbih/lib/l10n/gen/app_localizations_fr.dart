// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Tasbih';

  @override
  String get navCounter => 'Tasbih';

  @override
  String get navDhikr => 'Dhikr';

  @override
  String get navStats => 'Statistiques';

  @override
  String get navSettings => 'Réglages';

  @override
  String get today => 'Aujourd\'hui';

  @override
  String get yesterday => 'Hier';

  @override
  String todayOfGoal(String count, String goal) {
    return '$count / $goal';
  }

  @override
  String streakChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours d\'affilée',
      one: '1 jour d\'affilée',
    );
    return '$_temp0';
  }

  @override
  String ramadanDay(int day) {
    return 'Ramadan · jour $day';
  }

  @override
  String get changeDhikr => 'Changer de dhikr';

  @override
  String get chooseDhikr => 'Choisis un dhikr';

  @override
  String get tapHint => 'Touche n\'importe où ici pour compter';

  @override
  String get tapAreaLabel => 'Compter';

  @override
  String roundLabel(int round) {
    return 'Tour $round';
  }

  @override
  String get targetReached => 'Objectif atteint · Qu\'Allah l\'accepte';

  @override
  String get undoTooltip => 'Annuler le dernier compte';

  @override
  String get reset => 'Remettre à zéro';

  @override
  String resetTitle(String name) {
    return 'Remettre $name à zéro ?';
  }

  @override
  String get resetBody =>
      'Ce que tu as compté aujourd\'hui reste dans tes statistiques.';

  @override
  String targetChip(String target) {
    return 'Objectif $target';
  }

  @override
  String get targetTitle => 'Objectif';

  @override
  String get targetBody =>
      'À l\'objectif, un tour est terminé, et le compte continue au tour suivant.';

  @override
  String get endless => 'Sans objectif';

  @override
  String get endlessBody => 'Compte sans fin, par tours de 33.';

  @override
  String get customTarget => 'Autre';

  @override
  String get customTargetHint => 'De 1 à 9999';

  @override
  String get numberTooLow => 'Au moins 1';

  @override
  String numberTooHigh(String max) {
    return '$max au maximum';
  }

  @override
  String get guidedShort => 'Après la prière';

  @override
  String get guidedTitle => 'Tasbihat après la prière';

  @override
  String get guidedSubtitle =>
      'Soubhanallah, Al-hamdoulillah et Allahou akbar, 33 fois chacun, puis les paroles de clôture';

  @override
  String guidedStep(int step, int steps) {
    return '$step sur $steps';
  }

  @override
  String get guidedClosing => 'Pour compléter la centaine';

  @override
  String get guidedAccept => 'Qu\'Allah l\'accepte';

  @override
  String get guidedAgain => 'Recommencer';

  @override
  String get dhikrTitle => 'Dhikr';

  @override
  String get presetsSection => 'Dhikr';

  @override
  String get customSection => 'Les tiens';

  @override
  String get counting => 'En cours';

  @override
  String countToday(String count) {
    return '$count aujourd\'hui';
  }

  @override
  String get ramadanTitle => 'Dhikr du Ramadan';

  @override
  String get ramadanBody =>
      'Une invocation pour les nuits du Ramadan, surtout la Nuit du Destin (Laylat al-Qadr).';

  @override
  String get countThis => 'Le compter';

  @override
  String get addCustom => 'Ajoute ton propre dhikr';

  @override
  String customFreeLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count dhikr personnels gratuits',
      one: 'Encore 1 dhikr personnel gratuit',
      zero: 'Plus de dhikr personnel gratuit',
    );
    return '$_temp0';
  }

  @override
  String get customEmptyBody =>
      'Ajoute ton propre dhikr : un nom, son texte arabe si tu veux, et un objectif.';

  @override
  String get newDhikr => 'Nouveau dhikr';

  @override
  String get editDhikr => 'Modifier le dhikr';

  @override
  String get dhikrName => 'Nom';

  @override
  String get dhikrNameHint => 'ex. Ya Latif';

  @override
  String get dhikrArabic => 'Arabe (facultatif)';

  @override
  String get dhikrArabicHint => 'Texte arabe';

  @override
  String get deleteDhikr => 'Supprimer le dhikr';

  @override
  String deleteDhikrTitle(String name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String get deleteDhikrBody =>
      'Ce que tu as compté reste dans tes statistiques.';

  @override
  String dhikrAdded(String name) {
    return '$name ajouté';
  }

  @override
  String get dhikrDeleted => 'Dhikr supprimé';

  @override
  String get undo => 'Annuler';

  @override
  String get statsTitle => 'Statistiques';

  @override
  String goalLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Plus que $count pour ton objectif du jour',
      one: 'Plus que 1 pour ton objectif du jour',
    );
    return '$_temp0';
  }

  @override
  String get goalReached => 'Objectif du jour atteint';

  @override
  String get goalReachedToast =>
      'Objectif du jour atteint · Qu\'Allah l\'accepte';

  @override
  String get streakTile => 'Jours d\'affilée';

  @override
  String get bestStreakTile => 'Meilleure série';

  @override
  String get lifetimeTile => 'Au total';

  @override
  String get rangeTotal => 'Total';

  @override
  String get dailyAverage => 'Moyenne par jour';

  @override
  String get activeDays => 'Jours avec dhikr';

  @override
  String get bestDay => 'Meilleur jour';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String get rangeWeek => '7 jours';

  @override
  String get rangeMonth => '30 jours';

  @override
  String get chartLegend => 'Ligne pointillée : ton objectif du jour';

  @override
  String get byDhikr => 'Par dhikr';

  @override
  String get otherDhikr => 'Dhikr supprimé';

  @override
  String get history => 'Historique';

  @override
  String get historyLockedTitle => 'Tout ton historique est dans Premium';

  @override
  String historyLockedBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'La version gratuite montre les $days derniers jours.',
      one: 'La version gratuite montre seulement aujourd\'hui.',
    );
    return '$_temp0';
  }

  @override
  String get rangeLockedBody =>
      'Les statistiques sur 30 jours viennent avec Premium.';

  @override
  String get emptyStatsTitle => 'Rien de compté pour l\'instant';

  @override
  String get emptyStatsBody =>
      'Tes jours, ta série et tes totaux apparaîtront ici dès que tu commenceras à compter.';

  @override
  String get themesTitle => 'Thèmes du tasbih';

  @override
  String get themesBody => 'Clair et sombre suivent ton téléphone.';

  @override
  String get themesPremiumNote => 'Les thèmes de perles viennent avec Premium.';

  @override
  String get themeInUse => 'Utilisé';

  @override
  String get paletteClassic => 'Or rose';

  @override
  String get paletteOlive => 'Bois d\'olivier';

  @override
  String get paletteNight => 'Nuit';

  @override
  String get paletteRose => 'Rose';

  @override
  String get paletteEmerald => 'Émeraude';

  @override
  String get tesbihSection => 'Tasbih';

  @override
  String get dailyGoal => 'Objectif du jour';

  @override
  String get dailyGoalSub => 'L\'anneau du compteur se remplit jusqu\'à lui';

  @override
  String get goalBody => 'Chaque compte s\'ajoute, quel que soit le dhikr.';

  @override
  String get themeSetting => 'Thème du tasbih';

  @override
  String get clickSound => 'Son de clic';

  @override
  String get clickSoundSub => 'Un léger clic à chaque compte';

  @override
  String get reminder => 'Rappel quotidien';

  @override
  String reminderSub(String time) {
    return 'Chaque jour à $time';
  }

  @override
  String get reminderTime => 'Heure du rappel';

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
  String get reminderTitle => 'Tasbih';

  @override
  String get reminderBody => 'Ton dhikr du jour t\'attend';

  @override
  String get onboarding1Title => 'Compte ton dhikr en paix';

  @override
  String get onboarding1Body =>
      'Touche n\'importe où sur la moitié du bas : une légère vibration à chaque compte, une plus nette à la fin de chaque tour.';

  @override
  String get onboarding2Title => 'Tasbihat après la prière';

  @override
  String get onboarding2Body =>
      '33 Soubhanallah, 33 Al-hamdoulillah, 33 Allahou akbar : tout s\'enchaîne tout seul.';

  @override
  String get onboarding3Title => 'Un peu chaque jour';

  @override
  String get onboarding3Body =>
      'Un objectif quotidien, ta série et, si tu veux, un doux rappel.';

  @override
  String get paywallF1 =>
      'Thèmes de perles : bois d\'olivier, nuit, rose, émeraude';

  @override
  String get paywallF2 => 'Dhikr personnels illimités';

  @override
  String get paywallF3 =>
      'Tout ton historique et les statistiques sur 30 jours';

  @override
  String get paywallF4 => 'Sans publicité';

  @override
  String get dhikrSubhanallah => 'Soubhanallah';

  @override
  String get dhikrSubhanallahMeaning => 'Gloire à Allah';

  @override
  String get dhikrAlhamdulillah => 'Al-hamdoulillah';

  @override
  String get dhikrAlhamdulillahMeaning => 'Louange à Allah';

  @override
  String get dhikrAllahuakbar => 'Allahou akbar';

  @override
  String get dhikrAllahuakbarMeaning => 'Allah est le plus grand';

  @override
  String get dhikrTahlil => 'La ilaha illa Allah';

  @override
  String get dhikrTahlilMeaning => 'Il n\'y a de dieu qu\'Allah';

  @override
  String get dhikrIstighfar => 'Astaghfiroullah';

  @override
  String get dhikrIstighfarMeaning => 'Je demande pardon à Allah';

  @override
  String get dhikrSalawat => 'Allahoumma salli \'ala sayyidina Mouhammad';

  @override
  String get dhikrSalawatMeaning => 'Ô Allah, prie sur notre maître Muhammad';

  @override
  String get dhikrHawqala => 'La hawla wa la qouwwata illa billah';

  @override
  String get dhikrHawqalaMeaning =>
      'Il n\'y a de force ni de puissance qu\'en Allah';

  @override
  String get dhikrBihamdihi => 'Soubhanallahi wa bihamdihi';

  @override
  String get dhikrBihamdihiMeaning => 'Gloire et louange à Allah';

  @override
  String get dhikrAzim => 'Soubhanallahil \'azim';

  @override
  String get dhikrAzimMeaning => 'Gloire à Allah, l\'Immense';

  @override
  String get dhikrHasbunallah => 'Hasbounallahou wa ni\'mal wakil';

  @override
  String get dhikrHasbunallahMeaning =>
      'Allah nous suffit ; Il est notre meilleur garant';

  @override
  String get dhikrRahman => 'Ya Rahman, ya Rahim';

  @override
  String get dhikrRahmanMeaning =>
      'Ô Tout Miséricordieux, ô Très Miséricordieux';

  @override
  String get dhikrAfw =>
      'Allahoumma innaka \'afouwwoun touhibboul \'afwa fa\'fou \'anni';

  @override
  String get dhikrAfwMeaning =>
      'Ô Allah, Tu es Celui qui pardonne et Tu aimes le pardon, alors pardonne-moi';

  @override
  String get closingTehlil =>
      'La ilaha illa Allahou wahdahou la charika lah, lahoul moulkou wa lahoul hamdou wa houwa \'ala koulli chay\'in qadir';

  @override
  String get closingTehlilMeaning =>
      'Il n\'y a de dieu qu\'Allah, Seul, sans associé. À Lui la royauté, à Lui la louange, et Il est capable de toute chose.';
}
