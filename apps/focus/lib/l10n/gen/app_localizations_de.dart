// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Tempo';

  @override
  String get navTimer => 'Timer';

  @override
  String get navHistory => 'Verlauf';

  @override
  String get navStats => 'Statistik';

  @override
  String get navSettings => 'Optionen';

  @override
  String get phaseFocus => 'Fokus';

  @override
  String get phaseShortBreak => 'Kurze Pause';

  @override
  String get phaseLongBreak => 'Lange Pause';

  @override
  String get titleReady => 'Bereit für Fokus?';

  @override
  String get titleFocusing => 'Voll im Flow';

  @override
  String get titleOnBreak => 'Pausenzeit';

  @override
  String get titleBreakNext => 'Zeit für eine Pause';

  @override
  String get titlePaused => 'Pausiert';

  @override
  String get startFocus => 'Fokus starten';

  @override
  String get startBreak => 'Pause starten';

  @override
  String get pause => 'Pausieren';

  @override
  String get resume => 'Fortsetzen';

  @override
  String get skip => 'Überspringen';

  @override
  String get stop => 'Beenden';

  @override
  String get skipBreak => 'Pause überspringen';

  @override
  String get pausedLabel => 'Pausiert';

  @override
  String endsAt(String time) {
    return 'Endet um $time';
  }

  @override
  String sessionOfSet(int number, int total) {
    return 'Sitzung $number von $total';
  }

  @override
  String setProgress(int done, int total) {
    return '$done von $total geschafft';
  }

  @override
  String get setDone => 'Runde geschafft 🎉';

  @override
  String get shortBreakHint => 'Steh auf, streck dich, schau aus dem Fenster.';

  @override
  String get longBreakHint => 'Runde geschafft. Gönn dir eine echte Pause.';

  @override
  String get stopTitle => 'Sitzung beenden?';

  @override
  String get skipTitle => 'Zur Pause springen?';

  @override
  String endEarlyBody(String time) {
    return 'Deine $time Fokus werden als vorzeitig beendet gespeichert.';
  }

  @override
  String get endEarlyNothingBody =>
      'Noch keine Minute um, daher wird nichts gespeichert.';

  @override
  String savedPartial(String time) {
    return '$time Fokus gespeichert';
  }

  @override
  String get focusDoneToast => 'Sitzung geschafft ✓ Zeit für eine Pause.';

  @override
  String focusDoneBreakToast(int minutes) {
    return 'Sitzung geschafft ✓ Deine $minutes-Minuten-Pause läuft.';
  }

  @override
  String get breakOverToast => 'Pause vorbei. Bereit für die nächste?';

  @override
  String get backToFocusToast => 'Zurück in den Fokus 💪';

  @override
  String get goalReachedToast => 'Tagesziel erreicht! 🎉';

  @override
  String get awayTitle => 'Während du weg warst';

  @override
  String awayFocusDone(String time, String length) {
    return 'Fokussitzung beendet um $time ($length)';
  }

  @override
  String awayBreakDone(String phase, String time) {
    return '$phase vorbei um $time';
  }

  @override
  String get today => 'Heute';

  @override
  String get yesterday => 'Gestern';

  @override
  String goalProgress(int done, int goal) {
    String _temp0 = intl.Intl.pluralLogic(
      goal,
      locale: localeName,
      other: '$done von $goal Sitzungen',
      one: '$done von 1 Sitzung',
    );
    return '$_temp0';
  }

  @override
  String toGoal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count bis zum Tagesziel',
      one: 'Noch 1 bis zum Tagesziel',
    );
    return '$_temp0';
  }

  @override
  String get goalReachedLine => 'Tagesziel erreicht 🎉';

  @override
  String get focused => 'Fokus';

  @override
  String focusedTime(String time) {
    return '$time Fokus';
  }

  @override
  String get streakTooltip => 'Tage in Folge mit erreichtem Ziel';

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
  String sessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sitzungen',
      one: '1 Sitzung',
      zero: 'Keine Sitzungen',
    );
    return '$_temp0';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes Min.';
  }

  @override
  String hoursShort(int hours) {
    return '$hours Std.';
  }

  @override
  String durationHm(int hours, int minutes) {
    return '$hours Std. $minutes Min.';
  }

  @override
  String get whatAreYouWorkingOn => 'Woran arbeitest du?';

  @override
  String get noLabel => 'Ohne Label';

  @override
  String get addLabel => 'Label hinzufügen';

  @override
  String get labelWork => 'Arbeit';

  @override
  String get labelStudy => 'Lernen';

  @override
  String get labelReading => 'Lesen';

  @override
  String get labelWriting => 'Schreiben';

  @override
  String get labelCode => 'Code';

  @override
  String get labelCreative => 'Kreativ';

  @override
  String get newLabel => 'Neu';

  @override
  String get newLabelTitle => 'Neues Label';

  @override
  String get labelNameHint => 'z. B. Abschlussarbeit, Spanisch, Gitarre';

  @override
  String get createLabel => 'Label erstellen';

  @override
  String labelCreated(String name) {
    return 'Label „$name“ hinzugefügt';
  }

  @override
  String get manageLabels => 'Labels';

  @override
  String labelsSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vorgegebene + $count eigene',
      one: 'Vorgegebene + 1 eigenes',
      zero: 'Vorgegebene Labels, füg eigene hinzu',
    );
    return '$_temp0';
  }

  @override
  String get yourLabels => 'Deine Labels';

  @override
  String get builtInLabels => 'Vorgegeben';

  @override
  String get noCustomLabels => 'Du hast noch keine hinzugefügt.';

  @override
  String freeLabelsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count eigene Labels kostenlos',
      one: 'Noch 1 eigenes Label kostenlos',
      zero: 'Keine kostenlosen eigenen Labels mehr. Mit Premium unbegrenzt.',
    );
    return '$_temp0';
  }

  @override
  String deleteLabelTitle(String name) {
    return '„$name“ löschen?';
  }

  @override
  String get deleteLabelBody =>
      'Die Sitzungen behalten ihre Zeit und erscheinen ohne Label.';

  @override
  String get labelDeleted => 'Label gelöscht';

  @override
  String get undo => 'Rückgängig';

  @override
  String get historyTitle => 'Verlauf';

  @override
  String get addSession => 'Sitzung hinzufügen';

  @override
  String get emptyHistoryTitle => 'Noch keine Sitzungen';

  @override
  String get emptyHistoryBody =>
      'Abgeschlossene Fokussitzungen erscheinen hier. Ohne Handy fokussiert? Trag es von Hand ein.';

  @override
  String get partial => 'Vorzeitig beendet';

  @override
  String get manualTag => 'Nachgetragen';

  @override
  String get editSessionTitle => 'Sitzung bearbeiten';

  @override
  String get newSessionTitle => 'Sitzung hinzufügen';

  @override
  String get newSessionHint => 'Ohne Handy fokussiert? Hier nachtragen.';

  @override
  String get startedAt => 'Begonnen um';

  @override
  String get lengthLabel => 'Dauer';

  @override
  String get less => 'Weniger';

  @override
  String get more => 'Mehr';

  @override
  String get previousDay => 'Vorheriger Tag';

  @override
  String get nextDay => 'Nächster Tag';

  @override
  String get sessionUpdated => 'Sitzung aktualisiert';

  @override
  String get sessionAdded => 'Sitzung hinzugefügt';

  @override
  String get sessionDeleted => 'Sitzung gelöscht';

  @override
  String get deleteSession => 'Sitzung löschen';

  @override
  String get deleteSessionTitle => 'Diese Sitzung löschen?';

  @override
  String get deleteSessionBody =>
      'Ihre Fokuszeit wird aus deiner Statistik entfernt.';

  @override
  String get errorFuture => 'Das liegt in der Zukunft.';

  @override
  String errorTooShort(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Eine Sitzung dauert mindestens $minutes Minuten.',
      one: 'Eine Sitzung dauert mindestens 1 Minute.',
    );
    return '$_temp0';
  }

  @override
  String errorTooLong(int hours) {
    return 'Eine Sitzung dauert höchstens $hours Stunden.';
  }

  @override
  String get errorOverlap =>
      'Das überschneidet sich mit einer anderen Sitzung.';

  @override
  String get statsTitle => 'Statistik';

  @override
  String get rangeWeek => '7 Tage';

  @override
  String get rangeMonth => '30 Tage';

  @override
  String get rangeQuarter => '90 Tage';

  @override
  String get statToday => 'Fokus heute';

  @override
  String get statTodaySessions => 'Sitzungen heute';

  @override
  String get statStreak => 'Ziel-Serie';

  @override
  String get statGoalDays => 'Tage mit Ziel';

  @override
  String get statTotal => 'Fokus gesamt';

  @override
  String get statAverage => 'Tagesschnitt';

  @override
  String get chartSessions => 'Sitzungen pro Tag';

  @override
  String chartLegend(int goal) {
    return 'Gestrichelte Linie: dein Ziel von $goal pro Tag';
  }

  @override
  String chartLegendWeekly(int goal) {
    return 'Wochenschnitt · gestrichelte Linie: dein Ziel von $goal pro Tag';
  }

  @override
  String get byLabelTitle => 'Fokus nach Label';

  @override
  String get byLabelEmpty => 'In diesem Zeitraum noch kein Fokus.';

  @override
  String get bestHoursTitle => 'Deine besten Stunden';

  @override
  String bestHoursLine(String from, String to) {
    return 'Am meisten fokussierst du zwischen $from und $to.';
  }

  @override
  String get bestHoursEmpty =>
      'Schließ ein paar Sitzungen ab, um deine besten Stunden zu sehen.';

  @override
  String get bestHoursLockedTitle => 'Finde deine besten Stunden';

  @override
  String get bestHoursLockedBody =>
      'Sieh, wann am Tag du am meisten fokussierst, über die letzten 90 Tage.';

  @override
  String get unlock => 'Freischalten';

  @override
  String get emptyStatsTitle => 'Noch keine Statistik';

  @override
  String get emptyStatsBody =>
      'Schließ deine erste Fokussitzung ab, um deine Woche zu sehen.';

  @override
  String get timerSection => 'Timer';

  @override
  String get durations => 'Sitzungslängen';

  @override
  String get durationsSub => 'Fokus · kurze Pause · lange Pause (Min.)';

  @override
  String longBreakNote(int count) {
    return 'Nach je $count Fokussitzungen kommt eine lange Pause.';
  }

  @override
  String get resetDurations => 'Zurück auf 25 / 5 / 15';

  @override
  String get dailyGoal => 'Tagesziel';

  @override
  String get dailyGoalSub => 'Fokussitzungen pro Tag';

  @override
  String get goalHint =>
      'Vier Sitzungen sind ein solider Vormittag voller konzentrierter Arbeit.';

  @override
  String goalAbout(String time) {
    return 'Etwa $time Fokus';
  }

  @override
  String get autoStartBreaks => 'Pausen automatisch starten';

  @override
  String get autoStartBreaksSub =>
      'Die Pause beginnt, sobald eine Sitzung endet.';

  @override
  String get autoStartFocus => 'Fokus automatisch starten';

  @override
  String get autoStartFocusSub =>
      'Die nächste Sitzung beginnt nach der Pause, solange die App offen ist.';

  @override
  String get alerts => 'Sitzungs-Hinweise';

  @override
  String get alertsSub =>
      'Eine Mitteilung, wenn eine Sitzung oder Pause endet, auch bei geschlossener App.';

  @override
  String get alertsBlocked => 'Mitteilungen sind für diese App aus';

  @override
  String get alertsNeedPermission =>
      'Sitzungs-Hinweise brauchen Mitteilungen. Erlaube sie, wenn dein Handy fragt.';

  @override
  String get notificationsOffTitle => 'Mitteilungen sind aus';

  @override
  String notificationsOffAndroid(String app) {
    return 'Dein Handy fragt nicht mehr. Für Sitzungs-Hinweise erlaube Mitteilungen unter Einstellungen › Apps › $app › Benachrichtigungen.';
  }

  @override
  String notificationsOffIos(String app) {
    return 'Dein Handy fragt nicht mehr. Für Sitzungs-Hinweise erlaube Mitteilungen unter Einstellungen › $app › Mitteilungen.';
  }

  @override
  String get silentSessionHint =>
      'Mitteilungen sind aus: kein Hinweis, wenn die Zeit um ist.';

  @override
  String get allowNotifications => 'Erlauben';

  @override
  String get alertFocusDoneTitle => 'Fokussitzung geschafft ✓';

  @override
  String get alertGoalTitle => 'Tagesziel erreicht! 🎉';

  @override
  String alertProgress(int done, int goal) {
    return '$done von $goal heute.';
  }

  @override
  String alertSessionsToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sitzungen heute.',
      one: '1 Sitzung heute.',
    );
    return '$_temp0';
  }

  @override
  String alertBreakStarted(int minutes) {
    return 'Deine $minutes-Minuten-Pause hat begonnen.';
  }

  @override
  String alertBreakNext(int minutes) {
    return 'Zeit für $minutes Minuten Pause.';
  }

  @override
  String alertLongBreakStarted(int minutes) {
    return 'Runde geschafft: genieß $minutes Minuten Pause.';
  }

  @override
  String alertLongBreakNext(int minutes) {
    return 'Runde geschafft: Zeit für $minutes Minuten Pause.';
  }

  @override
  String get alertBreakDoneTitle => 'Pause vorbei';

  @override
  String get alertBreakDoneBody => 'Bereit für die nächste Fokussitzung?';

  @override
  String get onboarding1Title => 'Fokus in kurzen Sprints';

  @override
  String get onboarding1Body =>
      '25 Minuten Fokus, dann eine kurze Pause. Einfach, und es wirkt.';

  @override
  String get onboarding2Title => 'Sieh, wohin deine Zeit geht';

  @override
  String get onboarding2Body =>
      'Gib Sitzungen ein Label, setz dir ein Tagesziel und halte deine Serie.';

  @override
  String get onboarding3Title => 'Wir sagen dir Bescheid';

  @override
  String get onboarding3Body =>
      'Ein sanfter Hinweis, wenn eine Sitzung oder Pause endet, auch bei geschlossener App.';

  @override
  String get paywallF1 => 'Eigene Fokus- und Pausenlängen';

  @override
  String get paywallF2 => 'Unbegrenzt eigene Labels';

  @override
  String get paywallF3 => '30- und 90-Tage-Statistik + deine besten Stunden';

  @override
  String get paywallF4 => 'Keine Werbung';
}
