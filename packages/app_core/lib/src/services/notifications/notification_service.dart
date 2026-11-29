/// Local notifications (reminders are the #1 driver of daily active users).
///
/// Platform limits handled by implementations:
/// * iOS keeps at most 64 pending notifications per app → [maxPending].
/// * Android 13+ needs the runtime POST_NOTIFICATIONS permission.
/// * Exact alarms need a special permission that Play only grants to alarm
///   apps, so reminders use inexact scheduling (fires within ~minutes).
abstract class NotificationService {
  static const int maxPending = 60;

  Future<void> initialize();

  /// Localized channel name/description shown in Android system settings.
  void setChannelLabels({required String name, required String description});

  Future<bool> requestPermission();

  Future<bool> areEnabled();

  /// Repeats every day at [hour]:[minute] local time.
  Future<void> scheduleDaily({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
  });

  /// Repeats every week on [weekday] (1 = Monday … 7 = Sunday).
  Future<void> scheduleWeekly({
    required int id,
    required int weekday,
    required int hour,
    required int minute,
    required String title,
    required String body,
  });

  Future<void> scheduleOnce({
    required int id,
    required DateTime at,
    required String title,
    required String body,
  });

  Future<void> cancel(int id);

  Future<void> cancelAll();

  Future<Set<int>> pendingIds();
}

class NoopNotificationService implements NotificationService {
  final Set<int> _ids = {};

  @override
  Future<void> initialize() async {}

  @override
  void setChannelLabels({required String name, required String description}) {}

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<bool> areEnabled() async => true;

  @override
  Future<void> scheduleDaily({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async => _ids.add(id);

  @override
  Future<void> scheduleWeekly({
    required int id,
    required int weekday,
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async => _ids.add(id);

  @override
  Future<void> scheduleOnce({
    required int id,
    required DateTime at,
    required String title,
    required String body,
  }) async => _ids.add(id);

  @override
  Future<void> cancel(int id) async => _ids.remove(id);

  @override
  Future<void> cancelAll() async => _ids.clear();

  @override
  Future<Set<int>> pendingIds() async => {..._ids};
}
