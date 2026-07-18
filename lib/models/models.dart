import 'package:hive/hive.dart';

/// yyyy-MM-dd key used everywhere a calendar date identifies a log.
String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

enum HabitType { binary, timeLimit, challenge }

class Habit {
  final String id;
  String name;
  String subtitle;
  String emoji;
  int colorValue;
  HabitType type;

  /// For [HabitType.timeLimit]: allowed minutes per day.
  int? goalValue;

  /// For repeated binary habits (e.g. pray 5 times): taps needed per day.
  int targetCount;

  bool get isChallenge => type == HabitType.challenge;
  int challengeDays;
  DateTime createdAt;
  int order;
  bool isArchived;

  /// Optional daily reminder, minutes after midnight. Null = off.
  int? reminderMinutes;

  Habit({
    required this.id,
    required this.name,
    this.subtitle = '',
    required this.emoji,
    required this.colorValue,
    this.type = HabitType.binary,
    this.goalValue,
    this.targetCount = 1,
    this.challengeDays = 30,
    required this.createdAt,
    required this.order,
    this.isArchived = false,
    this.reminderMinutes,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'subtitle': subtitle,
        'emoji': emoji,
        'colorValue': colorValue,
        'type': type.index,
        'goalValue': goalValue,
        'targetCount': targetCount,
        'challengeDays': challengeDays,
        'createdAt': createdAt.toIso8601String(),
        'order': order,
        'isArchived': isArchived,
        'reminderMinutes': reminderMinutes,
      };

  factory Habit.fromJson(Map<String, dynamic> j) => Habit(
        id: j['id'] as String,
        name: j['name'] as String,
        subtitle: (j['subtitle'] ?? '') as String,
        emoji: j['emoji'] as String,
        colorValue: j['colorValue'] as int,
        type: HabitType.values[(j['type'] ?? 0) as int],
        goalValue: j['goalValue'] as int?,
        targetCount: (j['targetCount'] ?? 1) as int,
        challengeDays: (j['challengeDays'] ?? 30) as int,
        createdAt: DateTime.parse(j['createdAt'] as String),
        order: (j['order'] ?? 0) as int,
        isArchived: (j['isArchived'] ?? false) as bool,
        reminderMinutes: j['reminderMinutes'] as int?,
      );
}

class DailyLog {
  final String habitId;
  final String date; // dateKey format
  bool completed;

  /// timeLimit: minutes used. targetCount>1: taps done so far.
  int? value;
  String? notes;
  DateTime? completedAt;

  DailyLog({
    required this.habitId,
    required this.date,
    this.completed = false,
    this.value,
    this.notes,
    this.completedAt,
  });

  String get key => '${habitId}_$date';

  Map<String, dynamic> toJson() => {
        'habitId': habitId,
        'date': date,
        'completed': completed,
        'value': value,
        'notes': notes,
        'completedAt': completedAt?.toIso8601String(),
      };

  factory DailyLog.fromJson(Map<String, dynamic> j) => DailyLog(
        habitId: j['habitId'] as String,
        date: j['date'] as String,
        completed: (j['completed'] ?? false) as bool,
        value: j['value'] as int?,
        notes: j['notes'] as String?,
        completedAt: j['completedAt'] == null
            ? null
            : DateTime.parse(j['completedAt'] as String),
      );
}

class UserStats {
  int currentStreak;
  int bestStreak;
  int totalCompletions;
  int perfectDays;
  DateTime? lastActiveDate;

  UserStats({
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.totalCompletions = 0,
    this.perfectDays = 0,
    this.lastActiveDate,
  });
}

// ---------------------------------------------------------------------------
// Hive adapters (hand-written, no codegen)
// ---------------------------------------------------------------------------

class HabitAdapter extends TypeAdapter<Habit> {
  @override
  final int typeId = 1;

  @override
  Habit read(BinaryReader reader) {
    final n = reader.readByte();
    final f = <int, dynamic>{};
    for (var i = 0; i < n; i++) {
      f[reader.readByte()] = reader.read();
    }
    return Habit(
      id: f[0] as String,
      name: f[1] as String,
      subtitle: (f[2] ?? '') as String,
      emoji: f[3] as String,
      colorValue: f[4] as int,
      type: HabitType.values[(f[5] ?? 0) as int],
      goalValue: f[6] as int?,
      targetCount: (f[7] ?? 1) as int,
      challengeDays: (f[8] ?? 30) as int,
      createdAt: f[9] as DateTime,
      order: (f[10] ?? 0) as int,
      isArchived: (f[11] ?? false) as bool,
      reminderMinutes: f[12] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, Habit obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.subtitle)
      ..writeByte(3)
      ..write(obj.emoji)
      ..writeByte(4)
      ..write(obj.colorValue)
      ..writeByte(5)
      ..write(obj.type.index)
      ..writeByte(6)
      ..write(obj.goalValue)
      ..writeByte(7)
      ..write(obj.targetCount)
      ..writeByte(8)
      ..write(obj.challengeDays)
      ..writeByte(9)
      ..write(obj.createdAt)
      ..writeByte(10)
      ..write(obj.order)
      ..writeByte(11)
      ..write(obj.isArchived)
      ..writeByte(12)
      ..write(obj.reminderMinutes);
  }
}

class DailyLogAdapter extends TypeAdapter<DailyLog> {
  @override
  final int typeId = 2;

  @override
  DailyLog read(BinaryReader reader) {
    final n = reader.readByte();
    final f = <int, dynamic>{};
    for (var i = 0; i < n; i++) {
      f[reader.readByte()] = reader.read();
    }
    return DailyLog(
      habitId: f[0] as String,
      date: f[1] as String,
      completed: (f[2] ?? false) as bool,
      value: f[3] as int?,
      notes: f[4] as String?,
      completedAt: f[5] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, DailyLog obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.habitId)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.completed)
      ..writeByte(3)
      ..write(obj.value)
      ..writeByte(4)
      ..write(obj.notes)
      ..writeByte(5)
      ..write(obj.completedAt);
  }
}

class UserStatsAdapter extends TypeAdapter<UserStats> {
  @override
  final int typeId = 3;

  @override
  UserStats read(BinaryReader reader) {
    final n = reader.readByte();
    final f = <int, dynamic>{};
    for (var i = 0; i < n; i++) {
      f[reader.readByte()] = reader.read();
    }
    return UserStats(
      currentStreak: (f[0] ?? 0) as int,
      bestStreak: (f[1] ?? 0) as int,
      totalCompletions: (f[2] ?? 0) as int,
      perfectDays: (f[3] ?? 0) as int,
      lastActiveDate: f[4] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, UserStats obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.currentStreak)
      ..writeByte(1)
      ..write(obj.bestStreak)
      ..writeByte(2)
      ..write(obj.totalCompletions)
      ..writeByte(3)
      ..write(obj.perfectDays)
      ..writeByte(4)
      ..write(obj.lastActiveDate);
  }
}
