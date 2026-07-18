import 'package:flutter_test/flutter_test.dart';
import 'package:streakforge/models/models.dart';
import 'package:streakforge/services/stats_service.dart';

Habit makeHabit(String id,
    {HabitType type = HabitType.binary,
    int challengeDays = 30,
    DateTime? createdAt}) {
  return Habit(
    id: id,
    name: id,
    emoji: '✅',
    colorValue: 0xFF00D4AA,
    type: type,
    challengeDays: challengeDays,
    createdAt: createdAt ?? DateTime(2020, 1, 1),
    order: 0,
  );
}

DateTime daysAgo(int n) {
  final t = DateTime.now();
  return DateTime(t.year, t.month, t.day - n);
}

DailyLog done(String habitId, DateTime day) => DailyLog(
    habitId: habitId,
    date: dateKey(day),
    completed: true,
    completedAt: day);

StatsService statsFor(List<Habit> habits, List<DailyLog> logs) =>
    StatsService(
        logsByKey: {for (final l in logs) l.key: l}, habits: habits);

void main() {
  group('dateKey', () {
    test('pads and formats', () {
      expect(dateKey(DateTime(2026, 7, 5)), '2026-07-05');
      expect(dateKey(DateTime(2026, 12, 31)), '2026-12-31');
    });
  });

  group('habitStreak', () {
    test('counts consecutive days ending today', () {
      final h = makeHabit('a');
      final s = statsFor(
          [h], [for (var i = 0; i < 5; i++) done('a', daysAgo(i))]);
      expect(s.habitStreak('a'), 5);
    });

    test('today not done yet does not break the streak', () {
      final h = makeHabit('a');
      final s = statsFor(
          [h], [for (var i = 1; i <= 3; i++) done('a', daysAgo(i))]);
      expect(s.habitStreak('a'), 3);
    });

    test('a gap resets the streak', () {
      final h = makeHabit('a');
      final s = statsFor([h], [
        done('a', daysAgo(0)),
        done('a', daysAgo(1)),
        // gap on daysAgo(2)
        done('a', daysAgo(3)),
      ]);
      expect(s.habitStreak('a'), 2);
    });

    test('no logs means zero', () {
      expect(statsFor([makeHabit('a')], []).habitStreak('a'), 0);
    });
  });

  group('globalStreak', () {
    test('any completed habit keeps the day alive', () {
      final a = makeHabit('a');
      final b = makeHabit('b');
      final s = statsFor([a, b], [
        done('a', daysAgo(0)),
        done('b', daysAgo(1)),
        done('a', daysAgo(2)),
      ]);
      expect(s.globalStreak(), 3);
    });
  });

  group('completion & perfect days', () {
    test('completionRatio counts only habits existing on that day', () {
      final old = makeHabit('old', createdAt: daysAgo(10));
      final fresh = makeHabit('new', createdAt: daysAgo(0));
      final s = statsFor([old, fresh], [done('old', daysAgo(5))]);
      // 5 days ago only "old" existed and it was done.
      expect(s.completionRatio(daysAgo(5)), 1.0);
      expect(s.isPerfectDay(daysAgo(5)), true);
      // Today both exist, only nothing done.
      expect(s.completionRatio(daysAgo(0)), 0.0);
    });

    test('perfectDayCount counts days where every habit was done', () {
      final a = makeHabit('a');
      final b = makeHabit('b');
      final s = statsFor([a, b], [
        done('a', daysAgo(1)),
        done('b', daysAgo(1)), // perfect
        done('a', daysAgo(2)), // not perfect
      ]);
      expect(s.perfectDayCount(), 1);
      expect(s.totalCompletions(), 3);
      expect(s.daysActive(), 2);
    });
  });

  group('consistency', () {
    test('is done/window over trailing 30 days', () {
      final h = makeHabit('a', createdAt: DateTime(2020, 1, 1));
      final s = statsFor(
          [h], [for (var i = 0; i < 15; i++) done('a', daysAgo(i))]);
      expect(s.consistency(h), closeTo(0.5, 0.001));
    });

    test('window shrinks to habit age', () {
      final h = makeHabit('a', createdAt: daysAgo(2));
      final s = statsFor([h], [done('a', daysAgo(0)), done('a', daysAgo(1))]);
      // 3 days of existence (2 ago, 1 ago, today), 2 done.
      expect(s.consistency(h), closeTo(2 / 3, 0.001));
    });
  });

  group('challenge', () {
    test('run counts consecutive days from start, stops at first miss', () {
      final h = makeHabit('c',
          type: HabitType.challenge, challengeDays: 5, createdAt: daysAgo(6));
      final s = statsFor([h], [
        for (var i = 0; i < 3; i++) done('c', daysAgo(6 - i)),
        // miss on daysAgo(3), then done again
        done('c', daysAgo(1)),
      ]);
      expect(s.challengeRun(h), 3);
      expect(s.challengeProgress(h), 3);
    });

    test('completing the final day gives run == challengeDays exactly', () {
      final h = makeHabit('c',
          type: HabitType.challenge, challengeDays: 5, createdAt: daysAgo(4));
      final s = statsFor(
          [h], [for (var i = 0; i <= 4; i++) done('c', daysAgo(i))]);
      expect(s.challengeRun(h), 5);
      expect(s.challengeProgress(h), 5);
    });

    test('regression: day after completion, run exceeds challengeDays so '
        'the celebration equality check cannot re-fire', () {
      final h = makeHabit('c',
          type: HabitType.challenge, challengeDays: 5, createdAt: daysAgo(5));
      final s = statsFor(
          [h], [for (var i = 0; i <= 5; i++) done('c', daysAgo(i))]);
      expect(s.challengeRun(h), 6); // unclamped
      expect(s.challengeRun(h) == h.challengeDays, false); // no re-fire
      expect(s.challengeProgress(h), 5); // UI bar stays full
    });

    test('challengeDay is 1-based and clamped', () {
      final h = makeHabit('c',
          type: HabitType.challenge, challengeDays: 30, createdAt: daysAgo(0));
      expect(statsFor([h], []).challengeDay(h), 1);
      final old = makeHabit('c2',
          type: HabitType.challenge, challengeDays: 30, createdAt: daysAgo(99));
      expect(statsFor([old], []).challengeDay(old), 30);
    });
  });

  group('model JSON round-trips', () {
    test('Habit', () {
      final h = Habit(
        id: 'x',
        name: 'Read',
        subtitle: 'books',
        emoji: '📚',
        colorValue: 123,
        type: HabitType.timeLimit,
        goalValue: 30,
        targetCount: 1,
        challengeDays: 30,
        createdAt: DateTime(2026, 7, 15, 10, 30),
        order: 3,
        isArchived: true,
        reminderMinutes: 21 * 60,
      );
      final back = Habit.fromJson(h.toJson());
      expect(back.id, h.id);
      expect(back.name, h.name);
      expect(back.type, h.type);
      expect(back.goalValue, h.goalValue);
      expect(back.createdAt, h.createdAt);
      expect(back.isArchived, true);
      expect(back.reminderMinutes, h.reminderMinutes);
    });

    test('DailyLog', () {
      final l = DailyLog(
        habitId: 'x',
        date: '2026-07-15',
        completed: true,
        value: 4,
        notes: 'good day',
        completedAt: DateTime(2026, 7, 15, 22, 5),
      );
      final back = DailyLog.fromJson(l.toJson());
      expect(back.key, l.key);
      expect(back.completed, true);
      expect(back.value, 4);
      expect(back.notes, 'good day');
      expect(back.completedAt, l.completedAt);
    });
  });
}
