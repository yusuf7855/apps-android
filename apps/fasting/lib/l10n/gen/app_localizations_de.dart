// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Window';

  @override
  String get navTimer => 'Timer';

  @override
  String get navHistory => 'Verlauf';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String get titleFasting => 'Du fastest';

  @override
  String get titleEating => 'Essensfenster';

  @override
  String get titleReady => 'Bereit zum Fasten?';

  @override
  String get changePlan => 'Plan ändern';

  @override
  String get elapsed => 'Vergangen';

  @override
  String get eatingWindow => 'Essensfenster';

  @override
  String get yourPlan => 'Dein Plan';

  @override
  String get timeToFast => 'Zeit zu fasten';

  @override
  String get readyWhenYouAre => 'Starte, wann immer du bereit bist';

  @override
  String nextFastAt(String time) {
    return 'Nächstes Fasten um $time';
  }

  @override
  String percentOfGoal(String percent) {
    return '$percent des Ziels';
  }

  @override
  String get goalReached => 'Ziel erreicht! 🎉';

  @override
  String get started => 'Start';

  @override
  String get goal => 'Ziel';

  @override
  String get left => 'Übrig';

  @override
  String get extra => 'Extra';

  @override
  String get plan => 'Plan';

  @override
  String get eating => 'Essen';

  @override
  String get streak => 'Serie';

  @override
  String get startFast => 'Fasten starten';

  @override
  String get endFast => 'Fasten beenden';

  @override
  String get editStart => 'Startzeit bearbeiten';

  @override
  String fastStartedToast(String time) {
    return 'Fasten gestartet. Ziel um $time';
  }

  @override
  String fastCompleteToast(String duration) {
    return 'Fasten geschafft: $duration. Gut gemacht! 🎉';
  }

  @override
  String fastEndedToast(String duration) {
    return 'Fasten nach $duration beendet';
  }

  @override
  String goalReachedToast(String goal) {
    return 'Du hast dein Ziel von $goal erreicht! 🎉';
  }

  @override
  String get endEarlyTitle => 'Fasten vorzeitig beenden?';

  @override
  String endEarlyBody(String elapsed, String goal) {
    return 'Du hast $elapsed von $goal gefastet. Es wird als nicht geschafft gespeichert.';
  }

  @override
  String get stagesTitle => 'Fastenphasen';

  @override
  String stageRange(int from, int to) {
    return '$from–$to Std.';
  }

  @override
  String stageFrom(int from) {
    return 'ab $from Std.';
  }

  @override
  String get stageNow => 'Jetzt';

  @override
  String get stageDigestingTitle => 'Verdauung';

  @override
  String get stageDigestingBody =>
      'Dein Körper ist noch mit deiner letzten Mahlzeit beschäftigt.';

  @override
  String get stageSettlingTitle => 'Eingewöhnung';

  @override
  String get stageSettlingBody =>
      'Die Verdauung kommt zur Ruhe. Hunger kann in Wellen kommen; Wasser, Tee oder schwarzer Kaffee können helfen.';

  @override
  String get stageFastingTitle => 'Fasten';

  @override
  String get stageFastingBody =>
      'Viele merken, dass der Hunger jetzt nachlässt. Trink weiter Wasser.';

  @override
  String get stageDeepTitle => 'Tiefes Fasten';

  @override
  String get stageDeepBody =>
      'Du hast die klassische 16-Stunden-Marke überschritten. Hör auf deinen Körper.';

  @override
  String get stageExtendedTitle => 'Langes Fasten';

  @override
  String get stageExtendedBody =>
      'Lange Fastenzeiten sind nicht für alle geeignet. Hör auf, wenn du dich unwohl fühlst.';

  @override
  String get disclaimer =>
      'Nur zur Information, keine medizinische Beratung. Sprich vor dem Fasten mit deiner Ärztin oder deinem Arzt, wenn du schwanger bist oder stillst, Diabetes oder eine andere Erkrankung hast, Medikamente nimmst oder schon einmal eine Essstörung hattest.';

  @override
  String get choosePlan => 'Wähle deinen Plan';

  @override
  String get planGentle => 'Sanfter Einstieg';

  @override
  String get planEasy => 'Leicht';

  @override
  String get planPopular => 'Am beliebtesten';

  @override
  String get planIntermediate => 'Fortgeschritten';

  @override
  String get planAdvanced => 'Profi';

  @override
  String get planOmad => 'Eine Mahlzeit am Tag';

  @override
  String get planCustom => 'Eigener Plan';

  @override
  String get planCustomDesc => 'Deine eigenen Stunden';

  @override
  String get customPlanTitle => 'Eigener Plan';

  @override
  String get usePlan => 'Diesen Plan nutzen';

  @override
  String planChangedToast(String plan) {
    return 'Plan auf $plan geändert';
  }

  @override
  String fastHoursLabel(int hours) {
    return '$hours Std. fasten';
  }

  @override
  String eatHoursLabel(int hours) {
    return '$hours Std. essen';
  }

  @override
  String get editStartTitle => 'Startzeit bearbeiten';

  @override
  String get editFastTitle => 'Fasten bearbeiten';

  @override
  String get start => 'Start';

  @override
  String get end => 'Ende';

  @override
  String durationOfGoal(String duration, String goal) {
    return '$duration von $goal';
  }

  @override
  String get completed => 'Geschafft';

  @override
  String get notCompleted => 'Nicht geschafft';

  @override
  String get errorEndBeforeStart => 'Das Ende muss nach dem Start liegen.';

  @override
  String get errorFuture => 'Zeiten dürfen nicht in der Zukunft liegen.';

  @override
  String get errorOverlap => 'Überschneidet sich mit einem anderen Fasten.';

  @override
  String get deleteFast => 'Fasten löschen';

  @override
  String get discardFast => 'Dieses Fasten verwerfen';

  @override
  String get deleteFastTitle => 'Dieses Fasten löschen?';

  @override
  String get deleteFastBody => 'Es wird aus deinem Verlauf entfernt.';

  @override
  String get discardFastBody =>
      'Der Timer stoppt und dieses Fasten wird nicht gespeichert.';

  @override
  String get fastDeleted => 'Fasten gelöscht';

  @override
  String get fastUpdated => 'Fasten aktualisiert';

  @override
  String get undo => 'Rückgängig';

  @override
  String get historyTitle => 'Verlauf';

  @override
  String get rangeWeek => '7 Tage';

  @override
  String get rangeMonth => '30 Tage';

  @override
  String get rangeQuarter => '90 Tage';

  @override
  String get rangeAll => 'Gesamt';

  @override
  String get statStreak => 'Aktuelle Serie';

  @override
  String get statLongest => 'Längstes Fasten';

  @override
  String get statAverage => 'Ø Fastendauer';

  @override
  String get statSuccess => 'Ziele erreicht';

  @override
  String get lastSevenDays => 'Letzte 7 Tage';

  @override
  String get lastThirtyDays => 'Letzte 30 Tage';

  @override
  String get fastsTitle => 'Deine Fastenzeiten';

  @override
  String get emptyHistoryTitle => 'Noch kein Fasten';

  @override
  String get emptyHistoryBody =>
      'Beende dein erstes Fasten, dann erscheint es hier.';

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
  String hoursValue(String hours) {
    return '$hours Std.';
  }

  @override
  String get fastingSection => 'Fasten';

  @override
  String get notifyComplete => 'Hinweis bei Zielerreichung';

  @override
  String get notifyCompleteSub => 'Wenn du dein Ziel erreichst';

  @override
  String get notifyHalfway => 'Halbzeit-Motivation';

  @override
  String get notifyHalfwaySub => 'Ein kleiner Schub in der Mitte des Fastens';

  @override
  String get notifyStart => 'Erinnerung ans Fasten';

  @override
  String get notifyStartSub => 'Wenn dein Essensfenster endet';

  @override
  String get notifCompleteTitle => 'Fasten geschafft 🎉';

  @override
  String notifCompleteBody(String goal) {
    return 'Du hast dein Ziel von $goal erreicht. Beende dein Fasten, wann immer du bereit bist.';
  }

  @override
  String get notifHalfwayTitle => 'Halbzeit 💪';

  @override
  String notifHalfwayBody(String done, String left) {
    return '$done geschafft, noch $left. Du schaffst das.';
  }

  @override
  String get notifStartTitle => 'Zeit, mit dem Fasten zu beginnen';

  @override
  String notifStartBody(String plan) {
    return 'Dein $plan-Essensfenster ist vorbei. Tippe, um den Timer zu starten.';
  }

  @override
  String get onboarding1Title => 'Fasten ganz einfach';

  @override
  String get onboarding1Body =>
      'Starte dein Fasten mit einem Tipp und sieh zu, wie sich dein Fortschrittsring füllt.';

  @override
  String get onboarding2Title => 'Finde dein Fenster';

  @override
  String get onboarding2Body =>
      '13:11, 16:8, 18:6 oder eine Mahlzeit am Tag. Wechsle den Plan jederzeit.';

  @override
  String get onboarding3Title => 'Sanfte Erinnerungen';

  @override
  String get onboarding3Body =>
      'Wir sagen dir Bescheid, wenn dein Fasten geschafft ist. Deine Daten bleiben auf deinem Gerät.';

  @override
  String get paywallF1 => 'Alle Pläne: 18:6, 20:4 und OMAD';

  @override
  String get paywallF2 => 'Eigene Fastenzeiten';

  @override
  String get paywallF3 => 'Vollständiger Verlauf und Statistiken';

  @override
  String get paywallF4 => 'Keine Werbung';

  @override
  String get reminderBlocked => 'Mitteilungen sind für diese App blockiert';

  @override
  String get reminderNeedsPermission =>
      'Fasten-Hinweise brauchen Mitteilungen. Erlaube sie, wenn dein Handy fragt.';

  @override
  String get notificationsOffTitle => 'Mitteilungen sind aus';

  @override
  String notificationsOffAndroid(String app) {
    return 'Dein Handy fragt nicht mehr. Für Fasten-Hinweise erlaube Mitteilungen unter Einstellungen › Apps › $app › Benachrichtigungen.';
  }

  @override
  String notificationsOffIos(String app) {
    return 'Dein Handy fragt nicht mehr. Für Fasten-Hinweise erlaube Mitteilungen unter Einstellungen › $app › Mitteilungen.';
  }

  @override
  String fastStartedNoAlerts(String time) {
    return 'Fasten gestartet. Mitteilungen sind aus, also kein Hinweis um $time.';
  }
}
