import 'package:flutter/material.dart';

/// Habits store a short icon key (legacy emoji strings, kept for data
/// compatibility). This maps every key to a professional Material icon.
const Map<String, IconData> _iconMap = {
  '📚': Icons.menu_book_rounded,
  '🌙': Icons.bedtime_rounded,
  '📱': Icons.smartphone_rounded,
  '🎮': Icons.sports_esports_rounded,
  '🕌': Icons.mosque,
  '🧢': Icons.verified_outlined,
  '🙅': Icons.person_off_rounded,
  '💰': Icons.savings_rounded,
  '💬': Icons.forum_rounded,
  '✋': Icons.back_hand_rounded,
  '🏫': Icons.school_rounded,
  '💪': Icons.fitness_center_rounded,
  '🧘': Icons.self_improvement_rounded,
  '✅': Icons.task_alt_rounded,
  '🏆': Icons.emoji_events_rounded,
  '💧': Icons.water_drop_rounded,
  '🏃': Icons.directions_run_rounded,
  '🍎': Icons.restaurant_rounded,
  '📝': Icons.edit_note_rounded,
  '🧠': Icons.psychology_rounded,
  '📖': Icons.auto_stories_rounded,
};

IconData sfIcon(String key) => _iconMap[key] ?? Icons.flag_rounded;

/// Keys offered in the habit editor's icon picker.
const List<String> sfIconChoices = [
  '📚', '🌙', '📱', '🎮', '🕌', '💰', '💬', '✋', '🏫', '💪',
  '🧘', '✅', '🏆', '💧', '🏃', '🍎', '📝', '🧠', '📖', '🙅',
];
