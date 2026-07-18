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

    // Sleep habit powers the "Bedtime & Wakeup" hero card.
    Habit? sleep;
    for (final h in app.activeHabits) {
      if (h.id == 'seed_01') sleep = h;
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: SFColors.card,
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: SFColors.lavender.withOpacity(0.6),
                          width: 1.6),
                    ),
                    child: const Icon(Icons.local_fire_department_rounded,
                        color: SFColors.streakFire, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_greeting,
                            style: const TextStyle(
                                color: SFColors.lavender,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700)),
                        const SizedBox(height: 1),
                        const Text("Today's Habit",
                            style: TextStyle(
                                fontSize: 24, fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                  PulseGlow(
                    color: SFColors.streakFire,
                    active: streak > 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 13, vertical: 9),
                      decoration: BoxDecoration(
                        color: SFColors.card,
                        shape: BoxShape.circle,
                        border: Border.all(color: SFColors.border),
                      ),
                      child: StreakFlame(streak: streak, fontSize: 14),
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
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(top: 12, bottom: 96),
                children: [
                  if (sleep != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                      child: _BedtimeHero(habit: sleep),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            isToday
                                ? "Today's Schedule"
                                : DateFormat('EEEE, d MMM').format(_selected),
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w800),
                          ),
                        ),
                        Text(
                          '${app.stats.completedCount(_selected)} of ${habits.length}',
                          style: const TextStyle(
                              color: SFColors.textSecondary,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(width: 8),
                        ProgressRing(
                          value: ratio,
                          color: SFColors.success,
                          size: 34,
                          stroke: 3.5,
                          center: Text('${(ratio * 100).round()}',
                              style: const TextStyle(
                                  fontSize: 9.5, fontWeight: FontWeight.w800)),
                        ),
                      ],
                    ),
                  ),
                  if (habits.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 60),
                      child: Center(
                          child: Text('No habits yet — tap + to add one',
                              style:
                                  TextStyle(color: SFColors.textSecondary))),
                    )
                  else
                    ...List.generate(
                      habits.length,
                      (i) => Entrance(
                        delayMs: 50 * i,
                        child: HabitCard(
                            key: ValueKey(
                                '${habits[i].id}_${dateKey(_selected)}'),
                            habit: habits[i],
                            day: _selected),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

}

/// Dark hero card promoting the bedtime routine, like the prototype's
/// "Bedtime & Wakeup" banner. "Set Now" opens the sleep habit's editor.
class _BedtimeHero extends StatelessWidget {
  final Habit habit;

  const _BedtimeHero({required this.habit});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF23211F), Color(0xFF4A453F)],
        ),
        boxShadow: const [
          BoxShadow(
              color: Color(0x22141E1E), blurRadius: 16, offset: Offset(0, 6)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Bedtime & Wakeup',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 5),
                const Text(
                  'Schedule the reminder to go to bed early and wake up calmly.',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () => showHabitEditSheet(context, habit: habit),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Text('Set Now',
                        style: TextStyle(
                            color: SFColors.ink,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const Icon(Icons.bedtime_rounded, color: Colors.white70, size: 42),
        ],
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
                color: isSelected ? SFColors.ink : Colors.transparent,
                border: isToday && !isSelected
                    ? Border.all(color: SFColors.ink.withOpacity(0.4))
                    : null,
              ),
              child: Opacity(
                opacity: isFuture ? 0.35 : 1,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${d.day}',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: isSelected
                            ? Colors.white
                            : SFColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      DateFormat('E').format(d).substring(0, 3),
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? Colors.white70
                            : SFColors.textSecondary,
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
