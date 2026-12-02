// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Drop';

  @override
  String get navToday => 'Heute';

  @override
  String get navHistory => 'Verlauf';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String get headline => 'Bleib hydriert';

  @override
  String ofGoal(String goal) {
    return 'von $goal';
  }

  @override
  String remaining(String amount) {
    return 'Noch $amount';
  }

  @override
  String get goalReached => 'Ziel erreicht! 🎉';

  @override
  String get goalReachedToast =>
      'Tagesziel erreicht! Dein Körper sagt Danke 💧';

  @override
  String get quickAdd => 'Schnell hinzufügen';

  @override
  String get custom => 'Eigene Menge';

  @override
  String get todayLog => 'Heute getrunken';

  @override
  String get emptyLog =>
      'Heute noch nichts eingetragen. Starte mit einem Glas Wasser!';

  @override
  String get entryDeleted => 'Eintrag gelöscht';

  @override
  String get undo => 'Rückgängig';

  @override
  String addAmount(String amount) {
    return '$amount hinzufügen';
  }

  @override
  String get drink => 'Getränk';

  @override
  String get drinkWater => 'Wasser';

  @override
  String get drinkTea => 'Tee';

  @override
  String get drinkCoffee => 'Kaffee';

  @override
  String get drinkJuice => 'Saft';

  @override
  String get drinkMilk => 'Milch';

  @override
  String get drinkSparkling => 'Sprudel';

  @override
  String get lockedDrink => 'Premium-Getränk';

  @override
  String get unlockDrinks => 'Werbung ansehen: alle Getränke für 24 Std.';

  @override
  String get drinksUnlocked => 'Alle Getränke für 24 Stunden freigeschaltet!';

  @override
  String get cupSizeTitle => 'Glasgröße';

  @override
  String get cupSizeHint => 'Lege fest, wie viel diese Schnelltaste einträgt.';

  @override
  String get cupSizesReset => 'Standardgrößen wiederherstellen';

  @override
  String get editEntry => 'Eintrag bearbeiten';

  @override
  String get entryTime => 'Uhrzeit';

  @override
  String get entryUpdated => 'Eintrag aktualisiert';

  @override
  String get historyTitle => 'Verlauf';

  @override
  String get lastSevenDays => 'Letzte 7 Tage';

  @override
  String get average => 'Tagesdurchschnitt';

  @override
  String get goalDays => 'Zieltage (30 T.)';

  @override
  String get streak => 'Ziel-Serie';

  @override
  String get bestDay => 'Bester Tag';

  @override
  String get trendTitle => '30-Tage-Trend';

  @override
  String get unlockStats => 'Gesamten Verlauf mit Premium freischalten';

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
  String get hydrationSection => 'Trinken';

  @override
  String get dailyGoal => 'Tagesziel';

  @override
  String get unit => 'Einheit';

  @override
  String get reminders => 'Erinnerungen';

  @override
  String remindersSub(int hours, String start, String end) {
    return 'Alle $hours Std., $start–$end';
  }

  @override
  String get interval => 'Intervall';

  @override
  String everyHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count Stunden',
      one: 'Stündlich',
    );
    return '$_temp0';
  }

  @override
  String get startTime => 'Von';

  @override
  String get endTime => 'Bis';

  @override
  String get goalCalcTitle => 'Dein persönliches Ziel';

  @override
  String get goalCalcBody =>
      'Verrate uns dein Gewicht und wir schlagen dir ein gesundes Tagesziel vor.';

  @override
  String get weight => 'Gewicht';

  @override
  String get active => 'Ich treibe regelmäßig Sport';

  @override
  String suggested(String amount) {
    return 'Empfohlen: $amount';
  }

  @override
  String get useGoal => 'Dieses Ziel übernehmen';

  @override
  String get setGoal => 'Ziel festlegen';

  @override
  String get reminderTitle => 'Drop 💧';

  @override
  String get reminder1 => 'Zeit für ein Glas Wasser.';

  @override
  String get reminder2 =>
      'Dein Körper wird es dir danken. Nimm ein paar Schlucke!';

  @override
  String get reminder3 =>
      'Bleib fokussiert: Wasser hilft dir, dich zu konzentrieren.';

  @override
  String reminderRemaining(String amount) {
    return 'Noch $amount bis zu deinem heutigen Ziel.';
  }

  @override
  String get onboarding1Title => 'Mehr trinken, besser fühlen';

  @override
  String get onboarding1Body =>
      'Genug Wasser steigert Energie, Konzentration und Laune. Drop macht es dir leicht.';

  @override
  String get onboarding2Title => 'Mit einem Tipp eintragen';

  @override
  String get onboarding2Body =>
      'Füge dein übliches Glas oder deine Flasche im Nu hinzu und sieh zu, wie die Welle steigt.';

  @override
  String get onboarding3Title => 'Sanfte Erinnerungen';

  @override
  String get onboarding3Body =>
      'Ein freundlicher Stups über den Tag – aber nie, wenn du dein Ziel schon erreicht hast.';

  @override
  String get paywallF1 => 'Alle Getränkearten';

  @override
  String get paywallF2 => 'Keine Werbung';

  @override
  String get paywallF3 => 'Kompletter Verlauf & Trends';

  @override
  String get paywallF4 => 'Unterstütze einen unabhängigen Entwickler';

  @override
  String get quickAddHint =>
      'Halte einen Becher gedrückt, um die Größe zu ändern';

  @override
  String get paywallF5 => 'Deine eigenen Bechergrößen';

  @override
  String get reminderBlocked => 'Mitteilungen sind für diese App blockiert';

  @override
  String get reminderNeedsPermission =>
      'Erinnerungen brauchen Mitteilungen. Erlaube sie, wenn dein Handy fragt.';

  @override
  String get notificationsOffTitle => 'Mitteilungen sind aus';

  @override
  String notificationsOffAndroid(String app) {
    return 'Dein Handy fragt nicht mehr. Für Erinnerungen erlaube Mitteilungen unter Einstellungen › Apps › $app › Benachrichtigungen.';
  }

  @override
  String notificationsOffIos(String app) {
    return 'Dein Handy fragt nicht mehr. Für Erinnerungen erlaube Mitteilungen unter Einstellungen › $app › Mitteilungen.';
  }

  @override
  String get reminderWindowInvalid => 'Der Beginn muss vor dem Ende liegen.';

  @override
  String get entryTimeFuture => 'Diese Uhrzeit liegt noch in der Zukunft.';
}
