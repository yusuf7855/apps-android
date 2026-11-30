import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';

const kReminderIdBase = 520000;

/// How many days ahead reminders are queued.
const kReminderDays = 7;

/// When the daily check-in reminder should fire (pure, unit tested): at the
/// chosen local time on each of the next [days] days, skipping today once
/// there is a check-in or the time has passed. Wall-clock times are rebuilt
/// per day, so 20:00 stays 20:00 across daylight-saving changes. One-off
/// notifications re-planned on every app start: they stop on their own a
/// week after someone stops using the app.
List<DateTime> planReminders({
  required MoodProfile profile,
  required DateTime now,
  required bool checkedInToday,
  int days = kReminderDays,
}) {
  if (!profile.reminderOn) return const [];
  final today = Dates.today(now);
  final hour = profile.reminderMinutes ~/ 60;
  final minute = profile.reminderMinutes % 60;
  return [
    for (var offset = 0; offset < days; offset++)
      if (offset > 0 || !checkedInToday)
        Dates.addDays(today, offset).copyWith(hour: hour, minute: minute),
  ].where((at) => at.isAfter(now)).toList();
}

/// Keeps the scheduled reminders in sync with the setting, today's
/// check-ins, the language and restores (debounced).
final moodReminderSyncProvider = Provider<void>((ref) {
  Timer? debounce;
  void schedule() {
    debounce?.cancel();
    debounce = Timer(const Duration(milliseconds: 500), () => _sync(ref));
  }

  ref.listen(currentProfileProvider, (_, _) => schedule());
  ref.listen(
    todayEntriesProvider.select((list) => list.isNotEmpty),
    (_, _) => schedule(),
  );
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
  final l10n = lookupAppLocalizations(
    AppLocalizations.supportedLocales.firstWhere(
      (l) => l.languageCode == code,
      orElse: () => const Locale('en'),
    ),
  );
  final times = planReminders(
    profile: ref.read(currentProfileProvider),
    now: DateTime.now(),
    checkedInToday: ref.read(todayEntriesProvider).isNotEmpty,
  );
  final bodies = [l10n.reminderBody1, l10n.reminderBody2, l10n.reminderBody3];
  await notifications.cancelAll();
  for (final (i, at) in times.indexed) {
    await notifications.scheduleOnce(
      id: kReminderIdBase + i,
      at: at,
      title: l10n.reminderTitle,
      body: bodies[at.day % bodies.length],
    );
  }
}
