import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final stats = app.stats;
    final user = app.userStats;
    final today = dateOnly(DateTime.now());

    // Daily completion % for the current month.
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

    // Weekly averages, last 5 weeks (0 = this week).
    final weekly = <double>[];
    for (var w = 4; w >= 0; w--) {
      final monday = DateTime(
          today.year, today.month, today.day - (today.weekday - 1) - 7 * w);
      var sum = 0.0;
      var n = 0;
      for (var d = 0; d < 7; d++) {
        final day = DateTime(monday.year, monday.month, monday.day + d);
        if (day.isAfter(today)) break;
        sum += stats.completionRatio(day);
        n++;
      }
      weekly.add(n == 0 ? 0 : sum / n * 100);
    }

    // Top habits by 30-day consistency.
    final ranked = app.activeHabits
        .map((h) => (h, stats.consistency(h)))
        .toList()
      ..sort((a, b) => b.$2.compareTo(a.$2));

    final weekColors = [
      SFColors.info,
      const Color(0xFFB180F0),
      SFColors.warning,
      SFColors.streakFire,
      SFColors.success,
    ];

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            const Text('Analytics',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),
            // ------------------------------------------------ stat cards
            Entrance(
              child: Row(
                children: [
                  _StatCard(
                      emoji: '🔥',
                      label: 'Current streak',
                      value: '${user.currentStreak}',
                      color: SFColors.streakFire),
                  const SizedBox(width: 10),
                  _StatCard(
                      emoji: '🏅',
                      label: 'Best streak',
                      value: '${user.bestStreak}',
                      color: SFColors.gold),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Entrance(
              delayMs: 60,
              child: Row(
                children: [
                  _StatCard(
                      emoji: '✅',
                      label: 'Completions',
                      value: '${user.totalCompletions}',
                      color: SFColors.success),
                  const SizedBox(width: 10),
                  _StatCard(
                      emoji: '🌟',
                      label: 'Perfect days',
                      value: '${user.perfectDays}',
                      color: SFColors.info),
                ],
              ),
            ),
            const SizedBox(height: 18),
            // ------------------------------------------------ line chart
            Entrance(
              delayMs: 120,
              child: _ChartCard(
                title: 'Daily completion — ${DateFormat('MMMM').format(today)}',
                height: 200,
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
                      horizontalInterval: 25,
                      getDrawingHorizontalLine: (v) => FlLine(
                          color: SFColors.border.withOpacity(0.4),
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
                          interval: 25,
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
                        barWidth: 3,
                        gradient: const LinearGradient(colors: [
                          SFColors.info,
                          SFColors.success,
                        ]),
                        dotData: const FlDotData(show: false),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              SFColors.success.withOpacity(0.25),
                              SFColors.success.withOpacity(0.0),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                ),
              ),
            ),
            const SizedBox(height: 14),
            // ------------------------------------------------ bar chart
            Entrance(
              delayMs: 180,
              child: _ChartCard(
                title: 'Weekly comparison',
                height: 190,
                child: BarChart(
                  BarChartData(
                    maxY: 100,
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: 25,
                      getDrawingHorizontalLine: (v) => FlLine(
                          color: SFColors.border.withOpacity(0.4),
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
                          interval: 25,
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
                          getTitlesWidget: (v, meta) {
                            final labels = [
                              '4w ago', '3w ago', '2w ago', 'Last wk', 'This wk'
                            ];
                            final i = v.toInt();
                            return Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                  i >= 0 && i < labels.length ? labels[i] : '',
                                  style: const TextStyle(
                                      fontSize: 9.5,
                                      color: SFColors.textSecondary)),
                            );
                          },
                        ),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    barTouchData: BarTouchData(
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipColor: (_) => SFColors.cardElevated,
                        getTooltipItem: (group, gi, rod, ri) =>
                            BarTooltipItem(
                          '${rod.toY.round()}%',
                          const TextStyle(
                              color: SFColors.textPrimary,
                              fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    barGroups: [
                      for (var i = 0; i < weekly.length; i++)
                        BarChartGroupData(x: i, barRods: [
                          BarChartRodData(
                            toY: weekly[i],
                            width: 22,
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(7)),
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                weekColors[i].withOpacity(0.55),
                                weekColors[i],
                              ],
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
            // ------------------------------------------------ donut
            Entrance(
              delayMs: 240,
              child: _ChartCard(
                title: 'This month overall',
                height: 200,
                child: Row(
                  children: [
                    Expanded(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: monthRatio),
                            duration: const Duration(milliseconds: 1100),
                            curve: Curves.easeOutCubic,
                            builder: (context, v, _) => PieChart(
                              PieChartData(
                                startDegreeOffset: -90,
                                sectionsSpace: 0,
                                centerSpaceRadius: 52,
                                sections: [
                                  PieChartSectionData(
                                    value: (v * 100).clamp(0.001, 100),
                                    color: SFColors.success,
                                    radius: 20,
                                    showTitle: false,
                                  ),
                                  PieChartSectionData(
                                    value: (100 - v * 100).clamp(0.001, 100),
                                    color:
                                        SFColors.cardElevated.withOpacity(0.5),
                                    radius: 16,
                                    showTitle: false,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('${(monthRatio * 100).round()}%',
                                  style: const TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w800,
                                      color: SFColors.success)),
                              const Text('completed',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: SFColors.textSecondary)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            // ------------------------------------------------ top habits
            Entrance(
              delayMs: 300,
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                decoration: glassCard(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Top habits · 30 days',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    ...List.generate(
                      ranked.length.clamp(0, 8),
                      (i) {
                        final (habit, score) = ranked[i];
                        final medal = switch (i) {
                          0 => '🥇',
                          1 => '🥈',
                          2 => '🥉',
                          _ => '  ${i + 1}.',
                        };
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 7),
                          child: Row(
                            children: [
                              SizedBox(
                                  width: 34,
                                  child: Text(medal,
                                      style: const TextStyle(fontSize: 16))),
                              Text(habit.emoji,
                                  style: const TextStyle(fontSize: 15)),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(habit.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600)),
                              ),
                              SizedBox(
                                width: 70,
                                child: LiquidBar(
                                    value: score,
                                    color: Color(habit.colorValue),
                                    height: 6),
                              ),
                              SizedBox(
                                width: 44,
                                child: Text(
                                  '${(score * 100).round()}%',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: Color(habit.colorValue)),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 4),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String emoji;
  final String label;
  final String value;
  final Color color;

  const _StatCard(
      {required this.emoji,
      required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: glassCard(context, tint: color),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value,
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: color)),
                  Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 11, color: SFColors.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  final String title;
  final double height;
  final Widget child;

  const _ChartCard(
      {required this.title, required this.height, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: glassCard(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          SizedBox(height: height, child: child),
        ],
      ),
    );
  }
}
