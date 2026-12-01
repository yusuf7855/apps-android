// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Drift';

  @override
  String get navTonight => 'Heute Nacht';

  @override
  String get navHistory => 'Verlauf';

  @override
  String get navInsights => 'Einblicke';

  @override
  String get navSettings => 'Optionen';

  @override
  String get greetingMorning => 'Guten Morgen';

  @override
  String get greetingAfternoon => 'Guten Tag';

  @override
  String get greetingEvening => 'Guten Abend';

  @override
  String get greetingNight => 'Hallo, Nachteule';

  @override
  String get titleAsleep => 'Schlaf gut';

  @override
  String hoursShort(int hours) {
    return '$hours Std.';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes Min.';
  }

  @override
  String durationHm(int hours, int minutes) {
    return '$hours Std. $minutes Min.';
  }

  @override
  String hoursValue(String value) {
    return '$value Std.';
  }

  @override
  String nights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Nächte',
      one: '1 Nacht',
    );
    return '$_temp0';
  }

  @override
  String get qualityTerrible => 'Furchtbar';

  @override
  String get qualityPoor => 'Schlecht';

  @override
  String get qualityOkay => 'Okay';

  @override
  String get qualityGood => 'Gut';

  @override
  String get qualityGreat => 'Super';

  @override
  String get tagCaffeine => 'Spätes Koffein';

  @override
  String get tagScreen => 'Handy im Bett';

  @override
  String get tagExercise => 'Sport';

  @override
  String get tagAlcohol => 'Alkohol';

  @override
  String get tagStress => 'Stress';

  @override
  String get tagNap => 'Mittagsschlaf';

  @override
  String get tagNoise => 'Lärm';

  @override
  String get targetBedtime => 'Ziel-Schlafenszeit';

  @override
  String get targetWake => 'Ziel-Aufstehzeit';

  @override
  String bedtimeIn(String duration) {
    return 'Schlafenszeit in $duration';
  }

  @override
  String get bedtimeNow => 'Zeit fürs Bett 🌙';

  @override
  String get pastBedtime => 'Schlafenszeit vorbei. Zeit zum Runterkommen 🌙';

  @override
  String get goingToBed => 'Schlafen gehen';

  @override
  String get logPastNight => 'Vergangene Nacht eintragen';

  @override
  String get sleepWellToast =>
      'Schlaf gut 🌙 Tippe morgen früh auf „Aufgewacht“.';

  @override
  String asleepSince(String time) {
    return 'Schläfst seit $time';
  }

  @override
  String percentOfGoal(String percent) {
    return '$percent deines Ziels';
  }

  @override
  String get wentToBed => 'Ins Bett';

  @override
  String get goalWakeUp => 'Ziel erreicht um';

  @override
  String get wokeUp => 'Aufgewacht';

  @override
  String get tooShortTitle => 'Das ging schnell';

  @override
  String tooShortBody(int minutes) {
    return 'Weniger als $minutes Minuten seit dem Zubettgehen. Diese Nacht verwerfen?';
  }

  @override
  String get forgotWakeTitle => 'Wann bist du aufgewacht?';

  @override
  String get goodMorning => 'Guten Morgen! Du hast geschlafen';

  @override
  String get goalReached => 'Ziel erreicht';

  @override
  String underGoal(String duration) {
    return '$duration unter deinem Ziel';
  }

  @override
  String get howDidYouSleep => 'Wie hast du geschlafen?';

  @override
  String get tagsQuestion => 'Hat etwas mitgespielt?';

  @override
  String get tagsTitle => 'Tags';

  @override
  String get noteHint => 'Notiz hinzufügen…';

  @override
  String get notePrivate =>
      'Privat: dein Schlaftagebuch bleibt auf diesem Gerät';

  @override
  String get done => 'Fertig';

  @override
  String goalStreakToast(int nights) {
    return '$nights Nächte in Folge im Ziel! 🎉';
  }

  @override
  String get lastNight => 'Letzte Nacht';

  @override
  String get thisWeek => 'Diese Woche';

  @override
  String goalLine(String duration) {
    return 'Dein Ziel: $duration pro Nacht';
  }

  @override
  String get logLastNight => 'Letzte Nacht eintragen';

  @override
  String get logLastNightBody =>
      'Vergessen zu tippen? In ein paar Sekunden nachgetragen.';

  @override
  String get streakTooltip => 'Nächte in Folge eingetragen';

  @override
  String get newNightTitle => 'Nacht eintragen';

  @override
  String get editNightTitle => 'Nacht bearbeiten';

  @override
  String get editBedtimeTitle => 'Wann bist du ins Bett gegangen?';

  @override
  String get wokeUpOn => 'Aufgewacht am';

  @override
  String get previousDay => 'Vorheriger Tag';

  @override
  String get nextDay => 'Nächster Tag';

  @override
  String get bedtime => 'Bett';

  @override
  String get wakeUp => 'Auf';

  @override
  String asleepFor(String duration) {
    return '$duration geschlafen';
  }

  @override
  String get errorFuture => 'Nächte können nicht in der Zukunft liegen.';

  @override
  String errorTooShort(int minutes) {
    return 'Eine Nacht braucht mindestens $minutes Minuten.';
  }

  @override
  String errorTooLong(int hours) {
    return 'Das sind mehr als $hours Stunden. Prüfe die Zeiten.';
  }

  @override
  String get errorOverlap => 'Das überschneidet sich mit einer anderen Nacht.';

  @override
  String get deleteNight => 'Nacht löschen';

  @override
  String get discardChangesTitle => 'Änderungen verwerfen?';

  @override
  String get discardBody => 'Deine Eingaben werden nicht gespeichert.';

  @override
  String get discard => 'Verwerfen';

  @override
  String get keepEditing => 'Weiter bearbeiten';

  @override
  String get discardNewNightTitle => 'Diese Nacht verwerfen?';

  @override
  String get deleteNightTitle => 'Diese Nacht löschen?';

  @override
  String get deleteNightBody =>
      'Zeiten, Bewertung, Tags und Notiz werden entfernt.';

  @override
  String get discardNight => 'Nacht verwerfen';

  @override
  String get nightSaved => 'Nacht gespeichert';

  @override
  String get nightUpdated => 'Nacht aktualisiert';

  @override
  String get nightDeleted => 'Nacht gelöscht';

  @override
  String get nightDiscarded => 'Nacht verworfen';

  @override
  String get undo => 'Rückgängig';

  @override
  String get historyTitle => 'Verlauf';

  @override
  String get logNight => 'Nacht eintragen';

  @override
  String get nightsTitle => 'Nächte';

  @override
  String weekSummary(String average, int met, int days) {
    return 'Schnitt $average · Ziel $met von $days erreicht';
  }

  @override
  String get emptyHistoryTitle => 'Noch keine Nächte';

  @override
  String get emptyHistoryBody =>
      'Tippe heute Abend auf „Schlafen gehen“ oder trage eine vergangene Nacht ein.';

  @override
  String get insightsTitle => 'Einblicke';

  @override
  String get rangeWeek => '7 Tage';

  @override
  String get rangeMonth => '30 Tage';

  @override
  String get rangeQuarter => '90 Tage';

  @override
  String get statAverage => 'Ø Schlaf';

  @override
  String get statQuality => 'Ø Qualität';

  @override
  String get statConsistency => 'Regelmäßigkeit';

  @override
  String get statDebt => 'Schlafschuld';

  @override
  String get statStreak => 'In Folge eingetragen';

  @override
  String get statGoalMet => 'Nächte im Ziel';

  @override
  String plusMinusMinutes(int minutes) {
    return '± $minutes Min.';
  }

  @override
  String get durationTitle => 'Schlaf pro Nacht';

  @override
  String get windowTitle => 'Zubettgehen & Aufstehen';

  @override
  String usuallyBedWake(String bedtime, String wake) {
    return 'Meist $bedtime → $wake';
  }

  @override
  String get affectsTitle => 'Was deinen Schlaf beeinflusst';

  @override
  String affectsSubtitle(int days) {
    return 'Deine Nächte mit und ohne jeden Tag (letzte $days Tage)';
  }

  @override
  String get affectsEmpty =>
      'Versieh ein paar weitere Nächte mit Tags, um hier Muster zu sehen.';

  @override
  String get affectsWorse => 'Schlechtere Nächte mit';

  @override
  String get affectsBetter => 'Bessere Nächte mit';

  @override
  String get affectsLockedTitle => 'Sieh, was deinen Schlaf beeinflusst';

  @override
  String get affectsLockedBody =>
      'Finde heraus, welche Gewohnheiten zu deinen besten und schlechtesten Nächten gehören.';

  @override
  String qualityWithWithout(String withValue, String withoutValue) {
    return 'Qualität $withValue mit · $withoutValue ohne';
  }

  @override
  String durationWithWithout(String withValue, String withoutValue) {
    return '$withValue mit · $withoutValue ohne';
  }

  @override
  String get unlock => 'Freischalten';

  @override
  String get emptyInsightsTitle => 'Noch keine Nächte';

  @override
  String get emptyInsightsBody =>
      'Trag ein paar Nächte ein, dann erscheinen hier deine Muster.';

  @override
  String get disclaimer =>
      'Drift ist ein Schlaftagebuch, kein Medizinprodukt. Es stellt keine Diagnosen und behandelt nichts. Wenn du dir Sorgen um deinen Schlaf machst, sprich bitte mit einer Ärztin oder einem Arzt.';

  @override
  String get sleepSection => 'Schlaf';

  @override
  String get sleepGoal => 'Schlafziel';

  @override
  String get sleepGoalSub => 'Wie lange du jede Nacht schlafen möchtest';

  @override
  String get goalHint =>
      'Die meisten Erwachsenen fühlen sich mit 7–9 Stunden am besten.';

  @override
  String get less => 'Weniger';

  @override
  String get more => 'Mehr';

  @override
  String get bedtimeReminder => 'Schlafenszeit-Erinnerung';

  @override
  String bedtimeReminderSub(int minutes, String time) {
    return '$minutes Min. vor der Schlafenszeit ($time)';
  }

  @override
  String bedtimeReminderAtSub(String time) {
    return 'Zur Schlafenszeit ($time)';
  }

  @override
  String get reminderLead => 'Erinnern';

  @override
  String leadMinutes(int minutes) {
    return '$minutes Min.';
  }

  @override
  String get atBedtime => 'Zur Schlafenszeit';

  @override
  String leadBefore(int minutes) {
    return '$minutes Min. vorher';
  }

  @override
  String get morningNudge => 'Morgen-Erinnerung';

  @override
  String morningNudgeSub(String time) {
    return 'Um $time, falls die letzte Nacht fehlt';
  }

  @override
  String get reminderBlocked => 'Mitteilungen sind für diese App aus';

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
  String get notMedicalTitle => 'Kein Medizinprodukt';

  @override
  String get notMedicalBody =>
      'Drift ist ein Tagebuch. Wenn du dir Sorgen um deinen Schlaf machst, sprich bitte mit einer Ärztin oder einem Arzt.';

  @override
  String bedtimeTitle(int minutes) {
    return 'In $minutes Min. ist Schlafenszeit 🌙';
  }

  @override
  String get bedtimeNowTitle => 'Zeit fürs Bett 🌙';

  @override
  String bedtimeAt(String time) {
    return 'Licht aus um $time.';
  }

  @override
  String get bedtimeBody1 => 'Zeit zum Runterkommen – leg das Handy weg.';

  @override
  String get bedtimeBody2 => 'Licht dimmen und gemütlich machen.';

  @override
  String get bedtimeBody3 => 'Ein ruhiger Abend macht eine bessere Nacht.';

  @override
  String get morningTitle => 'Guten Morgen ☀️';

  @override
  String get morningBody1 =>
      'Wie hast du geschlafen? Trag die letzte Nacht in Sekunden ein.';

  @override
  String get morningBody2 =>
      'Tippe, um die letzte Nacht in dein Schlaftagebuch einzutragen.';

  @override
  String get onboarding1Title => 'Schlaf mit zwei Tipps erfassen';

  @override
  String get onboarding1Body =>
      'Abends „Schlafen gehen“, morgens „Aufgewacht“. Bewerte die Nacht und notiere, was mitgespielt hat.';

  @override
  String get onboarding2Title => 'Erkenne deine Muster';

  @override
  String get onboarding2Body =>
      'Wochengrafiken, dein Ziel, Regelmäßigkeit, Schlafschuld und was deine Nächte beeinflusst.';

  @override
  String get onboarding3Title => 'Sanfte Erinnerung vor dem Schlafen';

  @override
  String get onboarding3Body =>
      'Ein Hinweis zum Runterkommen vor dem Zubettgehen. Dein Schlaftagebuch bleibt auf deinem Gerät.';

  @override
  String get paywallF1 => 'Was deinen Schlaf beeinflusst';

  @override
  String get paywallF2 => 'Einblicke über 30 und 90 Tage';

  @override
  String get paywallF3 => 'Schlafenszeiten über Monate';

  @override
  String get paywallF4 => 'Keine Werbung';
}
