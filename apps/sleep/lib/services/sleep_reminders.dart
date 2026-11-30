import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';
import '../ui/format.dart';

enum SleepReminder { bedtime, morning }

const kBedtimeIdBase = 630000;
const kMorningIdBase = 631000;

/// How many days ahead reminders are queued.
const kReminderDays = 7;

/// Within this long after "Going to bed", tonight's bedtime reminder is
/// skipped (you are already in bed).
const _asleepWindow = Duration(hours: 12);

@immutable
class PlannedReminder {
  const PlannedReminder(this.kind, this.at);

  final SleepReminder kind;
  final DateTime at;

  @override
  bool operator ==(Object other) =>
      other is PlannedReminder && other.kind == kind && other.at == at;

  @override
  int get hashCode => Object.hash(kind, at);

  @override
  String toString() => 'PlannedReminder($kind, $at)';
}

/// What should be pending right now (pure, unit tested):
/// * a bedtime reminder [SleepProfile.reminderLead] minutes before the
///   target bedtime each evening — skipped tonight once you went to bed;
/// * a morning nudge [kMorningNudgeDelay] minutes after the target wake-up
///   time — skipped today once last night is logged.
///
/// One-off notifications for the next [days] days, re-planned on every app
/// start and change: they stop on their own a week after someone stops
/// using the app.
List<PlannedReminder> planReminders({
  required SleepProfile profile,
  required DateTime now,
  required bool loggedToday,
  DateTime? asleepSince,
  int days = kReminderDays,
}) {
  final today = Dates.today(now);
  final out = <PlannedReminder>[];
  for (var offset = 0; offset < days; offset++) {
    final day = Dates.addDays(today, offset);
    if (profile.morningNudge && !(offset == 0 && loggedToday)) {
      final m = profile.morningNudgeMinutes;
      final at = DateTime(day.year, day.month, day.day, m ~/ 60, m % 60);
      if (at.isAfter(now)) out.add(PlannedReminder(SleepReminder.morning, at));
    }
    if (profile.bedtimeReminder) {
      final at = bedtimeReminderAt(day, profile);
      final inBed =
          asleepSince != null &&
          !asleepSince.isAfter(at) &&
          at.difference(asleepSince) < _asleepWindow;
      if (at.isAfter(now) && !inBed) {
        out.add(PlannedReminder(SleepReminder.bedtime, at));
      }
    }
  }
  out.sort((a, b) => a.at.compareTo(b.at));
  return out;
}

/// The local time of the bedtime reminder for the night that starts on the
/// evening of [day]: [SleepProfile.reminderLead] minutes before the target
/// bedtime. A bedtime after midnight (e.g. 00:30) belongs to the next
/// calendar date. Rebuilt from date components, so 22:30 stays 22:30
/// across daylight-saving changes.
DateTime bedtimeReminderAt(DateTime day, SleepProfile profile) {
  final afterMidnight = profile.bedtimeMinutes < 12 * 60;
  final date = afterMidnight ? Dates.addDays(day, 1) : Dates.dateOnly(day);
  // DateTime normalizes a negative minute (bedtime 00:15, lead 30 →
  // 23:45 the evening before) from the date's components.
  return DateTime(
    date.year,
    date.month,
    date.day,
    0,
    profile.bedtimeMinutes - profile.reminderLead,
  );
}

/// Keeps the scheduled reminders in sync with the settings, the night in
/// progress, last night's log, the language and restores (debounced).
final sleepReminderSyncProvider = Provider<void>((ref) {
  Timer? debounce;
  void schedule() {
    debounce?.cancel();
    debounce = Timer(const Duration(milliseconds: 500), () => _sync(ref));
  }

  ref.listen(profileProvider, (_, _) => schedule());
  ref.listen(openNightProvider.select((n) => n?.bedtime), (_, _) => schedule());
  ref.listen(lastNightProvider.select((n) => n != null), (_, _) => schedule());
  ref.listen(todayProvider, (_, _) => schedule());
  ref.listen(
    settingsProvider.select((s) => s.localeCode),
    (_, _) => schedule(),
  );
  ref.listen(dataRestoredProvider, (_, _) => schedule());
  ref.onDispose(() => debounce?.cancel());
  schedule();
});

Future<void> _sync(Ref ref) async {
  if (!ref.mounted) return;
  final notifications = ref.read(notificationServiceProvider);
  final code =
      ref.read(settingsProvider).localeCode ??
      WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  final locale = AppLocalizations.supportedLocales.firstWhere(
    (l) => l.languageCode == code,
    orElse: () => const Locale('en'),
  );
  final l10n = lookupAppLocalizations(locale);
  final profile = ref.read(profileProvider);
  final plan = planReminders(
    profile: profile,
    now: DateTime.now(),
    loggedToday: ref.read(lastNightProvider) != null,
    asleepSince: ref.read(openNightProvider)?.bedtime,
  );
  final bedtimeBodies = [
    l10n.bedtimeBody1,
    l10n.bedtimeBody2,
    l10n.bedtimeBody3,
  ];
  final morningBodies = [l10n.morningBody1, l10n.morningBody2];
  final bedtime = formatClockMinutes(
    profile.bedtimeMinutes,
    locale.languageCode,
  );
  await notifications.cancelAll();
  var bed = 0;
  var morning = 0;
  for (final r in plan) {
    switch (r.kind) {
      case SleepReminder.bedtime:
        await notifications.scheduleOnce(
          id: kBedtimeIdBase + bed++,
          at: r.at,
          title: profile.reminderLead == 0
              ? l10n.bedtimeNowTitle
              : l10n.bedtimeTitle(profile.reminderLead),
          body:
              '${l10n.bedtimeAt(bedtime)} '
              '${bedtimeBodies[r.at.day % bedtimeBodies.length]}',
        );
      case SleepReminder.morning:
        await notifications.scheduleOnce(
          id: kMorningIdBase + morning++,
          at: r.at,
          title: l10n.morningTitle,
          body: morningBodies[r.at.day % morningBodies.length],
        );
    }
  }
}
