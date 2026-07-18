import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/models.dart';

/// Offline local notifications: per-habit daily reminders, plus the
/// special bedtime / end-of-day prompts defined by seed habits.
class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  static Future<void> init() async {
    try {
      tzdata.initializeTimeZones();
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      await _plugin.initialize(
        const InitializationSettings(android: android),
      );
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      _ready = true;
    } catch (_) {
      _ready = false; // Never let notifications break the app.
    }
  }

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'streakforge_reminders',
      'Habit reminders',
      channelDescription: 'Daily reminders for your habits',
      importance: Importance.high,
      priority: Priority.high,
      color: null,
    ),
  );

  /// Schedules a repeating daily reminder at [minutesAfterMidnight] local time.
  static Future<void> scheduleDaily(
      int id, String title, String body, int minutesAfterMidnight) async {
    if (!_ready) return;
    try {
      final now = DateTime.now();
      var next = DateTime(now.year, now.month, now.day,
          minutesAfterMidnight ~/ 60, minutesAfterMidnight % 60);
      if (!next.isAfter(now)) next = next.add(const Duration(days: 1));
      // Anchor via an absolute offset from "now" so the wall-clock time is
      // right even without a device-timezone lookup.
      final tzNext = tz.TZDateTime.now(tz.local).add(next.difference(now));
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        tzNext,
        _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (_) {}
  }

  static Future<void> cancel(int id) async {
    if (!_ready) return;
    try {
      await _plugin.cancel(id);
    } catch (_) {}
  }

  static Future<void> cancelAll() async {
    if (!_ready) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }

  /// Re-syncs every reminder from current habits + master switch.
  static Future<void> syncFromHabits(List<Habit> habits, bool enabled) async {
    if (!_ready) return;
    await cancelAll();
    if (!enabled) return;
    for (final h in habits) {
      if (h.isArchived || h.reminderMinutes == null) continue;
      final id = h.id.hashCode & 0x7fffffff;
      String title;
      String body;
      if (h.id == 'seed_01') {
        title = 'Bedtime soon 🌙';
        body = 'Lights out at 11 PM — protect the streak.';
      } else if (h.id == 'seed_14') {
        title = 'Did you make yourself feel proud today? 🏆';
        body = 'One small win counts. Check it off.';
      } else if (h.isChallenge) {
        title = '${h.emoji} ${h.name}';
        body = 'Challenge day — keep going!';
      } else {
        title = '${h.emoji} ${h.name}';
        body = 'Time for your habit. Small steps, big streaks.';
      }
      await scheduleDaily(id, title, body, h.reminderMinutes!);
    }
  }
}
