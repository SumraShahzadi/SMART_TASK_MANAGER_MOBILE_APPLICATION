import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_10.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    // 1. Initialize timezone databases
    tz.initializeTimeZones();

    // 2. Android notification icon configuration
    const AndroidInitializationSettings android =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings =
        InitializationSettings(android: android);

    await notificationsPlugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (NotificationResponse details) {
        // Handle tapping notification in background/foreground
      },
    );

    // 3. Request runtime notification permissions on Android 13+ (SDK 33+)
    await notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    // 4. Setup repeating daily reminder summary
    await scheduleDailyReminder();
  }

  // 🔹 Zoned Scheduling for Task Due Dates
  static Future<void> scheduleNotification(DateTime dueDate, String title) async {
    final now = DateTime.now();
    if (dueDate.isBefore(now)) return; // skip if due date is in the past

    // Convert local DateTime to TZDateTime timezone format
    final tzScheduleTime = tz.TZDateTime.from(dueDate, tz.local);

    await notificationsPlugin.zonedSchedule(
      title.hashCode, // unique integer ID derived from title string
      "Task Reminder!",
      "Your task '$title' is due now!",
      tzScheduleTime,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'tasks_channel',
          'Task Due Reminders',
          channelDescription: 'Fires alerts when specific task deadlines are met.',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
        ),
      ),
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  // 🔹 Repeating Zoned Scheduling for Daily Briefings at 9:00 AM
  static Future<void> scheduleDailyReminder() async {
    try {
      final now = tz.TZDateTime.now(tz.local);
      var scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, 9, 0, 0);

      // If it is already past 9:00 AM today, schedule the first instance for tomorrow
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      await notificationsPlugin.zonedSchedule(
        999, // permanent ID for daily notification
        "Morning Productivity Brief",
        "Rise and shine! 🚀 Open the app to view your planned goals for today.",
        scheduledDate,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'daily_channel',
            'Daily Briefings',
            channelDescription: 'Fires repeating morning checklists summary every day.',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
        ),
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time, // repeat daily at 9:00 AM!
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    } catch (_) {
      // Prevent crash on unsupported platforms or during initial setup
    }
  }

  // 🔹 Clear a scheduled task reminder
  static Future<void> cancelNotification(int id) async {
    await notificationsPlugin.cancel(id);
  }
}