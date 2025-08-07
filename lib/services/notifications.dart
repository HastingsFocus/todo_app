import 'dart:io';

import 'package:android_intent_plus/android_intent.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
  FlutterLocalNotificationsPlugin();

  // Platform channel name must match Kotlin MainActivity
  static const MethodChannel _platform = MethodChannel('com.example.wetry/alarms');

  /// Call this once at app startup (before scheduling notifications).
  static Future<void> init({bool openSettingsIfNeeded = true}) async {
    // Initialize timezone DB
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Africa/Blantyre'));

    // Android initialization
    const AndroidInitializationSettings androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS initialization
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (kDebugMode) {
          print('Notification tapped. payload: ${response.payload}');
        }
      },
    );

    // Request runtime notification permission on Android 13+ (POST_NOTIFICATIONS)
    if (Platform.isAndroid) {
      await _requestNotificationPermission();
    }

    // Check exact alarm availability on Android (API 31+). If not allowed,
    // optionally open the Exact Alarm settings to let the user enable it.
    if (Platform.isAndroid && openSettingsIfNeeded) {
      try {
        final bool canSchedule = await _canScheduleExactAlarms();
        if (!canSchedule) {
          if (kDebugMode) print('Exact alarms are NOT allowed. Opening settings...');
          await openExactAlarmSettings();
        } else {
          if (kDebugMode) print('Exact alarms allowed.');
        }
      } catch (e) {
        if (kDebugMode) print('Error checking exact alarms: $e');
        // ignore errors - don't want init to fail
      }
    }
  }

  /// Requests POST_NOTIFICATIONS permission on Android 13+.
  static Future<void> _requestNotificationPermission() async {
    if (!Platform.isAndroid) return;
    final status = await Permission.notification.status;
    if (status.isGranted) {
      if (kDebugMode) print('Standard notification permission is granted.');
      return;
    }
    if (kDebugMode) print('Requesting standard notification permission...');
    await Permission.notification.request();
  }

  /// Calls platform channel to check AlarmManager.canScheduleExactAlarms()
  static Future<bool> _canScheduleExactAlarms() async {
    try {
      final result = await _platform.invokeMethod<bool>('canScheduleExactAlarms');
      return result ?? false;
    } on PlatformException catch (e) {
      if (kDebugMode) print('PlatformException: ${e.message}');
      return false;
    } catch (e) {
      if (kDebugMode) print('Unknown error: $e');
      return false;
    }
  }

  /// Open exact-alarm settings (or fallback to app details).
  static Future<void> openExactAlarmSettings() async {
    if (!Platform.isAndroid) return;
    const packageName = 'com.example.wetry'; // change if your appId differs

    // Try the direct action
    final intent = AndroidIntent(
      action: 'android.settings.REQUEST_SCHEDULE_EXACT_ALARM',
    );
    try {
      await intent.launch();
      return;
    } catch (e) {
      if (kDebugMode) print('REQUEST_SCHEDULE_EXACT_ALARM not available: $e');
    }

    // Fallback: open app details settings
    final fallback = AndroidIntent(
      action: 'android.settings.APPLICATION_DETAILS_SETTINGS',
      data: 'package:$packageName',
    );
    await fallback.launch();
  }

  /// Schedule a notification at [scheduledTime]
  static Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    String? payload,
  }) async {
    // --- IMPORTANT DEBUGGING STEP ---
    // This will print the exact time to your console.
    // Check if this message appears and if the time is in the future.
    if (kDebugMode) {
      print('SCHEDULING NOTIFICATION >> ID: $id, Title: $title, Time: $scheduledTime');
    }

    const androidDetails = AndroidNotificationDetails(
      'task_channel',
      'Task Notifications',
      channelDescription: 'Reminders for due tasks',
      importance: Importance.max,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails();

    final details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    try {
      await _notificationsPlugin.zonedSchedule(
        id,
        title,
        body,
        tz.TZDateTime.from(scheduledTime, tz.local),
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
        UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.dateAndTime,
        payload: payload,
      );
    } on PlatformException catch (e) {
      if (kDebugMode) print('PlatformException scheduling notification: ${e.message}');
      rethrow;
    }
  }

  // Cancel helpers
  static Future<void> cancel(int id) => _notificationsPlugin.cancel(id);
  static Future<void> cancelAll() => _notificationsPlugin.cancelAll();
}