// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Hue';

  @override
  String get navToday => 'Heute';

  @override
  String get navCalendar => 'Kalender';

  @override
  String get navInsights => 'Einblicke';

  @override
  String get navSettings => 'Optionen';

  @override
  String get moodAwful => 'Furchtbar';

  @override
  String get moodBad => 'Schlecht';

  @override
  String get moodOkay => 'Okay';

  @override
  String get moodGood => 'Gut';

  @override
  String get moodGreat => 'Super';

  @override
  String get greetingMorning => 'Guten Morgen';

  @override
  String get greetingAfternoon => 'Guten Tag';

  @override
  String get greetingEvening => 'Guten Abend';

  @override
  String get greetingNight => 'Hallo, Nachteule';

  @override
  String get howAreYou => 'Wie fühlst du dich?';

  @override
  String get tapToCheckIn => 'Tippe auf ein Gesicht, um einzuchecken';

  @override
  String get reactionGreat => 'Wie schön! ✨';

  @override
  String get reactionGood => 'Schön zu hören 🙂';

  @override
  String get reactionOkay => 'Danke fürs Einchecken';

  @override
  String get reactionLow => 'Danke, dass du es teilst. Sei sanft zu dir 💛';

  @override
  String savedAt(String time) {
    return 'Gespeichert um $time';
  }

  @override
  String get whatsUp => 'Was hast du gemacht?';

  @override
  String get noteHint => 'Notiz hinzufügen…';

  @override
  String get notePrivate => 'Privat: Dein Tagebuch bleibt auf diesem Gerät';

  @override
  String get done => 'Fertig';

  @override
  String get thisWeek => 'Diese Woche';

  @override
  String get todayTitle => 'Heute';

  @override
  String averageValue(String value) {
    return 'Ø $value';
  }

  @override
  String get noEntriesToday => 'Deine heutigen Einträge erscheinen hier.';

  @override
  String get streakTooltip => 'Check-in-Serie';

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
  String milestoneToast(int days) {
    return '$days Tage in Folge eingecheckt! 🎉';
  }

  @override
  String milestoneGentle(int days) {
    return '$days Tage am Stück eingecheckt. Sei heute gut zu dir 💛';
  }

  @override
  String get entrySaved => 'Eintrag gespeichert';

  @override
  String get entryUpdated => 'Eintrag aktualisiert';

  @override
  String get entryDeleted => 'Eintrag gelöscht';

  @override
  String get undo => 'Rückgängig';

  @override
  String get newEntryTitle => 'Neuer Eintrag';

  @override
  String get editEntryTitle => 'Eintrag bearbeiten';

  @override
  String get time => 'Uhrzeit';

  @override
  String get errorFuture => 'Einträge können nicht in der Zukunft liegen.';

  @override
  String get tagsTitle => 'Aktivitäten';

  @override
  String get deleteEntry => 'Eintrag löschen';

  @override
  String get discardEntryTitle => 'Diesen Eintrag verwerfen?';

  @override
  String get discardChangesTitle => 'Änderungen verwerfen?';

  @override
  String get discardBody => 'Deine Eingaben werden nicht gespeichert.';

  @override
  String get discard => 'Verwerfen';

  @override
  String get keepEditing => 'Weiter bearbeiten';

  @override
  String get tagSleep => 'Gut geschlafen';

  @override
  String get tagExercise => 'Sport';

  @override
  String get tagNature => 'Natur';

  @override
  String get tagFriends => 'Freunde';

  @override
  String get tagFamily => 'Familie';

  @override
  String get tagLove => 'Liebe';

  @override
  String get tagWork => 'Arbeit';

  @override
  String get tagReading => 'Lesen';

  @override
  String get tagRest => 'Ausruhen';

  @override
  String get tagFood => 'Gutes Essen';

  @override
  String get tagMusic => 'Musik';

  @override
  String get tagCreative => 'Kreativ';

  @override
  String get tagSelfcare => 'Selbstfürsorge';

  @override
  String get tagUnwell => 'Unwohl';

  @override
  String get newTag => 'Neu';

  @override
  String get newTagTitle => 'Neue Aktivität';

  @override
  String get tagNameHint => 'Name, z. B. Yoga';

  @override
  String get createTag => 'Aktivität hinzufügen';

  @override
  String tagCreated(String name) {
    return '$name hinzugefügt';
  }

  @override
  String get manageTags => 'Aktivitäten';

  @override
  String get manageTagsSub =>
      'Vorgaben ausblenden, eigene hinzufügen oder entfernen';

  @override
  String get yourTags => 'Deine Aktivitäten';

  @override
  String get noCustomTags => 'Du hast noch keine hinzugefügt.';

  @override
  String get builtInTags => 'Vorgaben';

  @override
  String freeTagsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count eigene Aktivitäten kostenlos',
      one: 'Noch 1 eigene Aktivität kostenlos',
      zero:
          'Keine kostenlosen eigenen Aktivitäten mehr. Mit Premium unbegrenzt.',
    );
    return '$_temp0';
  }

  @override
  String deleteTagTitle(String name) {
    return '„$name“ löschen?';
  }

  @override
  String get deleteTagBody =>
      'Sie verschwindet aus deinen Einträgen. Stimmungen und Notizen bleiben.';

  @override
  String get tagDeleted => 'Aktivität gelöscht';

  @override
  String get calendarTitle => 'Kalender';

  @override
  String get viewMonth => 'Monat';

  @override
  String get viewYear => 'Jahr';

  @override
  String get previousMonth => 'Zurück';

  @override
  String get nextMonth => 'Weiter';

  @override
  String get monthEntriesTitle => 'Einträge in diesem Monat';

  @override
  String get noEntriesMonth => 'Keine Einträge in diesem Monat.';

  @override
  String get monthAverage => 'Monatsschnitt';

  @override
  String get daysLogged => 'Erfasste Tage';

  @override
  String daysLoggedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage erfasst',
      one: '1 Tag erfasst',
    );
    return '$_temp0';
  }

  @override
  String get lockedMonthTitle => 'Jeden Monat in Farbe sehen';

  @override
  String get lockedMonthBody =>
      'Deine Einträge sind sicher und unten aufgelistet. Mit Premium siehst du alle im Kalender.';

  @override
  String get lockedYearBody =>
      'Mit Premium siehst du dein ganzes Jahr in Pixeln.';

  @override
  String get unlock => 'Freischalten';

  @override
  String get dayEmpty => 'An diesem Tag nichts eingetragen.';

  @override
  String checkIns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '1 Eintrag',
    );
    return '$_temp0';
  }

  @override
  String get addForDay => 'Eintrag hinzufügen';

  @override
  String get insightsTitle => 'Einblicke';

  @override
  String get rangeMonth => '30 Tage';

  @override
  String get rangeQuarter => '90 Tage';

  @override
  String get rangeYear => 'Jahr';

  @override
  String get statStreak => 'Aktuelle Serie';

  @override
  String get statBestStreak => 'Beste Serie';

  @override
  String get statCheckIns => 'Einträge';

  @override
  String get statAverage => 'Ø Stimmung';

  @override
  String get trendTitle => 'Stimmung im Verlauf';

  @override
  String get weekdayTitle => 'Nach Wochentag';

  @override
  String get distributionTitle => 'Stimmungsmix';

  @override
  String get liftsTitle => 'Was deine Stimmung hebt';

  @override
  String get liftsSubtitle => 'Deine Ø Stimmung mit und ohne jede Aktivität';

  @override
  String get liftsEmpty =>
      'Füge ein paar weiteren Einträgen Aktivitäten hinzu, um Muster zu sehen.';

  @override
  String get lowsTitle => 'Oft an schwereren Tagen';

  @override
  String get liftsLockedTitle => 'Finde heraus, was dir guttut';

  @override
  String get liftsLockedBody =>
      'Sieh, welche Aktivitäten deine besseren Tage begleiten.';

  @override
  String withVsWithout(String withValue, String withoutValue) {
    return '$withValue mit · $withoutValue ohne';
  }

  @override
  String get emptyInsightsTitle => 'Noch keine Einträge';

  @override
  String get emptyInsightsBody =>
      'Checke ein paar Tage ein, dann erscheinen hier deine Muster.';

  @override
  String get disclaimer =>
      'Hue ist ein persönliches Tagebuch, kein medizinisches oder psychologisches Hilfsmittel. Wenn es dir nicht gut geht, wende dich bitte an jemanden, dem du vertraust, oder an eine Fachperson.';

  @override
  String get journalSection => 'Tagebuch';

  @override
  String get reminder => 'Tägliche Erinnerung';

  @override
  String reminderSub(String time) {
    return 'Ein sanfter Hinweis um $time';
  }

  @override
  String get reminderTime => 'Uhrzeit der Erinnerung';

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
  String get notMedicalTitle => 'Kein medizinisches Hilfsmittel';

  @override
  String get notMedicalBody =>
      'Wenn es dir nicht gut geht, wende dich bitte an jemanden, dem du vertraust, oder an eine Fachperson.';

  @override
  String get reminderTitle => 'Wie fühlst du dich? 🌤️';

  @override
  String get reminderBody1 => 'Nimm dir zehn Sekunden für dich.';

  @override
  String get reminderBody2 => 'Ein kurzer Eintrag hält deine Serie am Leben.';

  @override
  String get reminderBody3 =>
      'Wie war dein Tag? Halte ihn in deinem Tagebuch fest.';

  @override
  String get onboarding1Title => 'Spüre, wie es dir geht';

  @override
  String get onboarding1Body =>
      'Checke mit einem Tipp ein. Füge Aktivitäten und eine Notiz hinzu, wenn du magst.';

  @override
  String get onboarding2Title => 'Erkenne deine Muster';

  @override
  String get onboarding2Body =>
      'Deine Tage in Farbe, Wochendiagramme und was deine Stimmung hebt.';

  @override
  String get onboarding3Title => 'Privat von Anfang an';

  @override
  String get onboarding3Body =>
      'Dein Tagebuch bleibt auf deinem Gerät. Eine sanfte tägliche Erinnerung hilft dir dranzubleiben.';

  @override
  String get paywallF1 => 'Dein ganzer Verlauf in Farbe + Jahr in Pixeln';

  @override
  String get paywallF2 => 'Was deine Stimmung hebt';

  @override
  String get paywallF3 => '90-Tage- und Jahrestrends';

  @override
  String get paywallF4 => 'Unbegrenzt eigene Aktivitäten';

  @override
  String get paywallF5 => 'Keine Werbung';
}
