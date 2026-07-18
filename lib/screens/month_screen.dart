import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';

class MonthScreen extends StatefulWidget {
  const MonthScreen({super.key});

  @override
  State<MonthScreen> createState() => _MonthScreenState();
}

class _MonthScreenState extends State<MonthScreen> {
  late DateTime _month; // first day of shown month

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month, 1);
  }

  void _shift(int delta) {
    setState(() => _month = DateTime(_month.year, _month.month + delta, 1));
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final today = dateOnly(DateTime.now());
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final firstWeekday = _month.weekday; // 1 = Mon
    final isCurrentMonth =
        _month.year == today.year && _month.month == today.month;

    // Month completion over elapsed days.
    var ratioSum = 0.0;
    var counted = 0;
    for (var d = 1; d <= daysInMonth; d++) {
      final day = DateTime(_month.year, _month.month, d);
      if (day.isAfter(today)) break;
      ratioSum += app.stats.completionRatio(day);
      counted++;
    }
    final monthRatio = counted == 0 ? 0.0 : ratioSum / counted;

    return Scaffold(
      body: SafeArea(
        child: GestureDetector(
          onHorizontalDragEnd: (details) {
            final v = details.primaryVelocity ?? 0;
            if (v < -200 && !isCurrentMonth) {
              _shift(1);
            } else if (v > 200) {
              _shift(-1);
            }
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text('Month View',
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w800)),
                  ),
                  IconButton(
                      onPressed: () => _shift(-1),
                      icon: const Icon(Icons.chevron_left_rounded)),
                  Text(DateFormat('MMM yyyy').format(_month),
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14)),
                  IconButton(
                      onPressed: isCurrentMonth ? null : () => _shift(1),
                      icon: const Icon(Icons.chevron_right_rounded)),
                ],
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: glassCard(context),
                child: Row(
                  children: [
                    Text('${(monthRatio * 100).round()}%',
                        style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: SFColors.success)),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text('average completion this month',
                          style: TextStyle(
                              color: SFColors.textSecondary, fontSize: 13)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Weekday headers
              Row(
                children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                    .map((d) => Expanded(
                        child: Center(
                            child: Text(d,
                                style: const TextStyle(
                                    color: SFColors.textSecondary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700)))))
                    .toList(),
              ),
              const SizedBox(height: 8),
              // Heatmap grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7, mainAxisSpacing: 6, crossAxisSpacing: 6),
                itemCount: firstWeekday - 1 + daysInMonth,
                itemBuilder: (context, i) {
                  if (i < firstWeekday - 1) return const SizedBox();
                  final dayNum = i - (firstWeekday - 1) + 1;
                  final day = DateTime(_month.year, _month.month, dayNum);
                  final isFuture = day.isAfter(today);
                  final ratio =
                      isFuture ? 0.0 : app.stats.completionRatio(day);
                  final perfect = !isFuture && app.stats.isPerfectDay(day);
                  final isToday = dateKey(day) == dateKey(today);
                  return GestureDetector(
                    onTap: isFuture ? null : () => _showDay(context, day),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: ratio),
                      duration: Duration(milliseconds: 400 + dayNum * 15),
                      curve: Curves.easeOut,
                      builder: (context, v, _) => Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: isFuture
                              ? SFColors.card.withOpacity(0.4)
                              : Color.lerp(
                                  SFColors.card,
                                  SFColors.success,
                                  0.08 + 0.92 * v,
                                ),
                          border: Border.all(
                            color: isToday
                                ? SFColors.warning
                                : perfect
                                    ? SFColors.gold
                                    : SFColors.border.withOpacity(0.5),
                            width: isToday || perfect ? 1.6 : 1,
                          ),
                        ),
                        child: Stack(
                          children: [
                            Center(
                              child: Text(
                                '$dayNum',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: v > 0.55
                                      ? Colors.black87
                                      : SFColors.textPrimary.withOpacity(
                                          isFuture ? 0.35 : 0.9),
                                ),
                              ),
                            ),
                            if (perfect)
                              const Positioned(
                                top: 2,
                                right: 3,
                                child: Text('★',
                                    style: TextStyle(
                                        fontSize: 8, color: SFColors.gold)),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Less ',
                      style: TextStyle(
                          color: SFColors.textSecondary, fontSize: 11)),
                  ...List.generate(5, (i) {
                    return Container(
                      width: 14,
                      height: 14,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        color: Color.lerp(
                            SFColors.card, SFColors.success, i / 4),
                      ),
                    );
                  }),
                  const Text(' More',
                      style: TextStyle(
                          color: SFColors.textSecondary, fontSize: 11)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDay(BuildContext context, DateTime day) {
    final app = context.read<AppState>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) {
        return StatefulBuilder(builder: (context, setSheet) {
          final habits = app.stats.habitsOn(day);
          final ratio = app.stats.completionRatio(day);
          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.55,
            maxChildSize: 0.85,
            builder: (context, scroll) => Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                      color: SFColors.border,
                      borderRadius: BorderRadius.circular(4)),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 14, 24, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          DateFormat('EEEE, d MMMM').format(day),
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w800),
                        ),
                      ),
                      Text('${(ratio * 100).round()}%',
                          style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: SFColors.success)),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    controller: scroll,
                    itemCount: habits.length,
                    itemBuilder: (context, i) {
                      final h = habits[i];
                      final done = app.stats.isDone(h.id, day);
                      return ListTile(
                        leading: Text(h.emoji,
                            style: const TextStyle(fontSize: 20)),
                        title: Text(h.name,
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w600)),
                        trailing: Icon(
                          done
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          color: done
                              ? SFColors.success
                              : SFColors.textSecondary.withOpacity(0.5),
                        ),
                        onTap: () async {
                          await app.toggleHabit(h, day, fillTarget: true);
                          setSheet(() {});
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        });
      },
    );
  }
}
