import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';

const kReminderIdBase = 530000;

/// How many days ahead reminders are queued.
const kReminderDays = 7;

/// When the evening "log today's spending" reminder should fire (pure,
/// unit tested): at the chosen local time on each of the next [days] days,
/// skipping today once something was logged for today or the time has
/// passed. Wall-clock times are rebuilt per day, so 21:00 stays 21:00
/// across daylight-saving changes. One-off notifications re-planned on
/// every start: they stop by themselves a week after the app goes unused.
List<DateTime> planReminders({
  required BudgetProfile profile,
  required DateTime now,
  required bool loggedToday,
  int days = kReminderDays,
}) {
  if (!profile.reminderOn) return const [];
  final today = Dates.today(now);
  final hour = profile.reminderMinutes ~/ 60;
  final minute = profile.reminderMinutes % 60;
  return [
    for (var offset = 0; offset < days; offset++)
      if (offset > 0 || !loggedToday)
        Dates.addDays(today, offset).copyWith(hour: hour, minute: minute),
  ].where((at) => at.isAfter(now)).toList();
}

/// KvStore flag: the first-run reminder check has been done.
const kReminderOfferedKey = 'budget_reminder_offered';

/// The evening reminder is off by default. Onboarding ends by asking for
/// notifications: whoever allows them there (first session) gets the
/// reminder switched on; everyone else turns it on in the settings.
final reminderAfterOnboardingProvider = FutureProvider<void>((ref) async {
  final kv = ref.read(kvStoreProvider);
  if (kv.getBool(kReminderOfferedKey)) return;
  await kv.set(kReminderOfferedKey, true);
  if (ref.read(sessionTrackerProvider).sessionCount > 1) return;
  if (!await ref.read(notificationServiceProvider).areEnabled()) return;
  final repo = ref.read(budgetRepositoryProvider);
  final profile = await repo.readProfile();
  if (profile.reminderOn) return;
  await repo.saveProfile(profile.copyWith(reminderOn: true));
  unawaited(
    ref.read(analyticsProvider).log('reminder_toggle', {
      'on': true,
      'source': 'onboarding',
    }),
  );
});

/// Something was logged for today (an expense or income).
final loggedTodayProvider = Provider<bool>((ref) {
  final key = Dates.dayKey(ref.watch(todayProvider));
  return ref.watch(allEntriesProvider).any((e) => e.dayKey == key);
});

/// Keeps the scheduled reminders in sync with the setting, today's
/// entries, the language and restores (debounced).
final budgetReminderSyncProvider = Provider<void>((ref) {
  Timer? debounce;
  void schedule() {
    debounce?.cancel();
    debounce = Timer(const Duration(milliseconds: 500), () => _sync(ref));
  }

  ref.listen(
    profileProvider.select((p) => (p.reminderOn, p.reminderMinutes)),
    (_, _) => schedule(),
  );
  ref.listen(loggedTodayProvider, (_, _) => schedule());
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
    profile: ref.read(profileProvider),
    now: DateTime.now(),
    loggedToday: ref.read(loggedTodayProvider),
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
