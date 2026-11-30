import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Notification permission and exact-alarm state, re-read when the app
/// comes back to the foreground (the user may have changed them in the
/// system settings).
@immutable
class NotificationAccess {
  const NotificationAccess({required this.enabled, required this.exact});

  final bool enabled;
  final ExactAlarms exact;

  /// Android 12+ without "Alarms & reminders": times may come late.
  bool get exactDenied => exact == ExactAlarms.denied;
}

final notificationAccessProvider =
    AsyncNotifierProvider<NotificationAccessNotifier, NotificationAccess>(
      NotificationAccessNotifier.new,
    );

class NotificationAccessNotifier extends AsyncNotifier<NotificationAccess> {
  @override
  Future<NotificationAccess> build() async {
    final lifecycle = AppLifecycleListener(
      onResume: () => unawaited(refresh()),
    );
    ref.onDispose(lifecycle.dispose);
    return _read();
  }

  Future<NotificationAccess> _read() async {
    final svc = ref.read(notificationServiceProvider);
    return NotificationAccess(
      enabled: await svc.areEnabled(),
      exact: await svc.exactAlarms(),
    );
  }

  Future<void> refresh() async {
    final next = await _read();
    if (ref.mounted) state = AsyncData(next);
  }

  void _log(String name, Map<String, Object?> props) =>
      unawaited(ref.read(analyticsProvider).log(name, props));

  /// Asks for notifications (the system dialog); true when granted.
  Future<bool> requestNotifications() async {
    final granted = await ref
        .read(notificationServiceProvider)
        .requestPermission();
    _log('notification_permission', {'granted': granted});
    await refresh();
    return granted;
  }

  /// Opens "Alarms & reminders" (Android 12+); true when allowed.
  Future<bool> requestExact() async {
    final state = await ref
        .read(notificationServiceProvider)
        .requestExactAlarms();
    final allowed = state == ExactAlarms.allowed;
    _log('exact_alarm_request', {'allowed': allowed});
    await refresh();
    return allowed;
  }
}

/// One-time cards the user dismissed (KvStore, device-only).
abstract final class Dismissed {
  static const notifications = 'card_notifications_dismissed';
  static const exact = 'card_exact_dismissed';
}
