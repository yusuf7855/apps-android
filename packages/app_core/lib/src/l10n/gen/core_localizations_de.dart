// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'core_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class CoreLocalizationsDe extends CoreLocalizations {
  CoreLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get commonContinue => 'Weiter';

  @override
  String get commonGetStarted => 'Los geht\'s';

  @override
  String get commonSkip => 'Überspringen';

  @override
  String get commonClose => 'Schließen';

  @override
  String get commonCancel => 'Abbrechen';

  @override
  String get commonSave => 'Speichern';

  @override
  String get commonDelete => 'Löschen';

  @override
  String get commonEdit => 'Bearbeiten';

  @override
  String get commonDone => 'Fertig';

  @override
  String get commonOk => 'OK';

  @override
  String get commonRetry => 'Erneut versuchen';

  @override
  String get commonOpenSettings => 'Einstellungen öffnen';

  @override
  String get commonCopy => 'Kopieren';

  @override
  String get commonShare => 'Teilen';

  @override
  String get commonToday => 'Heute';

  @override
  String get commonYesterday => 'Gestern';

  @override
  String get commonSomethingWentWrong =>
      'Da ist etwas schiefgelaufen. Bitte versuche es noch einmal.';

  @override
  String get commonNoConnection =>
      'Keine Verbindung. Prüfe dein Internet und versuche es noch einmal.';

  @override
  String get premiumBadge => 'PRO';

  @override
  String get paywallTitle => 'Premium freischalten';

  @override
  String get paywallSubtitle =>
      'Alles unbegrenzt, ohne Werbung, alle Funktionen.';

  @override
  String get paywallMostPopular => 'Am beliebtesten';

  @override
  String get paywallBestValue => 'Bestes Angebot';

  @override
  String paywallSavePercent(int percent) {
    return '$percent % sparen';
  }

  @override
  String get paywallWeekly => 'Wöchentlich';

  @override
  String get paywallMonthly => 'Monatlich';

  @override
  String get paywallAnnual => 'Jährlich';

  @override
  String get paywallLifetime => 'Lebenslang';

  @override
  String paywallPerWeek(String price) {
    return '$price / Woche';
  }

  @override
  String get paywallOneTime => 'Einmalzahlung';

  @override
  String get paywallCta => 'Weiter';

  @override
  String get paywallCtaLifetime => 'Für immer freischalten';

  @override
  String get paywallRestore => 'Käufe wiederherstellen';

  @override
  String get paywallRestored => 'Käufe wiederhergestellt. Willkommen zurück!';

  @override
  String get paywallNothingToRestore =>
      'Für dieses Konto wurde kein früherer Kauf gefunden.';

  @override
  String get paywallFailed => 'Der Kauf konnte nicht abgeschlossen werden.';

  @override
  String get paywallPending => 'Dein Kauf wartet noch auf Bestätigung.';

  @override
  String get paywallUnavailable => 'Käufe sind gerade nicht verfügbar.';

  @override
  String get paywallDisclaimer =>
      'Abos verlängern sich automatisch, wenn sie nicht mindestens 24 Stunden vor Ende des Zeitraums gekündigt werden. Du kannst sie jederzeit in den Einstellungen deines Store-Kontos verwalten oder kündigen.';

  @override
  String get paywallTerms => 'Nutzungsbedingungen';

  @override
  String get paywallPrivacy => 'Datenschutzerklärung';

  @override
  String get paywallPremiumActive => 'Premium ist aktiv';

  @override
  String get paywallThanks => 'Danke! Premium ist jetzt freigeschaltet.';

  @override
  String get paywallLoading => 'Tarife werden geladen…';

  @override
  String get paywallDebugNote => 'Testmodus: Es wird nichts abgebucht.';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsPremiumTitle => 'Premium holen';

  @override
  String get settingsPremiumSubtitle =>
      'Werbung entfernen und alles freischalten';

  @override
  String get settingsPremiumActiveSubtitle => 'Danke für deine Unterstützung!';

  @override
  String get settingsAppearance => 'Darstellung';

  @override
  String get settingsTheme => 'Design';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Hell';

  @override
  String get settingsThemeDark => 'Dunkel';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get settingsLanguageSystem => 'Systemsprache';

  @override
  String get settingsHaptics => 'Haptisches Feedback';

  @override
  String get settingsData => 'Daten';

  @override
  String get settingsBackup => 'Sichern & wiederherstellen';

  @override
  String get settingsBackupSubtitle =>
      'Nimm deine Daten per Code aufs neue Handy mit';

  @override
  String get settingsSupport => 'Support';

  @override
  String get settingsRate => 'App bewerten';

  @override
  String get settingsShare => 'Mit Freunden teilen';

  @override
  String settingsShareText(String appName, String url) {
    return 'Ich nutze $appName und bin begeistert. Probier\'s aus: $url';
  }

  @override
  String get settingsFeedback => 'Feedback senden';

  @override
  String get settingsMoreApps => 'Weitere Apps von uns';

  @override
  String get settingsPrivacy => 'Datenschutz';

  @override
  String get settingsAnalytics => 'Anonyme Nutzungsdaten teilen';

  @override
  String get settingsAnalyticsSubtitle =>
      'Hilft uns, besser zu werden. Keine persönlichen Daten.';

  @override
  String get settingsPrivacyOptions => 'Datenschutz bei Werbung';

  @override
  String get settingsRestore => 'Käufe wiederherstellen';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get settingsDebug => 'Entwickler';

  @override
  String get settingsDebugPremium => 'Premium simulieren';

  @override
  String get backupTitle => 'Sichern & wiederherstellen';

  @override
  String get backupIntro =>
      'Erstelle eine verschlüsselte Sicherung und erhalte einen persönlichen Code. Gib ihn auf einem beliebigen Handy ein, um deine Daten wiederherzustellen.';

  @override
  String get backupCreate => 'Sicherung erstellen';

  @override
  String get backupCreated => 'Sicherung erstellt';

  @override
  String get backupCodeHint =>
      'Bewahre diesen Code sicher auf. Jeder, der ihn kennt, kann diese Sicherung wiederherstellen, und einen verlorenen Code können wir nicht ersetzen.';

  @override
  String get backupCopied => 'Code kopiert';

  @override
  String get backupRestoreTitle => 'Mit Code wiederherstellen';

  @override
  String get backupRestoreHint => 'XXXX-XXXX-XXXX-XXXX';

  @override
  String get backupRestoreAction => 'Wiederherstellen';

  @override
  String get backupRestoreConfirmTitle => 'Aktuelle Daten ersetzen?';

  @override
  String get backupRestoreConfirmBody =>
      'Beim Wiederherstellen werden die Daten auf diesem Gerät durch die Sicherung ersetzt.';

  @override
  String get backupRestoreSuccess => 'Deine Daten wurden wiederhergestellt.';

  @override
  String get backupInvalidCode =>
      'Dieser Code ist ungültig. Prüfe ihn und versuche es noch einmal.';

  @override
  String get backupNotFound => 'Zu diesem Code gibt es keine Sicherung.';

  @override
  String get backupUnavailable =>
      'Sicherungen sind in dieser Version nicht verfügbar.';

  @override
  String get updateTitle => 'Update erforderlich';

  @override
  String get updateBody =>
      'Eine neue Version mit wichtigen Verbesserungen ist da. Bitte aktualisiere die App, um fortzufahren.';

  @override
  String get updateAction => 'Jetzt aktualisieren';

  @override
  String get adsWatchToUnlock => 'Kurze Werbung ansehen und freischalten';

  @override
  String get adsNotReady =>
      'Gerade ist keine Werbung verfügbar. Versuche es gleich noch einmal.';

  @override
  String get adsRewardGranted => 'Freigeschaltet! Viel Spaß.';

  @override
  String get notificationsPermissionDenied =>
      'Mitteilungen sind deaktiviert. Du kannst sie in den Systemeinstellungen aktivieren.';

  @override
  String get notificationsChannelName => 'Erinnerungen';

  @override
  String get notificationsChannelDescription =>
      'Tägliche Erinnerungen, damit deine Serie nicht reißt.';
}
