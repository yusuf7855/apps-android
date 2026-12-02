import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../utils/log.dart';
import 'notification_service.dart';

class LocalNotificationService implements NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  String _channelName = 'Reminders';
  String _channelDescription = 'Reminders';
  final _taps = StreamController<String>.broadcast();
  bool _launchTaken = false;

  /// Small monochrome status-bar icon generated into
  /// `android/app/src/main/res/drawable/ic_stat_notify.xml`.
  static const _androidIcon = 'ic_stat_notify';

  bool get _android =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  AndroidFlutterLocalNotificationsPlugin? get _androidPlugin => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<void> initialize() async {
    if (_ready) return;
    try {
      tzdata.initializeTimeZones();
      try {
        final local = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(local.identifier));
      } catch (e) {
        Log.d('notifications', 'timezone fallback to UTC: $e');
        tz.setLocalLocation(tz.UTC);
      }
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings(_androidIcon),
          // Permission is requested at a meaningful moment, not on launch.
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: (response) {
          final payload = response.payload;
          if (payload != null && payload.isNotEmpty) _taps.add(payload);
        },
      );
      _ready = true;
    } catch (e, st) {
      Log.e('notifications', e, st);
    }
  }

  @override
  void setChannelLabels({required String name, required String description}) {
    _channelName = name;
    _channelDescription = description;
  }

  NotificationDetails get _details => NotificationDetails(
    android: AndroidNotificationDetails(
      'reminders',
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.high,
      priority: Priority.high,
      icon: _androidIcon,
      category: AndroidNotificationCategory.reminder,
      // Reminders, prayer times and verses: nothing private, so the full
      // text shows on the lock screen too.
      visibility: NotificationVisibility.public,
    ),
    iOS: const DarwinNotificationDetails(
      presentAlert: true,
      presentBanner: true,
      presentSound: true,
      presentList: true,
    ),
  );

  NotificationDetails _detailsFor(AppNotification n) {
    final channel = n.channel;
    final sound = channel?.sound;
    final silent = channel?.silent ?? false;
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channel?.id ?? 'reminders',
        channel?.name ?? _channelName,
        channelDescription: channel?.description ?? _channelDescription,
        importance: Importance.high,
        priority: Priority.high,
        icon: _androidIcon,
        category: AndroidNotificationCategory.reminder,
        visibility: NotificationVisibility.public,
        playSound: !silent,
        enableVibration: !silent,
        sound: sound == null || silent
            ? null
            : RawResourceAndroidNotificationSound(sound),
        subText: n.subtitle,
        styleInformation: n.bigText
            ? BigTextStyleInformation(
                n.body,
                contentTitle: n.title,
                summaryText: n.subtitle,
              )
            : null,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBanner: true,
        presentSound: !silent,
        presentList: true,
        sound: sound == null || silent ? null : '$sound.caf',
        subtitle: n.subtitle,
      ),
    );
  }

  @override
  Future<bool> requestPermission() async {
    await initialize();
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        return await _androidPlugin?.requestNotificationsPermission() ?? false;
      }
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      return await ios?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    } catch (e, st) {
      Log.e('notifications', e, st);
      return false;
    }
  }

  @override
  Future<bool> openSettings() async {
    await initialize();
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        return await _androidPlugin?.openAppNotificationSettings() ?? false;
      }
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      return await ios?.openAppNotificationSettings() ?? false;
    } catch (e, st) {
      Log.e('notifications', e, st);
      return false;
    }
  }

  @override
  Future<bool> areEnabled() async {
    await initialize();
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        return await _androidPlugin?.areNotificationsEnabled() ?? false;
      }
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      final options = await ios?.checkPermissions();
      return options?.isEnabled ?? false;
    } catch (_) {
      return false;
    }
  }

  /// The last answer of the system and when it came: a reschedule of 60
  /// notifications asks once, not 60 times.
  (ExactAlarms, DateTime)? _exactCache;

  @override
  Future<ExactAlarms> exactAlarms() async {
    await initialize();
    if (!_ready) return ExactAlarms.unsupported;
    // iOS delivers scheduled notifications on time.
    if (!_android) return ExactAlarms.allowed;
    final cached = _exactCache;
    if (cached != null &&
        DateTime.now().difference(cached.$2) < const Duration(seconds: 20)) {
      return cached.$1;
    }
    ExactAlarms state;
    try {
      final can = await _androidPlugin?.canScheduleExactNotifications();
      state = (can ?? true) ? ExactAlarms.allowed : ExactAlarms.denied;
    } catch (_) {
      state = ExactAlarms.denied;
    }
    _exactCache = (state, DateTime.now());
    return state;
  }

  @override
  Future<ExactAlarms> requestExactAlarms() async {
    await initialize();
    _exactCache = null;
    if (_android) {
      try {
        await _androidPlugin?.requestExactAlarmsPermission();
      } catch (e, st) {
        Log.e('notifications', e, st);
      }
    }
    return exactAlarms();
  }

  @override
  Stream<String> get taps => _taps.stream;

  @override
  Future<String?> takeLaunchPayload() async {
    if (_launchTaken) return null;
    _launchTaken = true;
    await initialize();
    if (!_ready) return null;
    try {
      final details = await _plugin.getNotificationAppLaunchDetails();
      if (details?.didNotificationLaunchApp != true) return null;
      final payload = details?.notificationResponse?.payload;
      return payload == null || payload.isEmpty ? null : payload;
    } catch (_) {
      return null;
    }
  }

  tz.TZDateTime _nextTime(int hour, int minute, {int? weekday}) {
    final now = tz.TZDateTime.now(tz.local);
    var day = 0;
    while (true) {
      // Rebuild from components (not Duration math) so DST days are correct.
      final candidate = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day + day,
        hour,
        minute,
      );
      final weekdayOk = weekday == null || candidate.weekday == weekday;
      if (weekdayOk && candidate.isAfter(now)) return candidate;
      day++;
    }
  }

  Future<void> _schedule({
    required int id,
    required tz.TZDateTime at,
    required String title,
    required String body,
    DateTimeComponents? repeat,
    NotificationDetails? details,
    AndroidScheduleMode mode = AndroidScheduleMode.inexactAllowWhileIdle,
    String? payload,
  }) async {
    await initialize();
    if (!_ready) return;
    try {
      await _plugin.zonedSchedule(
        id: id,
        scheduledDate: at,
        notificationDetails: details ?? _details,
        androidScheduleMode: mode,
        title: title,
        body: body,
        payload: payload,
        matchDateTimeComponents: repeat,
      );
    } on PlatformException catch (e, st) {
      // The exact-alarm permission can be revoked at any moment: fall back
      // to inexact timing rather than losing the notification.
      if (mode != AndroidScheduleMode.inexactAllowWhileIdle) {
        Log.d('notifications', 'exact alarm refused, inexact: ${e.code}');
        return _schedule(
          id: id,
          at: at,
          title: title,
          body: body,
          repeat: repeat,
          details: details,
          payload: payload,
        );
      }
      Log.e('notifications', e, st);
    } catch (e, st) {
      Log.e('notifications', e, st);
    }
  }

  @override
  Future<void> scheduleDaily({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) => _schedule(
    id: id,
    at: _nextTime(hour, minute),
    title: title,
    body: body,
    repeat: DateTimeComponents.time,
  );

  @override
  Future<void> scheduleWeekly({
    required int id,
    required int weekday,
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) => _schedule(
    id: id,
    at: _nextTime(hour, minute, weekday: weekday),
    title: title,
    body: body,
    repeat: DateTimeComponents.dayOfWeekAndTime,
  );

  @override
  Future<void> scheduleOnce({
    required int id,
    required DateTime at,
    required String title,
    required String body,
  }) async {
    await initialize();
    final when = tz.TZDateTime.from(at, tz.local);
    if (!when.isAfter(tz.TZDateTime.now(tz.local))) return;
    await _schedule(id: id, at: when, title: title, body: body);
  }

  @override
  Future<void> show(AppNotification notification) async {
    await initialize();
    if (!_ready) return;
    try {
      await _plugin.show(
        id: notification.id,
        title: notification.title,
        body: notification.body,
        notificationDetails: _detailsFor(notification),
        payload: notification.payload,
      );
    } catch (e, st) {
      Log.e('notifications', e, st);
    }
  }

  @override
  Future<void> schedule(AppNotification notification) async {
    await initialize();
    final when = tz.TZDateTime.from(notification.at, tz.local);
    if (!when.isAfter(tz.TZDateTime.now(tz.local))) return;
    // Exact alarms on Android only with the permission (otherwise the
    // plugin throws); iOS ignores the mode.
    final exact =
        notification.exact &&
        (!_android || await exactAlarms() == ExactAlarms.allowed);
    await _schedule(
      id: notification.id,
      at: when,
      title: notification.title,
      body: notification.body,
      details: _detailsFor(notification),
      mode: exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      payload: notification.payload,
    );
  }

  @override
  Future<void> cancel(int id) async {
    await initialize();
    if (_ready) await _plugin.cancel(id: id);
  }

  @override
  Future<void> cancelAll() async {
    await initialize();
    if (_ready) await _plugin.cancelAll();
  }

  @override
  Future<Set<int>> pendingIds() async {
    await initialize();
    if (!_ready) return {};
    final pending = await _plugin.pendingNotificationRequests();
    return {for (final p in pending) p.id};
  }
}
