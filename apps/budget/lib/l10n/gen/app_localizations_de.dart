// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Thrift';

  @override
  String get navHome => 'Start';

  @override
  String get navStats => 'Statistik';

  @override
  String get navCategories => 'Kategorien';

  @override
  String get navSettings => 'Optionen';

  @override
  String get homeOverline => 'Dieser Monat';

  @override
  String get spent => 'Ausgegeben';

  @override
  String ofBudget(String amount) {
    return 'von $amount';
  }

  @override
  String ofIncome(String amount) {
    return 'von $amount Einkommen';
  }

  @override
  String get left => 'Übrig';

  @override
  String perDayHint(String amount, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$amount pro Tag für die nächsten $days Tage',
      one: 'Noch $amount für heute',
    );
    return '$_temp0';
  }

  @override
  String overBudget(String amount) {
    return '$amount über dem Budget';
  }

  @override
  String overIncome(String amount) {
    return '$amount über dem Einkommen dieses Monats';
  }

  @override
  String get overBudgetHint =>
      'Versuch, den Rest des Monats sparsam zu bleiben.';

  @override
  String get fromIncome => 'Gerechnet vom Einkommen dieses Monats';

  @override
  String get budgetFallback =>
      'Diesen Monat kein Einkommen erfasst: gerechnet vom Budget';

  @override
  String get noBudgetTitle => 'Noch kein Budget';

  @override
  String get noBudgetBody =>
      'Leg ein Monatsbudget fest und sieh jeden Tag, was übrig ist.';

  @override
  String get setBudget => 'Budget festlegen';

  @override
  String get noIncomeTitle => 'Diesen Monat noch kein Einkommen';

  @override
  String get noIncomeBody =>
      'Erfasse das Einkommen dieses Monats und sieh jeden Tag, was übrig ist.';

  @override
  String get addIncome => 'Einnahme erfassen';

  @override
  String dayOfPeriod(int day, int days) {
    return 'Tag $day von $days';
  }

  @override
  String get spentToday => 'Heute ausgegeben';

  @override
  String get spentThisWeek => 'Diese Woche';

  @override
  String get incomeMinusSpent => 'Einnahmen − Ausgaben';

  @override
  String get incomeThisMonth => 'Einnahmen';

  @override
  String get averagePerDay => 'Schnitt pro Tag';

  @override
  String get transactions => 'Buchungen';

  @override
  String get today => 'Heute';

  @override
  String get yesterday => 'Gestern';

  @override
  String get emptyTitle => 'Noch nichts erfasst';

  @override
  String get emptyBody =>
      'Erfasse deine erste Ausgabe: Betrag, Kategorie, speichern.';

  @override
  String get addExpense => 'Ausgabe erfassen';

  @override
  String get emptyPeriodBody => 'Diesen Monat noch nichts erfasst.';

  @override
  String get newExpense => 'Neue Ausgabe';

  @override
  String get newIncome => 'Neue Einnahme';

  @override
  String get editEntry => 'Eintrag bearbeiten';

  @override
  String get expense => 'Ausgabe';

  @override
  String get income => 'Einnahme';

  @override
  String get noteHint => 'Notiz hinzufügen';

  @override
  String get deleteEntry => 'Eintrag löschen';

  @override
  String get deleteEntryTitle => 'Diesen Eintrag löschen?';

  @override
  String get deleteEntryBody => 'Er zählt dann nicht mehr zu deinen Summen.';

  @override
  String get entryDeleted => 'Eintrag gelöscht';

  @override
  String get entryUpdated => 'Eintrag aktualisiert';

  @override
  String entryAdded(String category, String amount) {
    return '$category · $amount erfasst';
  }

  @override
  String get undo => 'Rückgängig';

  @override
  String get keypadBackspace => 'Ziffer löschen';

  @override
  String get pickDay => 'Tag ändern';

  @override
  String get addCategory => 'Neu';

  @override
  String get discardExpenseTitle => 'Diese Ausgabe verwerfen?';

  @override
  String get discardIncomeTitle => 'Diese Einnahme verwerfen?';

  @override
  String get discardChangesTitle => 'Änderungen verwerfen?';

  @override
  String get discardBody => 'Deine Eingaben werden nicht gespeichert.';

  @override
  String get discard => 'Verwerfen';

  @override
  String get keepEditing => 'Weiter bearbeiten';

  @override
  String get statsTitle => 'Statistik';

  @override
  String get previousPeriod => 'Voriger Monat';

  @override
  String get nextPeriod => 'Nächster Monat';

  @override
  String compareLess(String percent) {
    return '$percent weniger als letzten Monat';
  }

  @override
  String compareMore(String percent) {
    return '$percent mehr als letzten Monat';
  }

  @override
  String get compareSame => 'Etwa wie letzten Monat';

  @override
  String get compareSameDays => 'Verglichen mit denselben Tagen im Vormonat';

  @override
  String get compareNone => 'Noch kein Monat zum Vergleichen';

  @override
  String get statBiggest => 'Größte Kategorie';

  @override
  String get statExpenses => 'Ausgaben';

  @override
  String get byCategory => 'Nach Kategorie';

  @override
  String get byCategoryEmpty => 'Diesen Monat keine Ausgaben.';

  @override
  String get lastMonths => 'Letzte 6 Monate';

  @override
  String get chartLegend => 'Gestrichelte Linie: dein Monatsbudget';

  @override
  String get emptyStatsTitle => 'Noch keine Zahlen';

  @override
  String get emptyStatsBody =>
      'Sobald du ein paar Ausgaben erfasst hast, siehst du hier Kategorien und Monate.';

  @override
  String get statsEmptyCurrentTitle => 'Diesen Monat noch nichts erfasst';

  @override
  String get statsEmptyCurrentBody =>
      'Die Zahlen dieses Monats erscheinen hier, sobald du Ausgaben erfasst.';

  @override
  String get statsEmptyPastTitle => 'In diesem Monat nichts erfasst';

  @override
  String get statsEmptyPastBody => 'Mit den Pfeilen siehst du andere Monate.';

  @override
  String ofLimit(String spent, String limit) {
    return '$spent von $limit';
  }

  @override
  String overLimit(String amount) {
    return '$amount über dem Limit';
  }

  @override
  String get categoriesTitle => 'Kategorien';

  @override
  String categorySpent(String amount) {
    return '$amount diesen Monat';
  }

  @override
  String get nothingSpent => 'Diesen Monat nichts';

  @override
  String get newCategory => 'Neue Kategorie';

  @override
  String get editCategory => 'Kategorie bearbeiten';

  @override
  String get categoryNameHint => 'Name der Kategorie';

  @override
  String get createCategory => 'Kategorie anlegen';

  @override
  String get yourCategories => 'Deine Kategorien';

  @override
  String get builtInCategories => 'Vorgegeben';

  @override
  String get noCustomCategories =>
      'Leg eigene Kategorien an: Sport, Haustier, Kinder…';

  @override
  String freeCategoriesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count kostenlose eigene Kategorien',
      one: 'Noch 1 kostenlose eigene Kategorie',
      zero: 'Keine kostenlose eigene Kategorie mehr',
    );
    return '$_temp0';
  }

  @override
  String deleteCategoryTitle(String name) {
    return '„$name“ löschen?';
  }

  @override
  String get deleteCategoryBody =>
      'Ihre Ausgaben bleiben und zählen zu Sonstiges.';

  @override
  String get deleteCategory => 'Kategorie löschen';

  @override
  String get categoryDeleted => 'Kategorie gelöscht';

  @override
  String categoryCreated(String name) {
    return '„$name“ angelegt';
  }

  @override
  String get monthlyLimit => 'Monatslimit';

  @override
  String get monthlyLimitSub => 'Sieh, wann eine Kategorie drüber ist';

  @override
  String get noLimit => 'Keins';

  @override
  String limitTitle(String category) {
    return '$category: Monatslimit';
  }

  @override
  String get removeLimit => 'Kein Limit';

  @override
  String get color => 'Farbe';

  @override
  String get icon => 'Symbol';

  @override
  String get catFood => 'Essen gehen';

  @override
  String get catGroceries => 'Lebensmittel';

  @override
  String get catTransport => 'Unterwegs';

  @override
  String get catHome => 'Wohnen & Miete';

  @override
  String get catBills => 'Rechnungen';

  @override
  String get catShopping => 'Shopping';

  @override
  String get catHealth => 'Gesundheit';

  @override
  String get catFun => 'Freizeit';

  @override
  String get catCoffee => 'Kaffee';

  @override
  String get catOther => 'Sonstiges';

  @override
  String get budgetSection => 'Budget';

  @override
  String get currency => 'Währung';

  @override
  String get currencyNote =>
      'Beim Wechsel bleiben die Beträge gleich: Es wird nichts umgerechnet.';

  @override
  String get monthlyBudget => 'Monatsbudget';

  @override
  String get monthlyBudgetSub => 'Was du im Monat ausgeben willst';

  @override
  String get monthlyBudgetFallbackSub => 'Gilt in Monaten ohne Einkommen';

  @override
  String get budgetSheetHint =>
      'Alles, was du im Monat ausgeben willst, Miete und Rechnungen inklusive.';

  @override
  String get removeBudget => 'Kein Budget';

  @override
  String get none => 'Keins';

  @override
  String get startDay => 'Monat beginnt am';

  @override
  String get startDaySub => 'Zum Beispiel am Zahltag';

  @override
  String startDayValue(int day) {
    return '$day. Tag';
  }

  @override
  String get startDayTitle => 'Dein Monat beginnt am…';

  @override
  String startDayPreview(String range) {
    return 'Dieser Monat: $range';
  }

  @override
  String get incomeBased => 'Vom Einkommen rechnen';

  @override
  String get incomeBasedSub =>
      '„Übrig“ ist das Einkommen dieses Monats minus Ausgaben';

  @override
  String get reminder => 'Abend-Erinnerung';

  @override
  String reminderSub(String time) {
    return 'Täglich um $time';
  }

  @override
  String get reminderTime => 'Uhrzeit';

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
  String get reminderTitle => 'Heute etwas ausgegeben? 🐷';

  @override
  String get reminderBody1 =>
      'Erfasse die Ausgaben von heute mit ein paar Tipps.';

  @override
  String get reminderBody2 => 'Ein kurzes Update hält deinen Monat auf Kurs.';

  @override
  String get reminderBody3 =>
      'Kaffee, Mittagessen, Einkauf? Trag sie ein, solange du es weißt.';

  @override
  String get unlock => 'Freischalten';

  @override
  String get onboarding1Title => 'Wisse, wohin dein Geld geht';

  @override
  String get onboarding1Body =>
      'Erfasse Ausgaben in Sekunden und sieh deinen ganzen Monat auf einen Blick.';

  @override
  String get onboarding2Title => 'Drei Tipps, fertig';

  @override
  String get onboarding2Body =>
      'Betrag tippen, Kategorie wählen, speichern. Das Datum ist schon eingetragen.';

  @override
  String get onboarding3Title => 'Ein Budget, das mitdenkt';

  @override
  String get onboarding3Body =>
      'Leg Monatsbudget und Zahltag fest: Thrift zeigt dir, was du pro Tag noch ausgeben kannst.';

  @override
  String get paywallF1 => 'Unbegrenzt eigene Kategorien';

  @override
  String get paywallF2 => 'Monatslimits pro Kategorie';

  @override
  String get paywallF3 => 'Keine Werbung';

  @override
  String get paywallF4 => 'Unterstütze einen unabhängigen Entwickler';
}
