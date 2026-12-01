import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/calc/prayer_times.dart';
import '../data/hijri.dart';
import '../data/holy_days.dart';
import '../data/models.dart';
import '../data/verses.dart';
import '../l10n/gen/app_localizations.dart';

/// The locale tag the formats use ("tr", "en"…).
String localeTag(BuildContext context) =>
    Localizations.localeOf(context).toLanguageTag();

/// Clock time in the city: 24 h or 12 h as the language writes it (and 24 h
/// whenever the phone is set to it).
String formatClock(BuildContext context, DateTime local) {
  final use24 = MediaQuery.maybeAlwaysUse24HourFormatOf(context) ?? false;
  return clockFor(localeTag(context), local, force24: use24);
}

String clockFor(String locale, DateTime local, {bool force24 = false}) =>
    force24
    ? DateFormat.Hm(locale).format(local)
    // CLDR's narrow no-break space before AM/PM is missing from the font.
    : DateFormat.jm(locale).format(local).replaceAll('\u202f', '\u00a0');

/// "1:12:30" (or "12:30" under an hour) for a countdown.
String formatCountdown(Duration d) {
  final s = d.isNegative ? 0 : d.inSeconds;
  final h = s ~/ 3600;
  final m = (s % 3600) ~/ 60;
  final sec = s % 60;
  String two(int v) => v.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(sec)}' : '${two(m)}:${two(sec)}';
}

String prayerName(AppLocalizations l10n, Prayer p) => switch (p) {
  Prayer.fajr => l10n.prayerFajr,
  Prayer.sunrise => l10n.prayerSunrise,
  Prayer.dhuhr => l10n.prayerDhuhr,
  Prayer.asr => l10n.prayerAsr,
  Prayer.maghrib => l10n.prayerMaghrib,
  Prayer.isha => l10n.prayerIsha,
};

IconData prayerIcon(Prayer p) => switch (p) {
  Prayer.fajr => Icons.dark_mode_outlined,
  Prayer.sunrise => Icons.wb_twilight_rounded,
  Prayer.dhuhr => Icons.light_mode_outlined,
  Prayer.asr => Icons.wb_sunny_outlined,
  Prayer.maghrib => Icons.nights_stay_outlined,
  Prayer.isha => Icons.bedtime_outlined,
};

/// "20 Jumada al-Akhirah 1448".
String formatHijri(AppLocalizations l10n, HijriDate h) {
  final months = l10n.hijriMonths.split('|');
  final month = h.month >= 1 && h.month <= months.length
      ? months[h.month - 1]
      : '${h.month}';
  return l10n.hijriDate(h.day, month, h.year);
}

String methodName(AppLocalizations l10n, CalcMethod m) => switch (m) {
  CalcMethod.diyanet => l10n.methodDiyanet,
  CalcMethod.mwl => l10n.methodMwl,
  CalcMethod.isna => l10n.methodIsna,
  CalcMethod.egypt => l10n.methodEgypt,
  CalcMethod.karachi => l10n.methodKarachi,
  CalcMethod.ummAlQura => l10n.methodUmmAlQura,
  CalcMethod.kemenag => l10n.methodKemenag,
  CalcMethod.singapore => l10n.methodSingapore,
  CalcMethod.uoif => l10n.methodUoif,
  CalcMethod.moonsighting => l10n.methodMoonsighting,
  CalcMethod.dubai => l10n.methodDubai,
  CalcMethod.qatar => l10n.methodQatar,
  CalcMethod.kuwait => l10n.methodKuwait,
  CalcMethod.gulf => l10n.methodGulf,
  CalcMethod.jordan => l10n.methodJordan,
  CalcMethod.morocco => l10n.methodMorocco,
  CalcMethod.tunisia => l10n.methodTunisia,
  CalcMethod.algeria => l10n.methodAlgeria,
  CalcMethod.russia => l10n.methodRussia,
  CalcMethod.portugal => l10n.methodPortugal,
  CalcMethod.tehran => l10n.methodTehran,
};

String madhabName(AppLocalizations l10n, Madhab m) => switch (m) {
  Madhab.standard => l10n.madhabStandard,
  Madhab.hanafi => l10n.madhabHanafi,
};

String highLatitudeName(AppLocalizations l10n, HighLatitudeRule r) =>
    switch (r) {
      HighLatitudeRule.auto => l10n.highLatAuto,
      HighLatitudeRule.middleOfTheNight => l10n.highLatMiddle,
      HighLatitudeRule.seventhOfTheNight => l10n.highLatSeventh,
      HighLatitudeRule.twilightAngle => l10n.highLatAngle,
    };

String mealName(AppLocalizations l10n, MealLanguage m) => switch (m) {
  MealLanguage.tr => l10n.mealTr,
  MealLanguage.en => l10n.mealEn,
  MealLanguage.id => l10n.mealId,
};

String soundName(AppLocalizations l10n, PrayerSound s) => switch (s) {
  PrayerSound.system => l10n.soundSystem,
  PrayerSound.chime => l10n.soundChime,
  PrayerSound.silent => l10n.soundSilent,
};

/// "2:186" with Arabic-Indic digits for the ayah markers.
String arabicDigits(int n) {
  const digits = '٠١٢٣٤٥٦٧٨٩';
  return n.toString().split('').map((c) => digits[int.parse(c)]).join();
}

/// Compass point for a bearing (N, NE…), localized.
String compassPoint(AppLocalizations l10n, double bearing) {
  final points = l10n.compassPoints.split('|');
  final i = ((bearing % 360) / 45).round() % 8;
  return points[i];
}

String holyDayName(AppLocalizations l10n, HolyDay day) => switch (day.kind) {
  HolyDayKind.threeMonths => l10n.holyThreeMonths,
  HolyDayKind.regaip => l10n.holyRegaip,
  HolyDayKind.mirac => l10n.holyMirac,
  HolyDayKind.berat => l10n.holyBerat,
  HolyDayKind.ramadanStart => l10n.holyRamadanStart,
  HolyDayKind.qadr => l10n.holyQadr,
  HolyDayKind.eidFitr => l10n.holyEidFitr,
  HolyDayKind.eidAdha => l10n.holyEidAdha,
  HolyDayKind.hijriNewYear => l10n.holyHijriNewYear(day.hijriYear ?? 0),
  HolyDayKind.ashura => l10n.holyAshura,
  HolyDayKind.mawlid => l10n.holyMawlid,
};

IconData holyDayIcon(HolyDayKind kind) => switch (kind) {
  HolyDayKind.eidFitr || HolyDayKind.eidAdha => Icons.celebration_rounded,
  HolyDayKind.ramadanStart || HolyDayKind.qadr => Icons.nightlight_round,
  HolyDayKind.hijriNewYear => Icons.event_rounded,
  HolyDayKind.threeMonths => Icons.auto_awesome_rounded,
  _ => Icons.mode_night_rounded,
};
