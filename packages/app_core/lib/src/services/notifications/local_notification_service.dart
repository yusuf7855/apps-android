import 'package:flutter/foundation.dart';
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

  /// Small monochrome status-bar icon generated into
  /// `android/app/src/main/res/drawable/ic_stat_notify.xml`.
  static const _androidIcon = 'ic_stat_notify';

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
    ),
    iOS: const DarwinNotificationDetails(
      presentAlert: true,
      presentBanner: true,
      presentSound: true,
      presentList: true,
    ),
  );

  @override
  Future<bool> requestPermission() async {
    await initialize();
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final android = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        return await android?.requestNotificationsPermission() ?? false;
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
  Future<bool> areEnabled() async {
    await initialize();
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final android = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        return await android?.areNotificationsEnabled() ?? false;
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
  }) async {
    await initialize();
    if (!_ready) return;
    try {
      await _plugin.zonedSchedule(
        id: id,
        scheduledDate: at,
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: title,
        body: body,
        matchDateTimeComponents: repeat,
      );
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
    final when = tz.TZDateTime.from(at, tz.local);
    if (!when.isAfter(tz.TZDateTime.now(tz.local))) return;
    await _schedule(id: id, at: when, title: title, body: body);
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
