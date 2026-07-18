import 'package:hive_flutter/hive_flutter.dart';

import '../models/models.dart';
import '../theme.dart';

class DbService {
  static const habitsBoxName = 'habits';
  static const logsBoxName = 'logs';
  static const statsBoxName = 'stats';
  static const settingsBoxName = 'settings';

  static late Box<Habit> habits;
  static late Box<DailyLog> logs;
  static late Box<UserStats> stats;
  static late Box settings;

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(HabitAdapter());
    Hive.registerAdapter(DailyLogAdapter());
    Hive.registerAdapter(UserStatsAdapter());

    habits = await Hive.openBox<Habit>(habitsBoxName);
    logs = await Hive.openBox<DailyLog>(logsBoxName);
    stats = await Hive.openBox<UserStats>(statsBoxName);
    settings = await Hive.openBox(settingsBoxName);

    if (habits.isEmpty && !(settings.get('seeded', defaultValue: false) as bool)) {
      await _seed();
      await settings.put('seeded', true);
    }
    if (stats.get('user') == null) {
      await stats.put('user', UserStats());
    }
  }

  /// The user's 15 pre-loaded habits.
  static Future<void> _seed() async {
    final now = DateTime.now();
    var i = 0;
    Habit h(
      String name,
      String subtitle,
      String emoji, {
      HabitType type = HabitType.binary,
      int? goal,
      int target = 1,
      int? reminder,
    }) {
      final habit = Habit(
        id: 'seed_${i.toString().padLeft(2, '0')}',
        name: name,
        subtitle: subtitle,
        emoji: emoji,
        colorValue:
            SFColors.habitPalette[i % SFColors.habitPalette.length].value,
        type: type,
        goalValue: goal,
        targetCount: target,
        createdAt: now,
        order: i,
        reminderMinutes: reminder,
      );
      i++;
      return habit;
    }

    final seeds = <Habit>[
      h('Study one topic daily', 'Learn something new', '📚'),
      h('Sleep 11 PM – 8 AM', 'Guard your rest', '🌙',
          reminder: 22 * 60 + 45), // bedtime reminder 10:45 PM
      h('Instagram – 30 min max', 'Stay under the limit', '📱',
          type: HabitType.timeLimit, goal: 30),
      h('PUBG – 2 hours max', 'Play, then stop', '🎮',
          type: HabitType.timeLimit, goal: 120),
      h('Pray 5 times', 'One tap per prayer', '🕌', target: 5),
      h('No cap', 'Keep it honest', '🧢'),
      h('No hangout', '30-day challenge', '🙅', type: HabitType.challenge),
      h('No money spending', '30-day challenge', '💰',
          type: HabitType.challenge),
      h('No bad talk', 'Kind words only', '💬'),
      h('Hands away from face', 'Break the habit', '✋'),
      h('Reach university 15 min early', 'Win the morning', '🏫'),
      h('Exercise', 'Move your body', '💪'),
      h('15 minutes alone', 'Time to reflect', '🧘'),
      h('No pending work', 'Inbox zero life', '✅'),
      h('Make yourself feel proud', 'End-of-day check', '🏆',
          reminder: 21 * 60), // 9 PM prompt
    ];
    for (final habit in seeds) {
      await habits.put(habit.id, habit);
    }
  }
}
