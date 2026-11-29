import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';

/// Settings for the "don't break your streak" evening nudge.
final eveningReminderProvider =
    NotifierProvider<EveningReminderNotifier, ({bool enabled, int minutes})>(
      EveningReminderNotifier.new,
    );

class EveningReminderNotifier extends Notifier<({bool enabled, int minutes})> {
  static const _enabledKey = 'evening_enabled';
  static const _minutesKey = 'evening_minutes';

  @override
  ({bool enabled, int minutes}) build() {
    final kv = ref.watch(kvStoreProvider);
    return (
      enabled: kv.getBool(_enabledKey, fallback: true),
      minutes: kv.getInt(_minutesKey) ?? 21 * 60,
    );
  }

  Future<void> setEnabled(bool value) async {
    state = (enabled: value, minutes: state.minutes);
    await ref.read(kvStoreProvider).set(_enabledKey, value);
  }

  Future<void> setMinutes(int minutes) async {
    state = (enabled: state.enabled, minutes: minutes);
    await ref.read(kvStoreProvider).set(_minutesKey, minutes);
  }
}

/// Stable notification id per habit and weekday (0 = daily).
int habitNotificationId(String habitId, int weekday) {
  var hash = 0x811c9dc5;
  for (final unit in habitId.codeUnits) {
    hash = ((hash ^ unit) * 0x01000193) & 0x7fffffff;
  }
  return (hash % 100000) * 10 + weekday;
}

const kEveningIdBase = 1999990;

/// Keeps scheduled notifications in sync with habits, check-ins and
/// settings. Re-syncs (debounced) on every relevant change; the full resync
/// is idempotent, which also repairs state after restores, reinstalls,
/// language or time-zone changes.
final reminderSyncProvider = Provider<void>((ref) {
  Timer? debounce;
  void schedule() {
    debounce?.cancel();
    debounce = Timer(const Duration(milliseconds: 800), () => _sync(ref));
  }

  ref.listen(activeHabitsProvider, (_, _) => schedule());
  ref.listen(habitLogsProvider, (_, _) => schedule());
  ref.listen(eveningReminderProvider, (_, _) => schedule());
  ref.listen(
    settingsProvider.select((s) => s.localeCode),
    (_, _) => schedule(),
  );
  ref.listen(todayProvider, (_, _) => schedule());
  ref.listen(dataRestoredProvider, (_, _) => schedule());
  ref.onDispose(() => debounce?.cancel());
  schedule();
});

Future<void> _sync(Ref ref) async {
  if (!ref.mounted) return;
  final notifications = ref.read(notificationServiceProvider);
  final habits = ref.read(activeHabitsProvider);
  final logs = ref.read(habitLogsProvider).value ?? const {};
  final evening = ref.read(eveningReminderProvider);
  final code =
      ref.read(settingsProvider).localeCode ??
      WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  final l10n = lookupAppLocalizations(
    AppLocalizations.supportedLocales.firstWhere(
      (l) => l.languageCode == code,
      orElse: () => const Locale('en'),
    ),
  );

  await notifications.cancelAll();
  var budget = NotificationService.maxPending - 7; // keep room for evening

  for (final h in habits) {
    final minutes = h.reminderMinutes;
    if (minutes == null) continue;
    final title = '${h.emoji} ${h.name}';
    if (h.everyDay) {
      if (budget-- <= 0) break;
      await notifications.scheduleDaily(
        id: habitNotificationId(h.id, 0),
        hour: minutes ~/ 60,
        minute: minutes % 60,
        title: title,
        body: l10n.reminderBody,
      );
    } else {
      for (final day in h.weekdays) {
        if (budget-- <= 0) break;
        await notifications.scheduleWeekly(
          id: habitNotificationId(h.id, day),
          weekday: day,
          hour: minutes ~/ 60,
          minute: minutes % 60,
          title: title,
          body: l10n.reminderBody,
        );
      }
    }
  }

  if (!evening.enabled || habits.isEmpty) return;
  final now = DateTime.now();
  final today = Dates.today(now);
  for (var offset = 0; offset < 7; offset++) {
    final day = Dates.addDays(today, offset);
    final scheduled = [
      for (final h in habits)
        if (h.isScheduledOn(day)) h,
    ];
    if (scheduled.isEmpty) continue;
    final at = DateTime(
      day.year,
      day.month,
      day.day,
      evening.minutes ~/ 60,
      evening.minutes % 60,
    );
    if (!at.isAfter(now)) continue;
    String body;
    if (offset == 0) {
      final open = scheduled
          .where((h) => (logs[h.id]?[Dates.dayKey(day)] ?? 0) < h.goal)
          .length;
      if (open == 0) continue; // all done today: no nagging
      body = l10n.eveningBodyToday(open);
    } else {
      body = l10n.eveningBodyGeneric;
    }
    await notifications.scheduleOnce(
      id: kEveningIdBase + offset,
      at: at,
      title: l10n.eveningTitle,
      body: body,
    );
  }
}
