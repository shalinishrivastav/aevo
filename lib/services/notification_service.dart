import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:flutter/foundation.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    tzdata.initializeTimeZones();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    const initSettings =
        InitializationSettings(android: androidInit, iOS: iosInit);

    await _plugin.initialize(initSettings);

    // Request notification permissions (no exact alarm permission)
    await _requestPermissions();

    _initialized = true;
  }

  Future<void> _requestPermissions() async {
    // Request Android notification permissions only
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduleAt,
  }) async {
    if (!_initialized) await init();

    const androidDetails = AndroidNotificationDetails(
      'aevo_channel',
      'Reminders',
      channelDescription: 'Task and meeting reminders',
      importance: Importance.max,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails();
    const details =
        NotificationDetails(android: androidDetails, iOS: iosDetails);

    final tzTime = tz.TZDateTime.from(scheduleAt, tz.local);

    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        tzTime,
        details,
        // Use inexact scheduling to avoid exact alarm special permission
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.dateAndTime,
      );
    } catch (e) {
      if (kDebugMode) {
        print('Notification schedule error: $e');
      }
    }
  }

  // Repeating every N minutes/hours/days using Android exact while idle.
  Future<void> scheduleRepeating({
    required int id,
    required String title,
    required String body,
    required Duration interval,
    DateTime? startAt,
  }) async {
    if (!_initialized) await init();

    final first = startAt ?? DateTime.now().add(const Duration(minutes: 1));
    final tzFirst = tz.TZDateTime.from(first, tz.local);

    const androidDetails = AndroidNotificationDetails(
      'aevo_channel',
      'Reminders',
      channelDescription: 'Task and meeting reminders',
      importance: Importance.max,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails();
    const details =
        NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tzFirst,
      details,
      // Use inexact scheduling to avoid exact alarm special permission
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: null,
      payload: 'repeat:${interval.inMinutes}',
    );

    // For simple repeating we re-schedule externally after firing; providers can call again
  }

  Future<void> scheduleForTask({
    required int id,
    required String title,
    String body = 'Task reminder',
    required DateTime when,
  }) =>
      scheduleNotification(id: id, title: title, body: body, scheduleAt: when);

  Future<void> scheduleForMeeting({
    required int id,
    required String title,
    String body = 'Meeting reminder',
    required DateTime when,
  }) =>
      scheduleNotification(id: id, title: title, body: body, scheduleAt: when);

  Future<void> scheduleForTodo({
    required int id,
    required String title,
    String body = 'To‑Do reminder',
    required DateTime when,
  }) =>
      scheduleNotification(id: id, title: title, body: body, scheduleAt: when);

  Future<void> cancel(int id) async {
    if (!_initialized) await init();
    await _plugin.cancel(id);
  }

  Future<void> cancelAll() async {
    if (!_initialized) await init();
    await _plugin.cancelAll();
  }
}
