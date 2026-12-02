import 'dart:async';

import 'package:flutter/foundation.dart';

/// Local notifications (reminders are the #1 driver of daily active users).
///
/// Platform limits handled by implementations:
/// * iOS keeps at most 64 pending notifications per app → [maxPending].
/// * Android 13+ needs the runtime POST_NOTIFICATIONS permission.
/// * Exact alarms need a special permission (`SCHEDULE_EXACT_ALARM`, which
///   Android 14+ no longer grants by default), so reminders use inexact
///   scheduling (fires within ~minutes). Apps whose notifications must be
///   on the minute (prayer times) opt in per notification with
///   [AppNotification.exact]; without the permission those fall back to
///   inexact timing, see [exactAlarms].
abstract class NotificationService {
  static const int maxPending = 60;

  Future<void> initialize();

  /// Localized channel name/description shown in Android system settings.
  void setChannelLabels({required String name, required String description});

  Future<bool> requestPermission();

  Future<bool> areEnabled();

  /// Opens the system's notification settings for this app — the only way
  /// back once the user refused and the system stopped asking. Returns
  /// whether a settings screen could be shown.
  Future<bool> openSettings();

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

  /// Schedules one [notification] with its own channel, sound, style and
  /// timing. A notification in the past is dropped; the same id replaces
  /// what was pending under it.
  Future<void> schedule(AppNotification notification);

  /// Posts [notification] right now (its `at` is ignored), replacing any
  /// shown notification with the same id.
  Future<void> show(AppNotification notification);

  /// Whether [AppNotification.exact] notifications can fire on the minute.
  Future<ExactAlarms> exactAlarms();

  /// Asks for exact alarms: on Android 12+ this opens the system's
  /// "Alarms & reminders" page for the app (there is no dialog). Returns
  /// the state after the user comes back.
  Future<ExactAlarms> requestExactAlarms();

  /// Payloads of notifications the user taps while the app is running.
  Stream<String> get taps;

  /// The payload of the notification that launched the app, handed out
  /// once (later calls return `null`).
  Future<String?> takeLaunchPayload();

  Future<void> cancel(int id);

  Future<void> cancelAll();

  Future<Set<int>> pendingIds();
}

/// Can [AppNotification.exact] notifications fire on the minute?
enum ExactAlarms {
  /// Yes: iOS, Android 11 and older, or the user allowed alarms.
  allowed,

  /// Android 12+ without the "Alarms & reminders" permission: exact
  /// notifications are scheduled inexactly and may come minutes late.
  denied,

  /// Nothing is scheduled at all (web, tests).
  unsupported,
}

/// An Android notification channel. Sound and importance belong to the
/// channel on Android 8+ and cannot change once it exists, so a channel
/// with a different sound needs a different [id].
@immutable
class NotificationChannel {
  const NotificationChannel({
    required this.id,
    required this.name,
    required this.description,
    this.sound,
    this.silent = false,
  });

  final String id;

  /// Shown in the system's notification settings (localized).
  final String name;
  final String description;

  /// Custom sound: `res/raw/<sound>.*` on Android, `<sound>.caf` in the iOS
  /// bundle. `null` plays the system's default sound.
  final String? sound;

  /// No sound and no vibration (the notification still shows).
  final bool silent;

  @override
  bool operator ==(Object other) =>
      other is NotificationChannel &&
      other.id == id &&
      other.name == name &&
      other.description == description &&
      other.sound == sound &&
      other.silent == silent;

  @override
  int get hashCode => Object.hash(id, name, description, sound, silent);
}

/// One notification for [NotificationService.schedule].
@immutable
class AppNotification {
  const AppNotification({
    required this.id,
    required this.at,
    required this.title,
    required this.body,
    this.channel,
    this.exact = false,
    this.bigText = false,
    this.subtitle,
    this.payload,
  });

  final int id;
  final DateTime at;
  final String title;
  final String body;

  /// `null` = the core's default reminders channel.
  final NotificationChannel? channel;

  /// Fire on the minute (Android: an exact alarm that also fires in
  /// Doze). Falls back to inexact timing without the permission.
  final bool exact;

  /// Long body that expands (Android BigTextStyle; iOS always expands).
  final bool bigText;

