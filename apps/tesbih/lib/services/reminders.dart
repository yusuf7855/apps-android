import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import '../state/providers.dart';

/// The app's only notification: the daily reminder.
const kReminderId = 610001;

/// KvStore flag: the first-run reminder check has been done.
const kReminderOfferedKey = 'tesbih_reminder_offered';

/// The daily reminder is off by default. Onboarding ends by asking for
/// notifications: whoever allows them there (first session) gets the
/// reminder switched on; everyone else turns it on in the settings.
final reminderAfterOnboardingProvider = FutureProvider<void>((ref) async {
  final kv = ref.read(kvStoreProvider);
  if (kv.getBool(kReminderOfferedKey)) return;
  await kv.set(kReminderOfferedKey, true);
  if (ref.read(sessionTrackerProvider).sessionCount > 1) return;
  if (!await ref.read(notificationServiceProvider).areEnabled()) return;
  final repo = ref.read(tesbihRepositoryProvider);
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

/// Keeps the daily reminder in sync with the setting, its time, the
/// language and restores (debounced): `scheduleDaily` when on, cancelled
/// when off.
final reminderSyncProvider = Provider<void>((ref) {
  Timer? debounce;
  void schedule() {
    debounce?.cancel();
    debounce = Timer(const Duration(milliseconds: 500), () => _sync(ref));
  }

  ref.listen(
    profileProvider.select((p) => (p.reminderOn, p.reminderMinutes)),
    (_, _) => schedule(),
  );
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
  // Until the profile has loaded, the default (off) would cancel a
  // reminder that is on.
  if (!ref.read(profileStreamProvider).hasValue) return;
  final notifications = ref.read(notificationServiceProvider);
  final profile = ref.read(profileProvider);
  if (!profile.reminderOn) {
    await notifications.cancel(kReminderId);
    return;
  }
  final code =
      ref.read(settingsProvider).localeCode ??
      WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  final l10n = lookupAppLocalizations(
    AppLocalizations.supportedLocales.firstWhere(
      (l) => l.languageCode == code,
      orElse: () => const Locale('en'),
    ),
  );
  await notifications.scheduleDaily(
    id: kReminderId,
    hour: profile.reminderMinutes ~/ 60,
    minute: profile.reminderMinutes % 60,
    title: l10n.reminderTitle,
    body: l10n.reminderBody,
  );
}
