import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/timer.dart';
import '../l10n/gen/app_localizations.dart';

String localeTag(BuildContext context) =>
    Localizations.localeOf(context).toLanguageTag();

/// `1 h 15 min`, `2 h`, `25 min` in the user's language.
String formatDuration(AppLocalizations l10n, Duration d) {
  final total = d.isNegative ? 0 : d.inMinutes;
  final h = total ~/ 60;
  final m = total % 60;
  if (h == 0) return l10n.minutesShort(m);
  if (m == 0) return l10n.hoursShort(h);
  return l10n.durationHm(h, m);
}

/// The countdown: `24:59`, `1:05:00` for an hour or more. Rounds up, so
/// it reads 25:00 at the start and 0:00 only at the very end.
String formatCountdown(Duration d) {
  final ms = d.isNegative ? 0 : d.inMilliseconds;
  final s = (ms + 999) ~/ 1000;
  String two(int v) => v.toString().padLeft(2, '0');
  final h = s ~/ 3600;
  final m = s % 3600 ~/ 60;
  return h > 0 ? '$h:${two(m)}:${two(s % 60)}' : '${two(m)}:${two(s % 60)}';
}

/// Clock time in the locale's style (`14:25` / `2:25 PM`).
String formatTime(BuildContext context, DateTime t) =>
    TimeOfDay.fromDateTime(t).format(context);

/// An hour of the day as a clock time (`09:00` / `9:00 AM`).
String formatHour(BuildContext context, int hour) =>
    TimeOfDay(hour: hour % 24, minute: 0).format(context);

/// Whether times should be shown with a 24-hour clock (locale + device).
bool use24h(BuildContext context) {
  final format = MaterialLocalizations.of(context).timeOfDayFormat(
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
  return format != TimeOfDayFormat.h_colon_mm_space_a &&
      format != TimeOfDayFormat.a_space_h_colon_mm;
}

String formatPercent(BuildContext context, double value) =>
    NumberFormat.percentPattern(localeTag(context)).format(value);

/// `2.5` / `2,5` in the user's language.
String formatNumber(BuildContext context, double value) =>
    NumberFormat('0.#', localeTag(context)).format(value);

String phaseName(AppLocalizations l10n, Phase phase) => switch (phase) {
  Phase.focus => l10n.phaseFocus,
  Phase.shortBreak => l10n.phaseShortBreak,
  Phase.longBreak => l10n.phaseLongBreak,
};

String phaseEmoji(Phase phase) => switch (phase) {
  Phase.focus => '🎯',
  Phase.shortBreak => '☕',
  Phase.longBreak => '🌿',
};

/// A label's name: built-ins from the ARB files, custom ones as typed.
String labelName(AppLocalizations l10n, FocusLabel? label) {
  if (label == null) return l10n.noLabel;
  final name = label.name;
  if (name != null && name.isNotEmpty) return name;
  return switch (label.id) {
    'work' => l10n.labelWork,
    'study' => l10n.labelStudy,
    'reading' => l10n.labelReading,
    'writing' => l10n.labelWriting,
    'code' => l10n.labelCode,
    'creative' => l10n.labelCreative,
    _ => l10n.noLabel,
  };
}

String labelEmoji(FocusLabel? label) => label?.emoji ?? '⏱️';
