import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/money.dart';
import '../data/period.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';

String localeTag(BuildContext context) =>
    Localizations.localeOf(context).toLanguageTag();

/// The amount formatter for the profile's currency in the UI language.
Money moneyOf(BuildContext context, WidgetRef ref) =>
    Money(ref.watch(currencyProvider), localeTag(context));

/// `%12` in Turkish, `12%` in English.
String formatPercent(BuildContext context, double value) =>
    NumberFormat.percentPattern(localeTag(context)).format(value);

/// "November 2026" for calendar months, "15 Nov – 14 Dec" for a payday.
String periodLabel(BuildContext context, BudgetPeriod p) {
  final locale = localeTag(context);
  if (p.startDay == 1) return DateFormat.yMMMM(locale).format(p.start);
  final f = DateFormat.MMMd(locale);
  return '${f.format(p.start)} – ${f.format(p.end)}';
}

/// "Nov" (the month the period mostly falls in), for chart bars.
String periodShortLabel(BuildContext context, BudgetPeriod p) =>
    DateFormat.MMM(localeTag(context)).format(p.month);

/// "Today", "Yesterday" or "Mon, 28 Nov".
String dayLabel(BuildContext context, DateTime day, DateTime today) {
  final l10n = AppLocalizations.of(context);
  return switch (Dates.daysBetween(day, today)) {
    0 => l10n.today,
    1 => l10n.yesterday,
    _ => DateFormat.MMMEd(localeTag(context)).format(day),
  };
}

/// Clock time in the locale's style (`21:00` / `9:00 PM`).
String formatMinutes(BuildContext context, int minutes) =>
    TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(context);

/// A category's name: built-ins from the ARB files, custom ones as typed.
String categoryName(AppLocalizations l10n, Category? c) {
  final name = c?.name;
  if (name != null && name.isNotEmpty) return name;
  return switch (c?.id) {
    'food' => l10n.catFood,
    'groceries' => l10n.catGroceries,
    'transport' => l10n.catTransport,
    'home' => l10n.catHome,
    'bills' => l10n.catBills,
    'shopping' => l10n.catShopping,
    'health' => l10n.catHealth,
    'fun' => l10n.catFun,
    'coffee' => l10n.catCoffee,
    _ => l10n.catOther,
  };
}

/// The category an entry shows (income has its own look).
Category displayCategory(Entry e, Map<String, Category> byId) =>
    byId[e.categoryId] ?? kBuiltInCategories.last;

/// Income entries' bubble.
const kIncomeEmoji = '💰';
const kIncomeColor = 0xFF10B981;

/// Analytics props for an entry: never the amount or the note.
Map<String, Object?> entryProps(Entry e, {DateTime? today}) => {
  'kind': e.kind.name,
  if (e.isExpense)
    'category': (e.categoryId ?? '').startsWith(kCustomCategoryPrefix)
        ? 'custom'
        : e.categoryId,
  'has_note': e.hasNote,
  if (today != null) 'backdated': e.day.isBefore(Dates.dateOnly(today)),
};
