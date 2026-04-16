import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._init();
  NotificationService._init();

  final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (details) {
        debugPrint('Notification tapped: ${details.payload}');
      },
    );
  }

  Future<void> showTaskAddedNotification({
    required int id,
    required String title,
    required String dueDate,
    required String dueTime,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'task_added_channel',
      'Task Added',
      channelDescription: 'when new task added',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );

    await _plugin.show(
      id,
      '✅ New task added successfully!',
      '"$title" — Due: $dueDate ${dueTime.isNotEmpty ? "at $dueTime" : ""}',
      const NotificationDetails(android: androidDetails),
    );
  }

  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    if (scheduledDate.isBefore(DateTime.now())) return;

    // Delay calculate karo
    final delay = scheduledDate.difference(DateTime.now());

    // Future mein notification show karo
    Future.delayed(delay, () async {
      const androidDetails = AndroidNotificationDetails(
        'task_reminder_channel',
        'Task Reminders',
        channelDescription: 'Scheduled task reminders',
        importance: Importance.max,
        priority: Priority.max,
        playSound: true,
        enableVibration: true,
      );

      await _plugin.show(
        id + 1000,
        '⏰ Task Reminder!',
        '"$title" — $body',
        const NotificationDetails(android: androidDetails),
      );
    });
  }

  Future<void> cancelNotification(int id) async {
    await _plugin.cancel(id);
  }

  Future<void> cancelAllNotifications() async {
    await _plugin.cancelAll();
  }
}