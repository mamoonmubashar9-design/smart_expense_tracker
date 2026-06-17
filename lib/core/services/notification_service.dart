import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  // 🔥 Location variable ko globally track karenge
  static late tz.Location _pakistanLocation;

  static Future<void> init() async {
    // Timezone data load karein
    tz.initializeTimeZones();

    try {
      // Pakistan/Karachi ka permanent instance save karein
      _pakistanLocation = tz.getLocation('Asia/Karachi');
      tz.setLocalLocation(_pakistanLocation);
    } catch (e) {
      debugPrint("Timezone initialization error: $e");
      _pakistanLocation = tz.local; // Fallback
    }

    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        debugPrint("Notification Clicked: ${response.payload}");
      },
    );

    // Request Android 13+ Permissions
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
    _notificationsPlugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    if (androidImplementation != null) {
      await androidImplementation.requestNotificationsPermission();
    }

    // Force hook the absolute reminder
    await forceSchedule9PMLoop();
  }

  static Future<void> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'finance_channel',
      'Finance Alerts',
      channelDescription: 'Notifications regarding your expense tracking and budgets',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
    );
    await _notificationsPlugin.show(id, title, body, const NotificationDetails(android: androidDetails));
  }

  // 🔥 UPDATED: 9:00 PM REMINDER WITH EXACT FIX
  static Future<void> forceSchedule9PMLoop() async {
    try {
      const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'daily_logging_channel',
        'Daily Tracking Reminders',
        channelDescription: 'Daily night reminders to ensure logs are tracked properly',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
      );

      // ⚠️ FIX: tz.local ki jagah fixed location use karein taake emulator par crash na ho
      final tz.TZDateTime now = tz.TZDateTime.now(_pakistanLocation);
      var scheduledTime = tz.TZDateTime(_pakistanLocation, now.year, now.month, now.day, 21, 0, 0); // 21 means 9:00 PM

      // Agar raat ke 9 pehle hi baj chuke hain, to aglay din ke liye set karein
      if (scheduledTime.isBefore(now)) {
        scheduledTime = scheduledTime.add(const Duration(days: 1));
      }

      // Purane schedules clear karein
      await _notificationsPlugin.cancel(1001);

      // System hardware clock handle scheduling
      await _notificationsPlugin.zonedSchedule(
        1001,
        '📝 Log Your Expenses Today!',
        'Keep your budget accurate! Take 1 minute to record today\'s financial cash transactions.',
        scheduledTime,
        NotificationDetails(android: androidDetails),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle, // 👈 App closed hone par bhi chalay ga
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time, // Har roz same time par repeat hoga
      );
      debugPrint("System log: Notification core hooked successfully for 9:00 PM");
    } catch (e) {
      debugPrint("Fallback to background scheduling error: $e");
    }
  }

  static Future<void> showBudgetLimitAlert({
    required String category,
    required double limitAmount,
    required double currentSpent,
  }) async {
    await showNotification(
      id: 999,
      title: '⚠️ Budget Breach Alert!',
      body: 'You crossed your limit in $category! Spent Rs. ${currentSpent.toStringAsFixed(2)} of Rs. ${limitAmount.toStringAsFixed(2)}',
    );
  }
}