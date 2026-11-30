import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';

String localeTag(BuildContext context) =>
    Localizations.localeOf(context).toLanguageTag();

/// `7 h 42 min`, `8 h`, `45 min` in the user's language.
String formatDuration(AppLocalizations l10n, Duration d) {
  final total = d.isNegative ? 0 : d.inMinutes;
  final h = total ~/ 60;
  final m = total % 60;
  if (h == 0) return l10n.minutesShort(m);
  if (m == 0) return l10n.hoursShort(h);
  return l10n.durationHm(h, m);
}

/// Signed difference, e.g. `+25 min` / `−1 h 5 min`.
String formatDurationDelta(AppLocalizations l10n, Duration d) =>
    '${d.isNegative ? '−' : '+'}${formatDuration(l10n, d.abs())}';

/// Hours as a short number (`7.5` / `7,5`) for chart labels.
String formatHours(BuildContext context, double hours) =>
    NumberFormat('0.#', localeTag(context)).format(hours);

/// `7:42:10`: hours keep counting past 24.
String formatElapsed(Duration d) {
  final s = d.isNegative ? 0 : d.inSeconds;
  String two(int v) => v.toString().padLeft(2, '0');
  return '${s ~/ 3600}:${two(s % 3600 ~/ 60)}:${two(s % 60)}';
}

/// Whether times should be shown with a 24-hour clock (locale + device).
bool use24h(BuildContext context) {
  final format = MaterialLocalizations.of(context).timeOfDayFormat(
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
  return format != TimeOfDayFormat.h_colon_mm_space_a &&
      format != TimeOfDayFormat.a_space_h_colon_mm;
}

/// Clock time in the locale's style (`23:00` / `11:00 PM`).
String formatTime(BuildContext context, DateTime t) =>
    TimeOfDay.fromDateTime(t).format(context);

/// A clock time given as minutes after midnight.
String formatClock(BuildContext context, int minutes) =>
    TimeOfDay(hour: minutes ~/ 60 % 24, minute: minutes % 60).format(context);

/// A clock time for text built outside the widget tree (notifications).
String formatClockMinutes(int minutes, String locale) {
  final t = DateTime(2000, 1, 1, minutes ~/ 60 % 24, minutes % 60);
  try {
    return DateFormat.jm(locale).format(t);
  } on Object {
    return '${t.hour.toString().padLeft(2, '0')}:'
        '${t.minute.toString().padLeft(2, '0')}';
  }
}

String formatPercent(BuildContext context, double value) =>
    NumberFormat.percentPattern(localeTag(context)).format(value);

/// `3.8` / `3,8` in the user's language.
String formatAverage(BuildContext context, double value) =>
    NumberFormat('0.0', localeTag(context)).format(value);

/// Signed difference, e.g. `+0.8` / `−0.3`.
String formatDelta(BuildContext context, double value) {
  final text = NumberFormat('0.0', localeTag(context)).format(value.abs());
  return value >= 0 ? '+$text' : '−$text';
}

/// First day of the week for the user's locale (1 = Monday … 7 = Sunday).
int firstWeekday(BuildContext context) {
  final index = MaterialLocalizations.of(context).firstDayOfWeekIndex;
  return index == 0 ? DateTime.sunday : index;
}

/// Greeting by time of day.
String greeting(AppLocalizations l10n, DateTime now) => switch (now.hour) {
  >= 5 && < 12 => l10n.greetingMorning,
  >= 12 && < 18 => l10n.greetingAfternoon,
  >= 18 && < 22 => l10n.greetingEvening,
  _ => l10n.greetingNight,
};

String qualityLabel(AppLocalizations l10n, SleepQuality q) => switch (q) {
  SleepQuality.terrible => l10n.qualityTerrible,
  SleepQuality.poor => l10n.qualityPoor,
  SleepQuality.okay => l10n.qualityOkay,
  SleepQuality.good => l10n.qualityGood,
  SleepQuality.great => l10n.qualityGreat,
};

String tagLabel(AppLocalizations l10n, String id) => switch (id) {
  'caffeine' => l10n.tagCaffeine,
  'screen' => l10n.tagScreen,
  'exercise' => l10n.tagExercise,
  'alcohol' => l10n.tagAlcohol,
  'stress' => l10n.tagStress,
  'nap' => l10n.tagNap,
  'noise' => l10n.tagNoise,
  _ => id,
};

String tagEmoji(String id) => kSleepTagsById[id]?.emoji ?? '🏷️';
