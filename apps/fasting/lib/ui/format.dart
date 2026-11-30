import 'package:app_core/app_core.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';

/// `16 h 12 min`, `16 h`, `45 min` in the user's language.
String formatDuration(AppLocalizations l10n, Duration d) {
  final h = d.inHours;
  final m = d.inMinutes % 60;
  if (h == 0) return l10n.minutesShort(m);
  if (m == 0) return l10n.hoursShort(h);
  return l10n.durationHm(h, m);
}

/// Whether times should be shown with a 24-hour clock (locale + device).
bool use24h(BuildContext context) {
  final format = MaterialLocalizations.of(context).timeOfDayFormat(
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
  return format != TimeOfDayFormat.h_colon_mm_space_a &&
      format != TimeOfDayFormat.a_space_h_colon_mm;
}

/// Clock time in the locale's style (`20:00` / `8:00 PM`).
String formatTime(BuildContext context, DateTime t) =>
    TimeOfDay.fromDateTime(t).format(context);

/// Time, prefixed with the weekday when it is not on [now]'s day
/// (`Tue 12:00`).
String formatWhen(BuildContext context, DateTime t, DateTime now) {
  final time = formatTime(context, t);
  if (Dates.isSameDay(t, now)) return time;
  final locale = Localizations.localeOf(context).toLanguageTag();
  return '${DateFormat.E(locale).format(t)} $time';
}

String formatPercent(BuildContext context, double value) =>
    NumberFormat.percentPattern(Localizations.localeOf(context).toLanguageTag())
        .format(value);

/// Short tagline for a plan in the picker.
String planTagline(AppLocalizations l10n, FastingPlan plan) =>
    switch (plan.id) {
      '13:11' => l10n.planGentle,
      '14:10' => l10n.planEasy,
      '16:8' => l10n.planPopular,
      '18:6' => l10n.planIntermediate,
      '20:4' => l10n.planAdvanced,
      '23:1' => l10n.planOmad,
      _ => l10n.planCustomDesc,
    };

/// `16 h fast · 8 h eating` (no eating part for 24 h+ fasts).
String planSummary(AppLocalizations l10n, FastingPlan plan) {
  final window = plan.eatingWindow;
  final fast = l10n.fastHoursLabel(plan.fastHours);
  return window == null
      ? fast
      : '$fast · ${l10n.eatHoursLabel(window.inHours)}';
}

String stageTitle(AppLocalizations l10n, FastingStage s) => switch (s) {
  FastingStage.digesting => l10n.stageDigestingTitle,
  FastingStage.settling => l10n.stageSettlingTitle,
  FastingStage.fasting => l10n.stageFastingTitle,
  FastingStage.deep => l10n.stageDeepTitle,
  FastingStage.extended => l10n.stageExtendedTitle,
};

String stageBody(AppLocalizations l10n, FastingStage s) => switch (s) {
  FastingStage.digesting => l10n.stageDigestingBody,
  FastingStage.settling => l10n.stageSettlingBody,
  FastingStage.fasting => l10n.stageFastingBody,
  FastingStage.deep => l10n.stageDeepBody,
  FastingStage.extended => l10n.stageExtendedBody,
};

String stageRange(AppLocalizations l10n, FastingStage s) => s.toHours == null
    ? l10n.stageFrom(s.fromHours)
    : l10n.stageRange(s.fromHours, s.toHours!);
