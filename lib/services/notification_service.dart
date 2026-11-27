import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Abstract local reminder interface so tests can inject a no-op implementation.
abstract class ReminderScheduler {
  Future<void> initialize();
  Future<void> syncDailyReminder({
    required bool enabled,
    required int hour,
    required int minute,
  });
  Future<void> cancelAll();
}

/// Local notification wrapper using [FlutterLocalNotificationsPlugin].
class NotificationService implements ReminderScheduler {
  NotificationService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const int _dailyReminderId = 1001;
  static const String _channelId = 'mealplan_reminders';
  static const String _channelName = 'Meal Prep Reminders';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    try {
      tz_data.initializeTimeZones();
      const AndroidInitializationSettings androidInit =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const InitializationSettings settings = InitializationSettings(
        android: androidInit,
      );
      await _plugin.initialize(settings);
      _initialized = true;
    } catch (e) {
      debugPrint('NotificationService init skipped: $e');
    }
  }

  @override
  Future<void> syncDailyReminder({
    required bool enabled,
    required int hour,
    required int minute,
  }) async {
    if (!enabled) {
      await cancelAll();
      return;
    }
    await initialize();
    if (!_initialized) return;

    try {
      final tz.TZDateTime scheduled = _nextInstanceOfTime(hour, minute);
      const NotificationDetails details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: 'Daily reminders to review your planned meals',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      );
      await _plugin.zonedSchedule(
        _dailyReminderId,
        'MealPlan Reminder',
        'Check today\'s planned meals and grocery list.',
        scheduled,
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e) {
      debugPrint('NotificationService schedule skipped: $e');
    }
  }

  @override
  Future<void> cancelAll() async {
    try {
      if (_initialized) {
        await _plugin.cancelAll();
      }
    } catch (e) {
      debugPrint('NotificationService cancel skipped: $e');
    }
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}

/// No-op reminder scheduler used in widget tests and headless environments.
class NoOpReminderScheduler implements ReminderScheduler {
  bool lastEnabled = false;
  int? lastHour;
  int? lastMinute;
  int cancelCount = 0;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> syncDailyReminder({
    required bool enabled,
    required int hour,
    required int minute,
  }) async {
    lastEnabled = enabled;
    lastHour = hour;
    lastMinute = minute;
    if (!enabled) {
      cancelCount++;
    }
  }

  @override
  Future<void> cancelAll() async {
    cancelCount++;
  }
}
