import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/habit_card.dart';
import 'habit_edit_sheet.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  DateTime _selected = dateOnly(DateTime.now());

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 5) return 'Burning the midnight oil';
    if (h < 12) return 'Good Morning';
    if (h < 17) return 'Good Afternoon';
    if (h < 21) return 'Good Evening';
    return 'Winding down';
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final habits = app.stats.habitsOn(_selected);
    final ratio = app.stats.completionRatio(_selected);
    final streak = app.userStats.currentStreak;
    final isToday = dateKey(_selected) == dateKey(DateTime.now());

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: SFColors.success,
        foregroundColor: Colors.black87,
        onPressed: () => _showQuickAdd(context),
        child: const Icon(Icons.add_rounded, size: 30),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('$_greeting 👋',
                            style: const TextStyle(
                                color: SFColors.textSecondary, fontSize: 14)),
                        const SizedBox(height: 2),
                        Text(
                          DateFormat('EEEE, d MMMM').format(_selected),
                          style: const TextStyle(
                              fontSize: 22, fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                  PulseGlow(
                    color: SFColors.streakFire,
                    active: streak > 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: SFColors.card,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                            color: SFColors.streakFire.withOpacity(0.5)),
                      ),
                      child: StreakFlame(streak: streak, fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _DateStrip(
              selected: _selected,
              onSelect: (d) => setState(() => _selected = d),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isToday
                              ? '${app.stats.completedCount(_selected)} of ${habits.length} done'
                              : DateFormat('d MMM').format(_selected) +
                                  ' · ${app.stats.completedCount(_selected)}/${habits.length}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 13.5),
                        ),
                        const SizedBox(height: 6),
                        LiquidBar(value: ratio, color: SFColors.success),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  ProgressRing(
                    value: ratio,
                    color: SFColors.success,
                    size: 46,
                    stroke: 4.5,
                    center: Text('${(ratio * 100).round()}%',
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: habits.isEmpty
                  ? const Center(
                      child: Text('No habits yet — tap + to add one',
                          style: TextStyle(color: SFColors.textSecondary)))
                  : ListView.builder(
                      padding: const EdgeInsets.only(top: 8, bottom: 96),
                      itemCount: habits.length,
                      itemBuilder: (context, i) => Entrance(
                        delayMs: 50 * i,
                        child: HabitCard(
                            key: ValueKey('${habits[i].id}_${dateKey(_selected)}'),
                            habit: habits[i],
                            day: _selected),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _showQuickAdd(BuildContext context) {
    final app = context.read<AppState>();
    showModalBottomSheet(
      context: context,
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.flag_rounded, color: SFColors.success),
              title: const Text('New habit'),
              subtitle: const Text('Add a habit or 30-day challenge',
                  style: TextStyle(color: SFColors.textSecondary, fontSize: 12)),
              onTap: () {
                Navigator.pop(sheetCtx);
                showHabitEditSheet(context);
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.edit_note_rounded, color: SFColors.info),
              title: const Text('Note for today'),
              subtitle: const Text('A quick journal line for this day',
                  style: TextStyle(color: SFColors.textSecondary, fontSize: 12)),
              onTap: () {
                Navigator.pop(sheetCtx);
                _showDayNote(context, app);
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _showDayNote(BuildContext context, AppState app) {
    final controller = TextEditingController(text: app.dayNote(_selected));
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) => Padding(
        padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 20,
            bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Note · ${DateFormat('EEE, d MMM').format(_selected)}',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              maxLines: 4,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'How did today go?',
                filled: true,
                fillColor: SFColors.card,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  app.setDayNote(_selected, controller.text.trim());
                  Navigator.pop(sheetCtx);
                },
                child: const Text('Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Horizontally scrollable strip of dates (today ± 7 days).
class _DateStrip extends StatefulWidget {
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;

  const _DateStrip({required this.selected, required this.onSelect});

  @override
  State<_DateStrip> createState() => _DateStripState();
}

class _DateStripState extends State<_DateStrip> {
  final _scroll = ScrollController(
      initialScrollOffset: 7 * 56.0 - 100); // roughly center today

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final today = dateOnly(DateTime.now());
    final days = List.generate(
        15, (i) => DateTime(today.year, today.month, today.day - 7 + i));

    return SizedBox(
      height: 74,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        controller: _scroll,
        itemCount: days.length,
        itemBuilder: (context, i) {
          final d = days[i];
          final isSelected = dateKey(d) == dateKey(widget.selected);
          final isToday = dateKey(d) == dateKey(today);
          final isFuture = d.isAfter(today);
          return GestureDetector(
            onTap: isFuture ? null : () => widget.onSelect(d),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              width: 50,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: isSelected
                    ? const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [SFColors.success, Color(0xFF00A886)])
                    : null,
                color: isSelected ? null : SFColors.card,
                border: Border.all(
                  color: isToday && !isSelected
                      ? SFColors.success.withOpacity(0.6)
                      : SFColors.border.withOpacity(0.6),
                ),
              ),
              child: Opacity(
                opacity: isFuture ? 0.35 : 1,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      DateFormat('E').format(d).substring(0, 2),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? Colors.black87
                            : SFColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${d.day}',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: isSelected
                            ? Colors.black87
                            : SFColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
