import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'celebrations.dart';
import 'common.dart';
import 'confetti.dart';
import 'sf_icons.dart';

/// A single habit row on the Today screen: animated icon, name, streak,
/// and a checkbox with progress ring. Fires confetti + haptics on check.
class HabitCard extends StatefulWidget {
  final Habit habit;
  final DateTime day;

  const HabitCard({super.key, required this.habit, required this.day});

  @override
  State<HabitCard> createState() => _HabitCardState();
}

class _HabitCardState extends State<HabitCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounce = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );
  int _burst = 0;

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  Color get _color => Color(widget.habit.colorValue);

  Future<void> _handleTap() async {
    final app = context.read<AppState>();
    final habit = widget.habit;

    if (habit.type == HabitType.timeLimit) {
      await _askMinutes();
      return;
    }

    final wasDone = app.logFor(habit.id, widget.day)?.completed ?? false;
    final event = await app.toggleHabit(habit, widget.day);
    final nowDone = app.logFor(habit.id, widget.day)?.completed ?? false;

    if (!wasDone && (nowDone || habit.targetCount > 1)) {
      HapticFeedback.mediumImpact();
      _bounce.forward(from: 0);
      if (nowDone) setState(() => _burst++);
    }
    if (event != CelebrationEvent.none && mounted) {
      await showCelebration(context, event);
    }
  }

  Future<void> _askMinutes() async {
    final habit = widget.habit;
    final app = context.read<AppState>();
    final existing = app.logFor(habit.id, widget.day)?.value ??
        habit.goalValue ??
        30;
    var minutes = existing.toDouble();
    final goal = (habit.goalValue ?? 30).toDouble();
    final max = (goal * 2).clamp(60.0, 600.0);

    final result = await showModalBottomSheet<int>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheet) {
          final over = minutes > goal;
          final warn = !over && minutes > goal * 5 / 6;
          final color = over
              ? SFColors.danger
              : warn
                  ? SFColors.warning
                  : SFColors.success;
          return Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(sfIcon(habit.emoji), size: 20, color: _color),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(habit.name,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text('Goal: stay under ${habit.goalValue} min',
                    style: const TextStyle(
                        color: SFColors.textSecondary, fontSize: 13)),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    '${minutes.round()} min',
                    style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        color: color),
                  ),
                ),
                Slider(
                  value: minutes.clamp(0, max),
                  min: 0,
                  max: max,
                  divisions: max ~/ 5,
                  activeColor: color,
                  onChanged: (v) => setSheet(() => minutes = v),
                ),
                if (over)
                  const Text('Over the limit — tomorrow is a new day.',
                      style:
                          TextStyle(color: SFColors.danger, fontSize: 13)),
                if (warn)
                  const Text('Getting close to the limit!',
                      style:
                          TextStyle(color: SFColors.warning, fontSize: 13)),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: color),
                    onPressed: () =>
                        Navigator.pop(context, minutes.round()),
                    child: const Text('Log time',
                        style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Colors.black87)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    if (result != null && mounted) {
      final wasDone = app.logFor(habit.id, widget.day)?.completed ?? false;
      final event = await app.setLimitValue(habit, widget.day, result);
      final nowDone = app.logFor(habit.id, widget.day)?.completed ?? false;
      if (nowDone && !wasDone) {
        HapticFeedback.mediumImpact();
        _bounce.forward(from: 0);
        setState(() => _burst++);
      }
      if (event != CelebrationEvent.none && mounted) {
        await showCelebration(context, event);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final habit = widget.habit;
    final log = app.logFor(habit.id, widget.day);
    final done = log?.completed ?? false;
    final streak = app.stats.habitStreak(habit.id);

    final double progress;
    if (habit.targetCount > 1) {
      progress = ((log?.value ?? 0) / habit.targetCount).clamp(0.0, 1.0);
    } else if (habit.type == HabitType.timeLimit && log?.value != null) {
      progress = done ? 1.0 : 0.0;
    } else {
      progress = done ? 1.0 : 0.0;
    }

    return ScaleTransition(
      scale: TweenSequence<double>([
        TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.05), weight: 1),
        TweenSequenceItem(tween: Tween(begin: 1.05, end: 1.0), weight: 1),
      ]).animate(
          CurvedAnimation(parent: _bounce, curve: Curves.easeInOut)),
      child: Stack(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: glassCard(context,
                tint: done ? _color : null, elevated: done),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: _handleTap,
              onLongPress: () => _showDetail(context, log),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(sfIcon(habit.emoji),
                                  size: 16, color: _color),
                              if (habit.reminderMinutes != null) ...[
                                const SizedBox(width: 7),
                                Text(
                                  _fmtTime(habit.reminderMinutes!),
                                  style: const TextStyle(
                                      color: SFColors.textSecondary,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.3),
                                ),
                              ],
                              const Spacer(),
                              StreakFlame(streak: streak),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            habit.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 15.5, fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _subtitle(app),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                color: done
                                    ? SFColors.mintDeep
                                    : SFColors.textSecondary,
                                fontSize: 12),
                          ),
                          if (habit.isChallenge) ...[
                            const SizedBox(height: 6),
                            LiquidBar(
                              value: app.stats.challengeProgress(habit) /
                                  habit.challengeDays,
                              color: _color,
                              height: 5,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    _CheckRing(
                      done: done,
                      progress: progress,
                      color: _color,
                      label: habit.targetCount > 1
                          ? '${log?.value ?? 0}/${habit.targetCount}'
                          : (habit.type == HabitType.timeLimit &&
                                  log?.value != null
                              ? '${log!.value}m'
                              : null),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                width: 120,
                height: 90,
                child: ConfettiBurst(burst: _burst, baseColor: _color),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _fmtTime(int minutesAfterMidnight) {
    final h24 = minutesAfterMidnight ~/ 60;
    final min = minutesAfterMidnight % 60;
    var h = h24 % 12;
    if (h == 0) h = 12;
    return '${h.toString().padLeft(2, '0')}:${min.toString().padLeft(2, '0')} '
        '${h24 < 12 ? 'am' : 'pm'}';
  }

  String _subtitle(AppState app) {
    final habit = widget.habit;
    if (habit.isChallenge) {
      final day = app.stats.challengeDay(habit);
      return 'Day $day of ${habit.challengeDays}';
    }
    if (habit.type == HabitType.timeLimit) {
      return '${habit.subtitle}  ·  limit ${habit.goalValue} min';
    }
    return habit.subtitle;
  }

  void _showDetail(BuildContext context, DailyLog? log) {
    final habit = widget.habit;
    final controller = TextEditingController(text: log?.notes ?? '');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(sfIcon(habit.emoji), size: 20, color: _color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(habit.name,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Note for this day…',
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
                  context
                      .read<AppState>()
                      .setNote(habit, widget.day, controller.text.trim());
                  Navigator.pop(context);
                },
                child: const Text('Save note'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckRing extends StatelessWidget {
  final bool done;
  final double progress;
  final Color color;
  final String? label;

  const _CheckRing(
      {required this.done,
      required this.progress,
      required this.color,
      this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ProgressRing(
          value: done ? 1 : progress,
          color: done ? SFColors.mintDeep : color,
          size: 42,
          stroke: 3.5,
          center: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, anim) =>
                ScaleTransition(scale: anim, child: child),
            child: done
                ? Container(
                    key: const ValueKey('done'),
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(
                        shape: BoxShape.circle, color: SFColors.mintDeep),
                    child: const Icon(Icons.check_rounded,
                        color: Colors.white, size: 19),
                  )
                : Icon(Icons.circle_outlined,
                    key: const ValueKey('todo'),
                    color: color.withOpacity(0.35),
                    size: 18),
          ),
        ),
        if (label != null) ...[
          const SizedBox(height: 2),
          Text(label!,
              style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: done ? SFColors.mintDeep : SFColors.textSecondary)),
        ],
      ],
    );
  }
}
