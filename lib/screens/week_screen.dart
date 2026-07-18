import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/sf_icons.dart';

class WeekScreen extends StatefulWidget {
  const WeekScreen({super.key});

  @override
  State<WeekScreen> createState() => _WeekScreenState();
}

class _WeekScreenState extends State<WeekScreen> {
  /// 0 = current week, -1 = previous, etc.
  int _weekOffset = 0;

  DateTime get _monday {
    final today = dateOnly(DateTime.now());
    return DateTime(today.year, today.month,
        today.day - (today.weekday - 1) + 7 * _weekOffset);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final monday = _monday;
    final days = List.generate(
        7, (i) => DateTime(monday.year, monday.month, monday.day + i));
    final today = dateOnly(DateTime.now());
    final habits = app.activeHabits;

    // Week completion: average of daily ratios over non-future days.
    final pastDays = days.where((d) => !d.isAfter(today)).toList();
    final weekRatio = pastDays.isEmpty
        ? 0.0
        : pastDays
                .map((d) => app.stats.completionRatio(d))
                .reduce((a, b) => a + b) /
            pastDays.length;

    return Scaffold(
      body: SafeArea(
        child: GestureDetector(
          onHorizontalDragEnd: (details) {
            final v = details.primaryVelocity ?? 0;
            if (v < -200) {
              if (_weekOffset < 0) setState(() => _weekOffset++);
            } else if (v > 200) {
              setState(() => _weekOffset--);
            }
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text('Week View',
                          style: TextStyle(
                              fontSize: 22, fontWeight: FontWeight.w800)),
                    ),
                    IconButton(
                      onPressed: () => setState(() => _weekOffset--),
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    Text(
                      _weekOffset == 0
                          ? 'This week'
                          : '${DateFormat('d MMM').format(monday)} – ${DateFormat('d MMM').format(days.last)}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    IconButton(
                      onPressed: _weekOffset < 0
                          ? () => setState(() => _weekOffset++)
                          : null,
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                        child: LiquidBar(
                            value: weekRatio, color: SFColors.info)),
                    const SizedBox(width: 10),
                    Text('${(weekRatio * 100).round()}%',
                        style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: SFColors.info)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Day-of-week header row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    const SizedBox(width: 92),
                    ...days.map((d) {
                      final isToday = dateKey(d) == dateKey(today);
                      return Expanded(
                        child: Column(
                          children: [
                            Text(DateFormat('E').format(d).substring(0, 1),
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: isToday
                                        ? SFColors.ink
                                        : SFColors.textSecondary)),
                            Text('${d.day}',
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                    color: isToday
                                        ? SFColors.ink
                                        : SFColors.textPrimary)),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 24),
                  itemCount: habits.length,
                  itemBuilder: (context, i) {
                    final habit = habits[i];
                    final color = Color(habit.colorValue);
                    return Entrance(
                      delayMs: 40 * i,
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 3.5),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 8),
                        decoration: glassCard(context, radius: 14),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 84,
                              child: Row(
                                children: [
                                  Icon(sfIcon(habit.emoji),
                                      size: 15, color: color),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      habit.name,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ...days.map((d) {
                              final done = app.stats.isDone(habit.id, d);
                              final isFuture = d.isAfter(today);
                              final existed = !dateOnly(habit.createdAt)
                                  .isAfter(d);
                              return Expanded(
                                child: Center(
                                  child: _WeekCell(
                                    done: done,
                                    future: isFuture || !existed,
                                    color: color,
                                    onTap: (isFuture || !existed)
                                        ? null
                                        : () async {
                                            HapticFeedback.selectionClick();
                                            await app.toggleHabit(habit, d,
                                                fillTarget: true);
                                          },
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeekCell extends StatelessWidget {
  final bool done;
  final bool future;
  final Color color;
  final VoidCallback? onTap;

  const _WeekCell(
      {required this.done,
      required this.future,
      required this.color,
      this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(9),
          color: future
              ? SFColors.border.withOpacity(0.45)
              : done
                  ? SFColors.mintDeep
                  : SFColors.danger.withOpacity(0.12),
          border: Border.all(
            color: future
                ? Colors.transparent
                : done
                    ? SFColors.mintDeep
                    : SFColors.danger.withOpacity(0.40),
          ),
        ),
        child: done
            ? const Icon(Icons.check_rounded, size: 18, color: Colors.white)
            : null,
      ),
    );
  }
}