  /// iOS subtitle line / Android sub text.
  final String? subtitle;

  /// Handed back through [NotificationService.taps] when tapped.
  final String? payload;

  @override
  bool operator ==(Object other) =>
      other is AppNotification &&
      other.id == id &&
      other.at == at &&
      other.title == title &&
      other.body == body &&
      other.channel == channel &&
      other.exact == exact &&
      other.bigText == bigText &&
      other.subtitle == subtitle &&
      other.payload == payload;

  @override
  int get hashCode => Object.hash(
    id,
    at,
    title,
    body,
    channel,
    exact,
    bigText,
    subtitle,
    payload,
  );

  @override
  String toString() => 'AppNotification($id, $at, $title)';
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
  Future<bool> openSettings() async => false;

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
  Future<void> schedule(AppNotification notification) async =>
      _ids.add(notification.id);

  /// Notifications posted with [show], oldest first.
  final List<AppNotification> shown = [];

  @override
  Future<void> show(AppNotification notification) async =>
      shown.add(notification);

  @override
  Future<ExactAlarms> exactAlarms() async => ExactAlarms.unsupported;

  @override
  Future<ExactAlarms> requestExactAlarms() async => ExactAlarms.unsupported;

  @override
  Stream<String> get taps => const Stream.empty();

  @override
  Future<String?> takeLaunchPayload() async => null;

  @override
  Future<void> cancel(int id) async => _ids.remove(id);

  @override
  Future<void> cancelAll() async => _ids.clear();

  @override
  Future<Set<int>> pendingIds() async => {..._ids};
}

/// A notification service for tests: remembers every [AppNotification]
/// (one-off and repeating reminders too, as notifications at their first
/// time), lets a test set the exact-alarm state and simulate taps.
class FakeNotificationService extends NoopNotificationService {
  FakeNotificationService({
    this.enabled = true,
    this.grantOnRequest = true,
    this.exact = ExactAlarms.allowed,
    this.grantExactOnRequest = true,
    this.launchPayload,
  });

  /// What [areEnabled] reports.
  bool enabled;

  /// Whether [requestPermission] turns [enabled] on.
  bool grantOnRequest;

  /// How many times [requestPermission] was called.
  int permissionRequests = 0;

  /// How many times [openSettings] was called.
  int settingsOpened = 0;

  @override
  Future<bool> openSettings() async {
    settingsOpened++;
    return true;
  }

  /// What [exactAlarms] reports.
  ExactAlarms exact;

  /// Whether [requestExactAlarms] turns [exact] into allowed.
  bool grantExactOnRequest;

  /// Handed out once by [takeLaunchPayload].
  String? launchPayload;

  /// Pending notifications by id.
  final Map<int, AppNotification> pending = {};

  /// How many times [requestExactAlarms] was called.
  int exactRequests = 0;

  final _taps = StreamController<String>.broadcast();

  /// Simulates the user tapping a notification with [payload].
  void tap(String payload) => _taps.add(payload);

  @override
  Future<void> scheduleOnce({
    required int id,
    required DateTime at,
    required String title,
    required String body,
  }) async {
    pending[id] = AppNotification(id: id, at: at, title: title, body: body);
    await super.scheduleOnce(id: id, at: at, title: title, body: body);
  }

  @override
  Future<void> schedule(AppNotification notification) async {
    pending[notification.id] = notification;
    await super.schedule(notification);
  }

  @override
  Future<bool> areEnabled() async => enabled;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    if (grantOnRequest) enabled = true;
    return enabled;
  }

  @override
  Future<ExactAlarms> exactAlarms() async => exact;

  @override
  Future<ExactAlarms> requestExactAlarms() async {
    exactRequests++;
    if (grantExactOnRequest) exact = ExactAlarms.allowed;
    return exact;
  }

  @override
  Stream<String> get taps => _taps.stream;

  @override
  Future<String?> takeLaunchPayload() async {
    final payload = launchPayload;
    launchPayload = null;
    return payload;
  }

  @override
  Future<void> cancel(int id) async {
    pending.remove(id);
    await super.cancel(id);
  }

  @override
  Future<void> cancelAll() async {
    pending.clear();
    await super.cancelAll();
  }
}
