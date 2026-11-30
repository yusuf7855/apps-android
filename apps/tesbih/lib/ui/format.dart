import 'package:app_core/app_core.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/dhikr.dart';
import '../data/palettes.dart';
import '../l10n/gen/app_localizations.dart';

String localeTag(BuildContext context) =>
    Localizations.localeOf(context).toLanguageTag();

/// `1.234` in Turkish and German, `1,234` in English.
String formatCount(BuildContext context, num value) =>
    NumberFormat.decimalPattern(localeTag(context)).format(value);

/// `%12` in Turkish, `12%` in English.
String formatPercent(BuildContext context, double value) =>
    NumberFormat.percentPattern(localeTag(context)).format(value);

/// A target as shown on chips: the number, or ∞ without one.
String targetLabel(BuildContext context, int target) =>
    target <= 0 ? '∞' : formatCount(context, target);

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

/// A dhikr's name: the transliteration of a preset in the UI language's
/// conventions, or what the user typed.
String dhikrName(AppLocalizations l10n, Dhikr d) {
  if (d.isCustom) {
    final name = d.name ?? '';
    return name.isNotEmpty ? name : (d.arabic ?? '');
  }
  return presetName(l10n, d.id) ?? d.id;
}

/// A preset's meaning in the UI language (null for custom dhikr).
String? dhikrMeaning(AppLocalizations l10n, Dhikr d) =>
    d.isCustom ? null : presetMeaning(l10n, d.id);

String? presetName(AppLocalizations l10n, String id) => switch (id) {
  'subhanallah' => l10n.dhikrSubhanallah,
  'alhamdulillah' => l10n.dhikrAlhamdulillah,
  'allahuakbar' => l10n.dhikrAllahuakbar,
  'tahlil' => l10n.dhikrTahlil,
  'istighfar' => l10n.dhikrIstighfar,
  'salawat' => l10n.dhikrSalawat,
  'hawqala' => l10n.dhikrHawqala,
  'bihamdihi' => l10n.dhikrBihamdihi,
  'azim' => l10n.dhikrAzim,
  'hasbunallah' => l10n.dhikrHasbunallah,
  'rahman' => l10n.dhikrRahman,
  'afw' => l10n.dhikrAfw,
  _ => null,
};

String? presetMeaning(AppLocalizations l10n, String id) => switch (id) {
  'subhanallah' => l10n.dhikrSubhanallahMeaning,
  'alhamdulillah' => l10n.dhikrAlhamdulillahMeaning,
  'allahuakbar' => l10n.dhikrAllahuakbarMeaning,
  'tahlil' => l10n.dhikrTahlilMeaning,
  'istighfar' => l10n.dhikrIstighfarMeaning,
  'salawat' => l10n.dhikrSalawatMeaning,
  'hawqala' => l10n.dhikrHawqalaMeaning,
  'bihamdihi' => l10n.dhikrBihamdihiMeaning,
  'azim' => l10n.dhikrAzimMeaning,
  'hasbunallah' => l10n.dhikrHasbunallahMeaning,
  'rahman' => l10n.dhikrRahmanMeaning,
  'afw' => l10n.dhikrAfwMeaning,
  _ => null,
};

String paletteName(AppLocalizations l10n, TesbihPalette p) => switch (p) {
  TesbihPalette.classic => l10n.paletteClassic,
  TesbihPalette.olive => l10n.paletteOlive,
  TesbihPalette.night => l10n.paletteNight,
  TesbihPalette.rose => l10n.paletteRose,
  TesbihPalette.emerald => l10n.paletteEmerald,
};
