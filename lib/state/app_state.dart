import 'package:flutter/foundation.dart';

import '../models/models.dart';
import '../services/db_service.dart';
import '../services/notification_service.dart';
import '../services/stats_service.dart';

/// Celebration events emitted after a completion so the UI can react.
enum CelebrationEvent { none, perfectDay, streak7, streak30, streak100, challengeComplete }

class AppState extends ChangeNotifier {
  AppState() {
    _reload();
  }

  List<Habit> _habits = [];
  Map<String, DailyLog> _logs = {};

  List<Habit> get activeHabits =>
      _habits.where((h) => !h.isArchived).toList()
        ..sort((a, b) => a.order.compareTo(b.order));

  List<Habit> get archivedHabits =>
      _habits.where((h) => h.isArchived).toList()
        ..sort((a, b) => a.order.compareTo(b.order));

  List<Habit> get allHabits => List.unmodifiable(_habits);

  StatsService get stats =>
      StatsService(logsByKey: _logs, habits: activeHabits);

  UserStats get userStats =>
      DbService.stats.get('user', defaultValue: UserStats())!;

  void _reload() {
    _habits = DbService.habits.values.toList();
    _logs = {for (final l in DbService.logs.values) l.key: l};
  }

  DailyLog? logFor(String habitId, DateTime day) =>
      _logs['${habitId}_${dateKey(day)}'];

  Future<void> _saveLog(DailyLog log) async {
    await DbService.logs.put(log.key, log);
    _logs[log.key] = log;
  }

  /// Main tap handler. Returns a celebration event when a milestone fires.
  /// [fillTarget] makes multi-tap habits complete in one tap (grid views).
  Future<CelebrationEvent> toggleHabit(Habit habit, DateTime day,
      {bool fillTarget = false}) async {
    final key = dateKey(day);
    final existing = _logs['${habit.id}_$key'] ??
        DailyLog(habitId: habit.id, date: key);

    var justCompleted = false;
    if (habit.targetCount > 1 && fillTarget) {
      if (existing.completed) {
        existing.completed = false;
        existing.value = 0;
        existing.completedAt = null;
      } else {
        existing.completed = true;
        existing.value = habit.targetCount;
        existing.completedAt = DateTime.now();
        justCompleted = true;
      }
    } else if (habit.targetCount > 1) {
      // Multi-tap habit (e.g. 5 prayers): each tap fills one slot.
      final v = (existing.value ?? 0);
      if (existing.completed) {
        existing.completed = false;
        existing.value = 0;
        existing.completedAt = null;
      } else {
        existing.value = v + 1;
        if (existing.value! >= habit.targetCount) {
          existing.completed = true;
          existing.completedAt = DateTime.now();
          justCompleted = true;
        }
      }
    } else {
      existing.completed = !existing.completed;
      existing.completedAt = existing.completed ? DateTime.now() : null;
      justCompleted = existing.completed;
    }
    await _saveLog(existing);
    final event = justCompleted ? _afterCompletion(habit, day) : CelebrationEvent.none;
    await _refreshUserStats();
    notifyListeners();
    return event;
  }

  /// For time-limit habits: record minutes used; done = stayed under goal.
  Future<CelebrationEvent> setLimitValue(
      Habit habit, DateTime day, int minutes) async {
    final key = dateKey(day);
    final existing = _logs['${habit.id}_$key'] ??
        DailyLog(habitId: habit.id, date: key);
    final wasCompleted = existing.completed;
    existing.value = minutes;
    existing.completed = minutes <= (habit.goalValue ?? 0);
    existing.completedAt = existing.completed ? DateTime.now() : null;
    await _saveLog(existing);
    final event = (existing.completed && !wasCompleted)
        ? _afterCompletion(habit, day)
        : CelebrationEvent.none;
    await _refreshUserStats();
    notifyListeners();
    return event;
  }

  Future<void> setNote(Habit habit, DateTime day, String note) async {
    final key = dateKey(day);
    final existing = _logs['${habit.id}_$key'] ??
        DailyLog(habitId: habit.id, date: key);
    existing.notes = note.isEmpty ? null : note;
    await _saveLog(existing);
    notifyListeners();
  }

  CelebrationEvent _afterCompletion(Habit habit, DateTime day) {
    final s = stats;
    final isToday = dateKey(day) == dateKey(DateTime.now());
    if (habit.isChallenge && s.challengeRun(habit) == habit.challengeDays) {
      return CelebrationEvent.challengeComplete;
    }
    if (isToday && s.isPerfectDay(day)) return CelebrationEvent.perfectDay;
    if (isToday) {
      final streak = s.habitStreak(habit.id);
      if (streak == 100) return CelebrationEvent.streak100;
      if (streak == 30) return CelebrationEvent.streak30;
      if (streak == 7) return CelebrationEvent.streak7;
    }
    return CelebrationEvent.none;
  }

  Future<void> _refreshUserStats() async {
    final s = stats;
    final u = userStats;
    u.currentStreak = s.globalStreak();
    if (u.currentStreak > u.bestStreak) u.bestStreak = u.currentStreak;
    u.totalCompletions = s.totalCompletions();
    u.perfectDays = s.perfectDayCount();
    u.lastActiveDate = DateTime.now();
    await DbService.stats.put('user', u);
  }

  // ------------------------------------------------------------- habits CRUD

  /// Reschedules reminders so habit edits take effect without a restart.
  Future<void> _syncReminders() async {
    final enabled =
        DbService.settings.get('notifications', defaultValue: true) as bool;
    await NotificationService.syncFromHabits(_habits, enabled);
  }

  Future<void> addHabit(Habit habit) async {
    await DbService.habits.put(habit.id, habit);
    _reload();
    await _syncReminders();
    notifyListeners();
  }

  Future<void> updateHabit(Habit habit) async {
    await DbService.habits.put(habit.id, habit);
    _reload();
    await _syncReminders();
    notifyListeners();
  }

  Future<void> deleteHabit(Habit habit) async {
    await DbService.habits.delete(habit.id);
    final doomed =
        _logs.values.where((l) => l.habitId == habit.id).toList();
    for (final l in doomed) {
      await DbService.logs.delete(l.key);
    }
    _reload();
    await _refreshUserStats();
    await _syncReminders();
    notifyListeners();
  }

  Future<void> setArchived(Habit habit, bool archived) async {
    habit.isArchived = archived;
    await DbService.habits.put(habit.id, habit);
    _reload();
    await _syncReminders();
    notifyListeners();
  }

  Future<void> reorder(int oldIndex, int newIndex) async {
    final list = activeHabits;
    if (newIndex > oldIndex) newIndex--;
    final moved = list.removeAt(oldIndex);
    list.insert(newIndex, moved);
    for (var i = 0; i < list.length; i++) {
      list[i].order = i;
      await DbService.habits.put(list[i].id, list[i]);
    }
    _reload();
    notifyListeners();
  }

  /// Called after import to refresh everything from disk.
  Future<void> reloadFromDisk() async {
    _reload();
    await _refreshUserStats();
    await _syncReminders();
    notifyListeners();
  }

  // ------------------------------------------------------------- daily notes

  String dayNote(DateTime day) =>
      DbService.settings.get('note_${dateKey(day)}', defaultValue: '') as String;

  Future<void> setDayNote(DateTime day, String note) async {
    await DbService.settings.put('note_${dateKey(day)}', note);
    notifyListeners();
  }
}
