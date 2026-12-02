// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Streak';

  @override
  String get navToday => 'Heute';

  @override
  String get navStats => 'Statistik';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String get greetingMorning => 'Guten Morgen';

  @override
  String get greetingAfternoon => 'Guten Tag';

  @override
  String get greetingEvening => 'Guten Abend';

  @override
  String get greetingNight => 'Gute Nacht';

  @override
  String todayProgress(int done, int total) {
    return '$done von $total erledigt';
  }

  @override
  String get todayAllDone => 'Perfekter Tag! 🎉';

  @override
  String get todayKeepGoing => 'Weiter so, du machst das super.';

  @override
  String get todayStart => 'Jede Serie beginnt mit dem ersten Häkchen.';

  @override
  String get todayNothingScheduled => 'Für diesen Tag ist nichts geplant.';

  @override
  String get restDay => 'Ruhetag';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage in Folge',
      one: '1 Tag in Folge',
      zero: 'Noch keine Serie',
    );
    return '$_temp0';
  }

  @override
  String goalProgress(int count, int goal) {
    return 'Heute $count/$goal';
  }

  @override
  String markDone(String name) {
    return '$name als erledigt markieren';
  }

  @override
  String get emptyTitle => 'Pflanze deine erste Gewohnheit';

  @override
  String get emptyBody =>
      'Kleine tägliche Schritte bringen große Ergebnisse. Fang mit einer einzigen an.';

  @override
  String get addHabit => 'Gewohnheit hinzufügen';

  @override
  String get newHabit => 'Neue Gewohnheit';

  @override
  String get editHabit => 'Gewohnheit bearbeiten';

  @override
  String get habitName => 'Name';

  @override
  String get habitNameHint => 'z. B. 10 Seiten lesen';

  @override
  String get nameRequired => 'Gib deiner Gewohnheit einen Namen';

  @override
  String get templates => 'Schnellstart';

  @override
  String get icon => 'Symbol';

  @override
  String get color => 'Farbe';

  @override
  String get lockedColor => 'Premium-Farbe';

  @override
  String get frequency => 'Häufigkeit';

  @override
  String get everyDay => 'Jeden Tag';

  @override
  String get specificDays => 'Bestimmte Tage';

  @override
  String get pickAtLeastOneDay => 'Wähle mindestens einen Tag';

  @override
  String get dailyGoal => 'Tagesziel';

  @override
  String timesPerDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-mal am Tag',
      one: 'Einmal am Tag',
    );
    return '$_temp0';
  }

  @override
  String get reminder => 'Erinnerung';

  @override
  String get reminderOff => 'Aus';

  @override
  String get deleteHabit => 'Gewohnheit löschen';

  @override
  String get deleteConfirm =>
      'Die Gewohnheit und ihr gesamter Verlauf werden gelöscht.';

  @override
  String get archive => 'Archivieren';

  @override
  String get unarchive => 'Wiederherstellen';

  @override
  String get archived => 'Archivierte Gewohnheiten';

  @override
  String get archivedEmpty => 'Keine archivierten Gewohnheiten.';

  @override
  String get details => 'Details';

  @override
  String get habitsSection => 'Gewohnheiten';

  @override
  String get reorderHabits => 'Gewohnheiten sortieren';

  @override
  String get reorderHint =>
      'Zieh am Griff, um die Reihenfolge auf dem Heute-Bildschirm zu ändern.';

  @override
  String get limitTitle => 'Du hast das Gratis-Limit erreicht';

  @override
  String limitBody(int limit) {
    return 'Die Gratis-Version umfasst $limit aktive Gewohnheiten. Hol dir Premium für unbegrenzt viele oder sieh dir eine kurze Werbung an, um einen weiteren Platz freizuschalten.';
  }

  @override
  String get limitPremium => 'Unbegrenzt nutzen';

  @override
  String get limitWatchAd => 'Werbung ansehen: +1 Platz';

  @override
  String get slotUnlocked => 'Neuer Platz freigeschaltet!';

  @override
  String get currentStreak => 'Aktuelle Serie';

  @override
  String get bestStreak => 'Beste Serie';

  @override
  String get successRate => 'Erfolg (30 Tage)';

  @override
  String get totalDone => 'Insgesamt erledigt';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get history => 'Verlauf';

  @override
  String get bestDays => 'Deine stärksten Tage';

  @override
  String get less => 'Weniger';

  @override
  String get more => 'Mehr';

  @override
  String get statsTitle => 'Statistiken';

  @override
  String get lastSevenDays => 'Letzte 7 Tage';

  @override
  String get consistency => 'Am beständigsten';

  @override
  String get statToday => 'Heute';

  @override
  String get statWeek => 'Diese Woche';

  @override
  String get statLongest => 'Längste Serie';

  @override
  String get statTotal => 'Erledigt';

  @override
  String get trendTitle => '30-Tage-Trend';

  @override
  String get unlockStats => 'Detaillierte Statistiken mit Premium freischalten';

  @override
  String milestone(int count) {
    return '🔥 $count Tage in Folge! Weiter so!';
  }

  @override
  String get dayComplete => 'Für heute alles erledigt! 🎉';

  @override
  String get undo => 'Rückgängig';

  @override
  String get progressReset => 'Fortschritt zurückgesetzt';

  @override
  String get reminderBody =>
      'Zeit für deine Gewohnheit. Halte deine Serie am Leben!';

  @override
  String get eveningTitle => 'Lass deine Serie nicht reißen 🔥';

  @override
  String eveningBodyToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Heute warten noch $count Gewohnheiten auf dich.',
      one: 'Heute wartet noch 1 Gewohnheit auf dich.',
    );
    return '$_temp0';
  }

  @override
  String get eveningBodyGeneric =>
      'Nimm dir kurz Zeit für deine heutigen Gewohnheiten.';

  @override
  String get eveningReminder => 'Abend-Erinnerung';

  @override
  String get eveningReminderSub =>
      'Ein Stups, wenn noch Gewohnheiten offen sind';

  @override
  String get onboarding1Title => 'Gewohnheiten, die bleiben';

  @override
  String get onboarding1Body =>
      'Hake tägliche Gewohnheiten in Sekunden ab und sieh zu, wie deine Serien wachsen.';

  @override
  String get onboarding2Title => 'Verpasse keinen Tag';

  @override
  String get onboarding2Body =>
      'Smarte Erinnerungen melden sich zur richtigen Zeit – und nur, wenn es darauf ankommt.';

  @override
  String get onboarding3Title => 'Sieh, wie weit du gekommen bist';

  @override
  String get onboarding3Body =>
      'Schöne Statistiken und Heatmaps machen aus Fortschritt Motivation.';

  @override
  String get paywallF1 => 'Unbegrenzt viele Gewohnheiten';

  @override
  String get paywallF2 => 'Nie wieder Werbung';

  @override
  String get paywallF3 => 'Detaillierte Statistiken & Trends';

  @override
  String get paywallF4 => 'Alle Farben freigeschaltet';

  @override
  String get tplWater => 'Wasser trinken';

  @override
  String get tplRead => '10 Seiten lesen';

  @override
  String get tplWalk => '30 Minuten spazieren';

  @override
  String get tplMeditate => 'Meditieren';

  @override
  String get tplWakeUp => 'Früh aufstehen';

  @override
  String get tplStretch => 'Dehnen';

  @override
  String get tplJournal => 'Tagebuch schreiben';

  @override
  String get tplNoPhone => 'Kein Handy vor dem Schlafen';

  @override
  String get tplVitamins => 'Vitamine nehmen';

  @override
  String get tplLanguage => 'Eine Sprache üben';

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
  String get discardHabitTitle => 'Diese Gewohnheit verwerfen?';

  @override
  String get discardChangesTitle => 'Änderungen verwerfen?';

  @override
  String get discardBody => 'Deine Eingaben werden nicht gespeichert.';

  @override
  String get discard => 'Verwerfen';

  @override
  String get keepEditing => 'Weiter bearbeiten';

  @override
  String get habitDeleted => 'Gewohnheit gelöscht';

  @override
  String get habitArchived => 'Gewohnheit archiviert';

  @override
  String get backToToday => 'Zurück zu heute';
}
