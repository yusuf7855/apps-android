import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';

/// Face / calendar color per mood: a calm scale from violet (awful) over
/// blue and sunny yellow to green (great).
const kMoodColors = <Color>[
  Color(0xFF8B7CF0), // awful
  Color(0xFF5AA9E6), // bad
  Color(0xFFF4C542), // okay
  Color(0xFF8BD36B), // good
  Color(0xFF22C08A), // great
];

Color moodColor(Mood mood) => kMoodColors[mood.value - 1];

/// Smooth color for a fractional mood (face morph animations).
Color moodColorAt(double value) {
  final v = value.clamp(1.0, 5.0) - 1;
  final i = v.floor().clamp(0, 3);
  return Color.lerp(kMoodColors[i], kMoodColors[i + 1], v - i)!;
}

String moodLabel(AppLocalizations l10n, Mood mood) => switch (mood) {
  Mood.awful => l10n.moodAwful,
  Mood.bad => l10n.moodBad,
  Mood.okay => l10n.moodOkay,
  Mood.good => l10n.moodGood,
  Mood.great => l10n.moodGreat,
};

String tagLabel(AppLocalizations l10n, MoodTag tag) {
  if (tag.isCustom) return tag.name ?? '';
  return switch (tag.id) {
    'sleep' => l10n.tagSleep,
    'exercise' => l10n.tagExercise,
    'nature' => l10n.tagNature,
    'friends' => l10n.tagFriends,
    'family' => l10n.tagFamily,
    'love' => l10n.tagLove,
    'work' => l10n.tagWork,
    'reading' => l10n.tagReading,
    'rest' => l10n.tagRest,
    'food' => l10n.tagFood,
    'music' => l10n.tagMusic,
    'creative' => l10n.tagCreative,
    'selfcare' => l10n.tagSelfcare,
    'unwell' => l10n.tagUnwell,
    _ => tag.id,
  };
}

String localeTag(BuildContext context) =>
    Localizations.localeOf(context).toLanguageTag();

/// `4.2` / `4,2` in the user's language.
String formatAverage(BuildContext context, double value) =>
    NumberFormat('0.0', localeTag(context)).format(value);

/// Signed difference, e.g. `+0.8` / `−0.3`.
String formatDelta(BuildContext context, double value) {
  final text = NumberFormat('0.0', localeTag(context)).format(value.abs());
  return value >= 0 ? '+$text' : '−$text';
}

String formatPercent(BuildContext context, double value) =>
    NumberFormat.percentPattern(localeTag(context)).format(value);

/// Clock time in the locale's style (`20:00` / `8:00 PM`).
String formatTime(BuildContext context, DateTime t) =>
    TimeOfDay.fromDateTime(t).format(context);

String formatMinutes(BuildContext context, int minutes) =>
    TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(context);

/// First day of the week for the user's locale (1 = Monday … 7 = Sunday).
int firstWeekday(BuildContext context) {
  final index = MaterialLocalizations.of(context).firstDayOfWeekIndex;
  return index == 0 ? DateTime.sunday : index;
}

/// Greeting by time of day.
String greeting(AppLocalizations l10n, DateTime now) => switch (now.hour) {
  >= 5 && < 12 => l10n.greetingMorning,
  >= 12 && < 18 => l10n.greetingAfternoon,
  >= 18 && < 23 => l10n.greetingEvening,
  _ => l10n.greetingNight,
};
