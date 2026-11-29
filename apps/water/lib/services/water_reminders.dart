import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';

const _idBase = 300000;

/// Schedules one-off reminders for today (remaining slots, skipped once the
/// goal is reached) and the next two days. Re-synced on every change and on
/// app start, so reminders stop automatically if the app is abandoned —
/// no spamming users who left, which protects store ratings.
final waterReminderSyncProvider = Provider<void>((ref) {
  Timer? debounce;
  void schedule() {
    debounce?.cancel();
    debounce = Timer(const Duration(milliseconds: 800), () => _sync(ref));
  }

  ref.listen(currentProfileProvider, (_, _) => schedule());
  ref.listen(todayTotalProvider, (_, _) => schedule());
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
  final profile = ref.read(currentProfileProvider);
  final total = ref.read(todayTotalProvider);
  final code =
      ref.read(settingsProvider).localeCode ??
      WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  final locale = AppLocalizations.supportedLocales.firstWhere(
    (l) => l.languageCode == code,
    orElse: () => const Locale('en'),
  );
  final l10n = lookupAppLocalizations(locale);

  await notifications.cancelAll();
  if (!profile.remindersEnabled) return;

  final now = DateTime.now();
  final today = Dates.today(now);
  final bodies = [l10n.reminder1, l10n.reminder2, l10n.reminder3];
  var n = 0;
  for (var offset = 0; offset < 3; offset++) {
    if (offset == 0 && total >= profile.goalMl) continue;
    final day = Dates.addDays(today, offset);
    for (final minutes in profile.reminderTimes()) {
      final at = DateTime(
        day.year,
        day.month,
        day.day,
        minutes ~/ 60,
        minutes % 60,
      );
      if (!at.isAfter(now)) continue;
      if (n >= NotificationService.maxPending) return;
      final body = offset == 0
          ? l10n.reminderRemaining(
              formatVolume(
                profile.goalMl - total,
                profile.unit,
                locale.toLanguageTag(),
              ),
            )
          : bodies[n % bodies.length];
      await notifications.scheduleOnce(
        id: _idBase + n,
        at: at,
        title: l10n.reminderTitle,
        body: body,
      );
      n++;
    }
  }
}
