// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Tasbih';

  @override
  String get navCounter => 'Tasbih';

  @override
  String get navDhikr => 'Dhikr';

  @override
  String get navStats => 'Statistik';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String get today => 'Heute';

  @override
  String get yesterday => 'Gestern';

  @override
  String todayOfGoal(String count, String goal) {
    return '$count / $goal';
  }

  @override
  String streakChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage in Folge',
      one: '1 Tag in Folge',
    );
    return '$_temp0';
  }

  @override
  String ramadanDay(int day) {
    return 'Ramadan · Tag $day';
  }

  @override
  String get changeDhikr => 'Dhikr wechseln';

  @override
  String get chooseDhikr => 'Dhikr wählen';

  @override
  String get tapHint => 'Tippe irgendwo hierhin, um zu zählen';

  @override
  String get tapAreaLabel => 'Zählen';

  @override
  String roundLabel(int round) {
    return 'Runde $round';
  }

  @override
  String get targetReached => 'Ziel erreicht · Möge Allah es annehmen';

  @override
  String get undoTooltip => 'Letzte Zählung zurücknehmen';

  @override
  String get reset => 'Zurücksetzen';

  @override
  String resetTitle(String name) {
    return '$name auf null setzen?';
  }

  @override
  String get resetBody =>
      'Was du heute gezählt hast, bleibt in deiner Statistik.';

  @override
  String targetChip(String target) {
    return 'Ziel $target';
  }

  @override
  String get targetTitle => 'Ziel';

  @override
  String get targetBody =>
      'Am Ziel ist eine Runde voll, und die Zählung geht in der nächsten weiter.';

  @override
  String get endless => 'Ohne Ziel';

  @override
  String get endlessBody => 'Zählt immer weiter, in Runden zu 33.';

  @override
  String get customTarget => 'Eigenes';

  @override
  String get customTargetHint => '1 bis 9999';

  @override
  String get numberTooLow => 'Mindestens 1';

  @override
  String numberTooHigh(String max) {
    return 'Höchstens $max';
  }

  @override
  String get guidedShort => 'Nach dem Gebet';

  @override
  String get guidedTitle => 'Tasbihat nach dem Gebet';

  @override
  String get guidedSubtitle =>
      'Je 33-mal Subhanallah, Alhamdulillah und Allahu Akbar, dann die abschließenden Worte';

  @override
  String guidedStep(int step, int steps) {
    return '$step von $steps';
  }

  @override
  String get guidedClosing => 'Zur Vervollständigung der Hundert';

  @override
  String get guidedAccept => 'Möge Allah es annehmen';

  @override
  String get guidedAgain => 'Neu beginnen';

  @override
  String get dhikrTitle => 'Dhikr';

  @override
  String get presetsSection => 'Dhikr';

  @override
  String get customSection => 'Eigene';

  @override
  String get counting => 'Wird gezählt';

  @override
  String countToday(String count) {
    return '$count heute';
  }

  @override
  String get ramadanTitle => 'Dhikr für den Ramadan';

  @override
  String get ramadanBody =>
      'Ein Bittgebet für die Nächte des Ramadan, besonders für die Nacht der Bestimmung (Lailat al-Qadr).';

  @override
  String get countThis => 'Zählen';

  @override
  String get addCustom => 'Eigenen Dhikr hinzufügen';

  @override
  String customFreeLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count kostenlose eigene Dhikr',
      one: 'Noch 1 kostenloser eigener Dhikr',
      zero: 'Keine kostenlosen eigenen Dhikr mehr',
    );
    return '$_temp0';
  }

  @override
  String get customEmptyBody =>
      'Füge einen eigenen Dhikr hinzu: einen Namen, wenn du magst den arabischen Text, und ein Ziel.';

  @override
  String get newDhikr => 'Neuer Dhikr';

  @override
  String get editDhikr => 'Dhikr bearbeiten';

  @override
  String get dhikrName => 'Name';

  @override
  String get dhikrNameHint => 'z. B. Ya Latif';

  @override
  String get dhikrArabic => 'Arabisch (optional)';

  @override
  String get dhikrArabicHint => 'Arabischer Text';

  @override
  String get deleteDhikr => 'Dhikr löschen';

  @override
  String deleteDhikrTitle(String name) {
    return '„$name“ löschen?';
  }

  @override
  String get deleteDhikrBody =>
      'Was du gezählt hast, bleibt in deiner Statistik.';

  @override
  String dhikrAdded(String name) {
    return '$name hinzugefügt';
  }

  @override
  String get dhikrDeleted => 'Dhikr gelöscht';

  @override
  String get undo => 'Rückgängig';

  @override
  String get statsTitle => 'Statistik';

  @override
  String goalLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count bis zum Tagesziel',
      one: 'Noch 1 bis zum Tagesziel',
    );
    return '$_temp0';
  }

  @override
  String get goalReached => 'Tagesziel erreicht';

  @override
  String get goalReachedToast => 'Tagesziel erreicht · Möge Allah es annehmen';

  @override
  String get streakTile => 'Tage in Folge';

  @override
  String get bestStreakTile => 'Längste Serie';

  @override
  String get lifetimeTile => 'Insgesamt';

  @override
  String get rangeTotal => 'Summe';

  @override
  String get dailyAverage => 'Schnitt pro Tag';

  @override
  String get activeDays => 'Tage mit Dhikr';

  @override
  String get bestDay => 'Bester Tag';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get rangeWeek => '7 Tage';

  @override
  String get rangeMonth => '30 Tage';

  @override
  String get chartLegend => 'Gestrichelte Linie: dein Tagesziel';

  @override
  String get byDhikr => 'Nach Dhikr';

  @override
  String get otherDhikr => 'Gelöschter Dhikr';

  @override
  String get history => 'Verlauf';

  @override
  String get historyLockedTitle => 'Der ganze Verlauf ist in Premium';

  @override
  String historyLockedBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Kostenlos siehst du die letzten $days Tage.',
      one: 'Kostenlos siehst du heute.',
    );
    return '$_temp0';
  }

  @override
  String get rangeLockedBody => '30-Tage-Statistik gibt es mit Premium.';

  @override
  String get emptyStatsTitle => 'Noch nichts gezählt';

  @override
  String get emptyStatsBody =>
      'Deine Tage, deine Serie und deine Summen erscheinen hier, sobald du zu zählen beginnst.';

  @override
  String get themesTitle => 'Tasbih-Designs';

  @override
  String get themesBody => 'Hell und dunkel richten sich nach deinem Handy.';

  @override
  String get themesPremiumNote => 'Die Perlen-Designs gibt es mit Premium.';

  @override
  String get themeInUse => 'Aktiv';

  @override
  String get paletteClassic => 'Roségold';

  @override
  String get paletteOlive => 'Olivenholz';

  @override
  String get paletteNight => 'Nacht';

  @override
  String get paletteRose => 'Rose';

  @override
  String get paletteEmerald => 'Smaragd';

  @override
  String get tesbihSection => 'Tasbih';

  @override
  String get dailyGoal => 'Tagesziel';

  @override
  String get dailyGoalSub => 'Der Ring am Zähler füllt sich bis dorthin';

  @override
  String get goalBody => 'Jede Zählung zählt mit, egal welcher Dhikr.';

  @override
  String get themeSetting => 'Tasbih-Design';

  @override
  String get clickSound => 'Klickton';

  @override
  String get clickSoundSub => 'Ein leises Klicken bei jeder Zählung';

  @override
  String get reminder => 'Tägliche Erinnerung';

  @override
  String reminderSub(String time) {
    return 'Jeden Tag um $time';
  }

  @override
  String get reminderTime => 'Uhrzeit der Erinnerung';

  @override
  String get reminderBlocked => 'Mitteilungen sind für diese App blockiert';

  @override
  String get reminderNeedsPermission =>
      'Die Erinnerung braucht Mitteilungen. Erlaube sie, wenn dein Handy fragt.';

  @override
  String get notificationsOffTitle => 'Mitteilungen sind aus';

  @override
  String notificationsOffAndroid(String app) {
    return 'Dein Handy fragt nicht mehr. Für die Erinnerung erlaube Mitteilungen unter Einstellungen › Apps › $app › Benachrichtigungen.';
  }

  @override
  String notificationsOffIos(String app) {
    return 'Dein Handy fragt nicht mehr. Für die Erinnerung erlaube Mitteilungen unter Einstellungen › $app › Mitteilungen.';
  }

  @override
  String get reminderTitle => 'Tasbih';

  @override
  String get reminderBody => 'Dein Dhikr für heute wartet auf dich';

  @override
  String get onboarding1Title => 'Zähle deinen Dhikr in Ruhe';

  @override
  String get onboarding1Body =>
      'Tippe irgendwo auf die untere Hälfte: ein leichtes Vibrieren bei jeder Zählung, ein deutliches am Ende jeder Runde.';

  @override
  String get onboarding2Title => 'Tasbihat nach dem Gebet';

  @override
  String get onboarding2Body =>
      '33 Subhanallah, 33 Alhamdulillah, 33 Allahu Akbar: es geht von selbst weiter.';

  @override
  String get onboarding3Title => 'Jeden Tag ein wenig';

  @override
  String get onboarding3Body =>
      'Ein Tagesziel, deine Serie und, wenn du möchtest, eine sanfte Erinnerung.';

  @override
  String get paywallF1 => 'Perlen-Designs: Olivenholz, Nacht, Rose, Smaragd';

  @override
  String get paywallF2 => 'Unbegrenzt eigene Dhikr';

  @override
  String get paywallF3 => 'Der ganze Verlauf und die 30-Tage-Statistik';

  @override
  String get paywallF4 => 'Keine Werbung';

  @override
  String get dhikrSubhanallah => 'Subhanallah';

  @override
  String get dhikrSubhanallahMeaning => 'Gepriesen sei Allah';

  @override
  String get dhikrAlhamdulillah => 'Alhamdulillah';

  @override
  String get dhikrAlhamdulillahMeaning => 'Alles Lob gebührt Allah';

  @override
  String get dhikrAllahuakbar => 'Allahu Akbar';

  @override
  String get dhikrAllahuakbarMeaning => 'Allah ist der Größte';

  @override
  String get dhikrTahlil => 'La ilaha illallah';

  @override
  String get dhikrTahlilMeaning => 'Es gibt keinen Gott außer Allah';

  @override
  String get dhikrIstighfar => 'Astaghfirullah';

  @override
  String get dhikrIstighfarMeaning => 'Ich bitte Allah um Vergebung';

  @override
  String get dhikrSalawat => 'Allahumma salli ala sayyidina Muhammad';

  @override
  String get dhikrSalawatMeaning => 'O Allah, segne unseren Herrn Muhammad';

  @override
  String get dhikrHawqala => 'La hawla wa la quwwata illa billah';

  @override
  String get dhikrHawqalaMeaning =>
      'Es gibt keine Macht und keine Kraft außer bei Allah';

  @override
  String get dhikrBihamdihi => 'Subhanallahi wa bihamdihi';

  @override
  String get dhikrBihamdihiMeaning =>
      'Gepriesen sei Allah, und Ihm gebührt das Lob';

  @override
  String get dhikrAzim => 'Subhanallahil Azim';

  @override
  String get dhikrAzimMeaning => 'Gepriesen sei Allah, der Allgewaltige';

  @override
  String get dhikrHasbunallah => 'Hasbunallahu wa ni\'mal wakil';

  @override
  String get dhikrHasbunallahMeaning =>
      'Allah genügt uns, und welch vortrefflicher Sachwalter ist Er';

  @override
  String get dhikrRahman => 'Ya Rahman, ya Rahim';

  @override
  String get dhikrRahmanMeaning => 'O Allerbarmer, o Barmherziger';

  @override
  String get dhikrAfw => 'Allahumma innaka afuwwun tuhibbul afwa fa\'fu anni';

  @override
  String get dhikrAfwMeaning =>
      'O Allah, Du bist der Verzeihende und liebst das Verzeihen, so verzeih mir';

  @override
  String get closingTehlil =>
      'La ilaha illallahu wahdahu la scharika lah, lahul mulku wa lahul hamdu wa huwa ala kulli schai\'in qadir';

  @override
  String get closingTehlilMeaning =>
      'Es gibt keinen Gott außer Allah, dem Einen, der keinen Partner hat. Ihm gehört die Herrschaft und Ihm gebührt das Lob, und Er hat Macht über alle Dinge.';
}
