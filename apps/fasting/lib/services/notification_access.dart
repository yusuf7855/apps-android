import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';

/// Whether notifications may show, read again whenever the app comes back
/// to the foreground (they may have been turned off in the system
/// settings meanwhile). `null` until the first read.
final notificationsAllowedProvider =
    AsyncNotifierProvider<NotificationsAllowed, bool>(NotificationsAllowed.new);

class NotificationsAllowed extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    final lifecycle = AppLifecycleListener(
      onResume: () => unawaited(refresh()),
    );
    ref.onDispose(lifecycle.dispose);
    return ref.read(notificationServiceProvider).areEnabled();
  }

  Future<void> refresh() async {
    final allowed = await ref.read(notificationServiceProvider).areEnabled();
    if (ref.mounted) state = AsyncData(allowed);
  }
}

/// KvStore: how many times notifications were asked for and refused.
const kNotificationRefusalsKey = 'fasting_notification_refusals';

/// A permission request answered faster than this never showed a dialog:
/// the system had stopped asking.
const _instantAnswer = Duration(milliseconds: 250);

/// Asks for notifications before the reminder is switched on; true once
/// they are allowed. A refusal keeps the switch off with a word on why;
/// once the phone no longer asks (Android after two refusals, iOS after
/// one, or turned off in the settings) a dialog says where to allow them.
Future<bool> allowNotificationsForReminder(
  BuildContext context,
  WidgetRef ref,
) async {
  final notifications = ref.read(notificationServiceProvider);
  if (await notifications.areEnabled()) return true;
  final kv = ref.read(kvStoreProvider);
  final refusals = kv.getInt(kNotificationRefusalsKey) ?? 0;
  final asking = Stopwatch()..start();
  final granted = await notifications.requestPermission();
  asking.stop();
  unawaited(ref.read(notificationsAllowedProvider.notifier).refresh());
  if (granted) {
    await kv.remove(kNotificationRefusalsKey);
    return true;
  }
  await kv.set(kNotificationRefusalsKey, refusals + 1);
  final blocked = refusals > 0 || asking.elapsed < _instantAnswer;
  ref.track('notification_refused', {'blocked': blocked});
  if (!context.mounted) return false;
  final l10n = AppLocalizations.of(context);
  if (!blocked) {
    showToast(context, l10n.reminderNeedsPermission);
    return false;
  }
  final ios = Theme.of(context).platform == TargetPlatform.iOS;
  await showDialog<void>(
    context: context,
    builder: (c) => AlertDialog(
      icon: const Icon(Icons.notifications_off_rounded),
      title: Text(l10n.notificationsOffTitle),
      content: Text(
        ios
            ? l10n.notificationsOffIos(l10n.appTitle)
            : l10n.notificationsOffAndroid(l10n.appTitle),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(c).pop(),
          child: Text(CoreLocalizations.of(c).commonCancel),
        ),
        FilledButton(
          onPressed: () {
            Navigator.of(c).pop();
            unawaited(notifications.openSettings());
          },
          child: Text(CoreLocalizations.of(c).commonOpenSettings),
        ),
      ],
    ),
  );
  return false;
}
