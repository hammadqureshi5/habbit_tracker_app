import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/sf_icons.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final stats = app.stats;
    final user = app.userStats;
    final today = dateOnly(DateTime.now());

    // Daily completion % for the current month (Trends card).
    final elapsed = today.day;
    final dailySpots = <FlSpot>[
      for (var i = 0; i < elapsed; i++)
        FlSpot(
          (i + 1).toDouble(),
          (stats.completionRatio(DateTime(today.year, today.month, i + 1)) *
                  100)
              .roundToDouble(),
        ),
    ];
    final monthRatio = dailySpots.isEmpty
        ? 0.0
        : dailySpots.map((s) => s.y).reduce((a, b) => a + b) /
            (dailySpots.length * 100);

    // This week's daily ratios (Weekly Progress card).
    final monday = DateTime(
        today.year, today.month, today.day - (today.weekday - 1));
    final weekDays = List.generate(
        7, (i) => DateTime(monday.year, monday.month, monday.day + i));
    final weekVals = [
      for (final d in weekDays)
        d.isAfter(today) ? -1.0 : stats.completionRatio(d) * 100,
    ];

    // Habit performance by 30-day consistency.
    final ranked = app.activeHabits
        .map((h) => (h, stats.consistency(h)))
        .toList()
      ..sort((a, b) => b.$2.compareTo(a.$2));

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            const Center(
              child: Text('Statistics',
                  style:
                      TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(height: 16),
            // -------------------------------------------- completion rate
            Entrance(
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: glassCard(context),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Completion Rate',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w800)),
                          Text(DateFormat('MMMM').format(today),
                              style: const TextStyle(
                                  color: SFColors.textSecondary,
                                  fontSize: 12)),
                          const SizedBox(height: 8),
                          Text('${(monthRatio * 100).round()}%',
                              style: const TextStyle(
                                  fontSize: 36, fontWeight: FontWeight.w900)),
                        ],
                      ),
                    ),
                    ProgressRing(
                      value: monthRatio,
                      color: SFColors.success,
                      size: 86,
                      stroke: 10,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // -------------------------------------------- your progress
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text('Your Progress',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            ),
            Entrance(
              delayMs: 60,
              child: Row(
                children: [
                  _StatCard(
                      icon: Icons.local_fire_department_rounded,
                      iconColor: SFColors.streakFire,
                      label: 'Current Streak',
                      value: '${user.currentStreak} Days',
                      mint: true),
                  const SizedBox(width: 10),
                  _StatCard(
                      icon: Icons.military_tech_rounded,
                      iconColor: SFColors.gold,
                      label: 'Longest Streak',
                      value: '${user.bestStreak} Days'),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Entrance(
              delayMs: 120,
              child: Row(
                children: [
                  _StatCard(
                      icon: Icons.task_alt_rounded,
                      iconColor: SFColors.success,
                      label: 'Completions',
                      value: '${user.totalCompletions}'),
                  const SizedBox(width: 10),
                  _StatCard(
                      icon: Icons.star_rounded,
                      iconColor: SFColors.gold,
                      label: 'Perfect Days',
                      value: '${user.perfectDays}',
                      mint: true),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // -------------------------------------------- weekly progress
            Entrance(
              delayMs: 180,
              child: _ChartCard(
                title: 'Weekly Progress',
                trailing: 'This week',
                height: 170,
                child: BarChart(
                  BarChartData(
                    maxY: 100,
                    gridData: const FlGridData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (v, meta) {
                            const labels = [
                              'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'
                            ];
                            final i = v.toInt();
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                  i >= 0 && i < labels.length
                                      ? labels[i]
                                      : '',
                                  style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: SFColors.textSecondary)),
                            );
                          },
                        ),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    barTouchData: BarTouchData(
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipColor: (_) => SFColors.ink,
                        getTooltipItem: (group, gi, rod, ri) =>
                            BarTooltipItem(
                          '${rod.toY.round()}%',
                          const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    barGroups: [
                      for (var i = 0; i < weekVals.length; i++)
                        BarChartGroupData(x: i, barRods: [
                          BarChartRodData(
                            toY: weekVals[i] < 0 ? 0 : weekVals[i],
                            width: 16,
                            borderRadius: BorderRadius.circular(8),
                            color: weekVals[i] >= 50
                                ? SFColors.success
                                : SFColors.mint,
                            backDrawRodData: BackgroundBarChartRodData(
                              show: true,
                              toY: 100,
                              color: SFColors.background,
                            ),
                          ),
                        ]),
                    ],
                  ),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                ),
              ),
            ),
            const SizedBox(height: 14),
            // -------------------------------------------- trends
            Entrance(
              delayMs: 240,
              child: _ChartCard(
                title: 'Trends',
                trailing: DateFormat('MMMM yyyy').format(today),
                height: 180,
                child: LineChart(
                  LineChartData(
                    minY: 0,
                    maxY: 100,
                    minX: 1,
                    maxX: DateTime(today.year, today.month + 1, 0)
                        .day
                        .toDouble(),
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: 50,
                      getDrawingHorizontalLine: (v) => FlLine(
                          color: SFColors.border.withOpacity(0.7),
                          strokeWidth: 1),
                    ),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: 50,
                          reservedSize: 34,
                          getTitlesWidget: (v, meta) => Text('${v.round()}%',
                              style: const TextStyle(
                                  fontSize: 10,
                                  color: SFColors.textSecondary)),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: 7,
                          getTitlesWidget: (v, meta) => Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text('${v.round()}',
                                style: const TextStyle(
                                    fontSize: 10,
                                    color: SFColors.textSecondary)),
                          ),
                        ),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: dailySpots.isEmpty
                            ? [const FlSpot(1, 0)]
                            : dailySpots,
                        isCurved: true,
                        curveSmoothness: 0.3,
                        preventCurveOverShooting: true,
                        barWidth: 2.5,
                        color: SFColors.ink,
                        dotData: FlDotData(
                          show: true,
                          checkToShowDot: (spot, bar) =>
                              spot.x % 7 == 1 || spot.x == elapsed.toDouble(),
                          getDotPainter: (spot, pct, bar, i) =>
                              FlDotCirclePainter(
                            radius: 3.5,
                            color: Colors.white,
                            strokeWidth: 2,
                            strokeColor: SFColors.ink,
                          ),
                        ),
                        belowBarData: BarAreaData(
                          show: true,
                          color: SFColors.ink.withOpacity(0.05),
                        ),
                      ),
                    ],
                  ),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                ),
              ),
            ),
            const SizedBox(height: 16),
            // -------------------------------------------- habit performance
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text('Habit Performance',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            ),
            ...List.generate(
              ranked.length.clamp(0, 8),
              (i) {
                final (habit, score) = ranked[i];
                final color = Color(habit.colorValue);
                return Entrance(
                  delayMs: 280 + 40 * i,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: glassCard(context),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(13),
                            color: color.withOpacity(0.22),
                          ),
                          child: Icon(sfIcon(habit.emoji),
                              size: 20, color: color),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(habit.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800)),
                              const SizedBox(height: 2),
                              Text('${(score * 100).round()}% Complete',
                                  style: const TextStyle(
                                      fontSize: 11.5,
                                      color: SFColors.textSecondary)),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 60,
                          child: LiquidBar(
                              value: score, color: color, height: 6),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.chevron_right_rounded,
                            color: SFColors.textSecondary, size: 20),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final bool mint;

  const _StatCard(
      {required this.icon,
      required this.iconColor,
      required this.label,
      required this.value,
      this.mint = false});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: glassCard(context, elevated: mint),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 24, color: iconColor),
            const SizedBox(height: 10),
            Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 11.5, color: SFColors.textSecondary)),
            const SizedBox(height: 2),
            Text(value,
                style: const TextStyle(
                    fontSize: 21, fontWeight: FontWeight.w900)),
          ],
        ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  final String title;
  final String? trailing;
  final double height;
  final Widget child;

  const _ChartCard(
      {required this.title,
      this.trailing,
      required this.height,
      required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: glassCard(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w800)),
              ),
              if (trailing != null)
                Text(trailing!,
                    style: const TextStyle(
                        fontSize: 11.5, color: SFColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(height: height, child: child),
        ],
      ),
    );
  }
}
