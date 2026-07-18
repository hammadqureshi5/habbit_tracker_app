import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/models.dart';
import 'db_service.dart';

/// JSON / CSV export and JSON import, written to the app's external files
/// directory (no storage permission needed).
class BackupService {
  static Future<Directory> _exportDir() async {
    final dir = await getExternalStorageDirectory() ??
        await getApplicationDocumentsDirectory();
    final out = Directory('${dir.path}${Platform.pathSeparator}backups');
    if (!out.existsSync()) out.createSync(recursive: true);
    return out;
  }

  static String _stamp() {
    final n = DateTime.now();
    return '${dateKey(n)}_${n.hour.toString().padLeft(2, '0')}${n.minute.toString().padLeft(2, '0')}';
  }

  static Future<String> exportJson() async {
    final data = {
      'app': 'StreakForge',
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'habits': DbService.habits.values.map((h) => h.toJson()).toList(),
      'logs': DbService.logs.values.map((l) => l.toJson()).toList(),
      'dayNotes': {
        for (final k in DbService.settings.keys)
          if (k is String &&
              k.startsWith('note_') &&
              (DbService.settings.get(k) as String? ?? '').isNotEmpty)
            k: DbService.settings.get(k),
      },
    };
    final dir = await _exportDir();
    final file = File(
        '${dir.path}${Platform.pathSeparator}streakforge_${_stamp()}.json');
    await file
        .writeAsString(const JsonEncoder.withIndent('  ').convert(data));
    return file.path;
  }

  static Future<String> exportCsv() async {
    final buf = StringBuffer('habit,date,completed,value,notes\n');
    String esc(String s) => '"${s.replaceAll('"', '""')}"';
    for (final l in DbService.logs.values) {
      final habit = DbService.habits.get(l.habitId);
      buf.writeln([
        esc(habit?.name ?? l.habitId),
        l.date,
        l.completed,
        l.value ?? '',
        esc(l.notes ?? ''),
      ].join(','));
    }
    final dir = await _exportDir();
    final file = File(
        '${dir.path}${Platform.pathSeparator}streakforge_${_stamp()}.csv');
    await file.writeAsString(buf.toString());
    return file.path;
  }

  /// Restores habits and logs from a JSON backup produced by [exportJson].
  /// Returns (habits, logs) counts imported.
  static Future<(int, int)> importJson(String jsonText) async {
    final data = jsonDecode(jsonText) as Map<String, dynamic>;
    final habits = (data['habits'] as List)
        .map((e) => Habit.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final logs = (data['logs'] as List)
        .map((e) => DailyLog.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    for (final h in habits) {
      await DbService.habits.put(h.id, h);
    }
    for (final l in logs) {
      await DbService.logs.put(l.key, l);
    }
    final notes = (data['dayNotes'] as Map?) ?? {};
    for (final e in notes.entries) {
      await DbService.settings.put(e.key as String, e.value as String);
    }
    return (habits.length, logs.length);
  }
}
