import '../models/models.dart';

/// Pure functions computing streaks and completion percentages from logs.
class StatsService {
  final Map<String, DailyLog> logsByKey;
  final List<Habit> habits; // active (non-archived) habits

  StatsService({required this.logsByKey, required this.habits});

  DailyLog? logFor(String habitId, DateTime day) =>
      logsByKey['${habitId}_${dateKey(day)}'];

  bool isDone(String habitId, DateTime day) =>
      logFor(habitId, day)?.completed ?? false;

  /// Habits that existed on [day] (created on or before it).
  List<Habit> habitsOn(DateTime day) {
    final d = dateOnly(day);
    return habits
        .where((h) => !dateOnly(h.createdAt).isAfter(d))
        .toList(growable: false);
  }

  /// 0..1 fraction of habits completed on [day].
  double completionRatio(DateTime day) {
    final hs = habitsOn(day);
    if (hs.isEmpty) return 0;
    final done = hs.where((h) => isDone(h.id, day)).length;
    return done / hs.length;
  }

  int completedCount(DateTime day) =>
      habitsOn(day).where((h) => isDone(h.id, day)).length;

  bool isPerfectDay(DateTime day) {
    final hs = habitsOn(day);
    if (hs.isEmpty) return false;
    return hs.every((h) => isDone(h.id, day));
  }

  /// Previous calendar day. Safe across DST changes, unlike
  /// `subtract(Duration(days: 1))` which can skip or repeat a date.
  static DateTime _prevDay(DateTime d) => DateTime(d.year, d.month, d.day - 1);

  /// Consecutive-day streak for one habit, ending today (or yesterday if
  /// today isn't done yet - today doesn't break a streak in progress).
  int habitStreak(String habitId) {
    final today = dateOnly(DateTime.now());
    var day = isDone(habitId, today) ? today : _prevDay(today);
    var streak = 0;
    while (isDone(habitId, day)) {
      streak++;
      day = _prevDay(day);
    }
    return streak;
  }

  /// Global streak: consecutive days with at least one habit completed.
  int globalStreak() {
    final today = dateOnly(DateTime.now());
    var day = completedCount(today) > 0 ? today : _prevDay(today);
    var streak = 0;
    while (completedCount(day) > 0) {
      streak++;
      day = _prevDay(day);
    }
    return streak;
  }

  int totalCompletions() =>
      logsByKey.values.where((l) => l.completed).length;

  int perfectDayCount() {
    final days = logsByKey.values
        .where((l) => l.completed)
        .map((l) => l.date)
        .toSet();
    var count = 0;
    for (final key in days) {
      final parts = key.split('-').map(int.parse).toList();
      if (isPerfectDay(DateTime(parts[0], parts[1], parts[2]))) count++;
    }
    return count;
  }

  int daysActive() => logsByKey.values
      .where((l) => l.completed)
      .map((l) => l.date)
      .toSet()
      .length;

  /// Consistency % for a habit over the trailing [days] days.
  double consistency(Habit h, {int days = 30}) {
    final today = dateOnly(DateTime.now());
    final start = dateOnly(h.createdAt);
    var total = 0;
    var done = 0;
    for (var i = 0; i < days; i++) {
      final day = DateTime(today.year, today.month, today.day - i);
      if (day.isBefore(start)) break;
      total++;
      if (isDone(h.id, day)) done++;
    }
    if (total == 0) return 0;
    return done / total;
  }

  /// Day X (1-based) of a 30-day challenge; clamped to challengeDays.
  int challengeDay(Habit h) {
    final diff =
        dateOnly(DateTime.now()).difference(dateOnly(h.createdAt)).inDays + 1;
    return diff.clamp(1, h.challengeDays);
  }

  /// Unclamped consecutive completed days from challenge start. The
  /// challenge completes on the day this becomes exactly challengeDays;
  /// callers use equality so the celebration fires once, not forever.
  int challengeRun(Habit h) {
    var day = dateOnly(h.createdAt);
    final today = dateOnly(DateTime.now());
    var run = 0;
    while (!day.isAfter(today) && isDone(h.id, day)) {
      run++;
      day = DateTime(day.year, day.month, day.day + 1);
    }
    return run;
  }

  /// Consecutive completed days from challenge start; challenge is complete
  /// when this reaches challengeDays.
  int challengeProgress(Habit h) => challengeRun(h).clamp(0, h.challengeDays);
}
