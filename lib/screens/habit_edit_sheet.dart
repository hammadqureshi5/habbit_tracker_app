import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/sf_icons.dart';

/// Opens the add/edit habit sheet. Pass [habit] to edit an existing one.
Future<void> showHabitEditSheet(BuildContext context, {Habit? habit}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => _HabitEditSheet(habit: habit),
  );
}

class _HabitEditSheet extends StatefulWidget {
  final Habit? habit;
  const _HabitEditSheet({this.habit});

  @override
  State<_HabitEditSheet> createState() => _HabitEditSheetState();
}

class _HabitEditSheetState extends State<_HabitEditSheet> {
  late final TextEditingController _name =
      TextEditingController(text: widget.habit?.name ?? '');
  late final TextEditingController _subtitle =
      TextEditingController(text: widget.habit?.subtitle ?? '');
  late String _emoji = widget.habit?.emoji ?? '✅';
  late HabitType _type = widget.habit?.type ?? HabitType.binary;
  late int _goal = widget.habit?.goalValue ?? 30;
  late int _target = widget.habit?.targetCount ?? 1;
  late int _colorValue =
      widget.habit?.colorValue ?? SFColors.habitPalette.first.value;
  TimeOfDay? _reminder;

  @override
  void initState() {
    super.initState();
    final m = widget.habit?.reminderMinutes;
    if (m != null) _reminder = TimeOfDay(hour: m ~/ 60, minute: m % 60);
  }

  @override
  void dispose() {
    _name.dispose();
    _subtitle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.habit != null;
    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        builder: (context, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          children: [
            Text(isEdit ? 'Edit habit' : 'New habit',
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              decoration: _dec('e.g. Morning Meditation'),
              textCapitalization: TextCapitalization.sentences,
            ),
            if (!isEdit) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: const [
                  ('💧', 'Drink Water'),
                  ('📖', 'Read a Book'),
                  ('💪', 'Workout'),
                  ('🧘', 'Meditate'),
                ]
                    .map((p) => GestureDetector(
                          onTap: () => setState(() {
                            _name.text = p.$2;
                            _emoji = p.$1;
                          }),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: SFColors.card,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: SFColors.border),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(sfIcon(p.$1),
                                    size: 14, color: SFColors.inkSoft),
                                const SizedBox(width: 6),
                                Text(p.$2,
                                    style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700)),
                              ],
                            ),
                          ),
                        ))
                    .toList(),
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _subtitle,
              decoration: _dec('Subtitle (optional)'),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 18),
            const Text('Icon',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: sfIconChoices
                  .map((e) => GestureDetector(
                        onTap: () => setState(() => _emoji = e),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: _emoji == e
                                ? Color(_colorValue).withOpacity(0.22)
                                : SFColors.card,
                            border: Border.all(
                                color: _emoji == e
                                    ? Color(_colorValue)
                                    : SFColors.border),
                          ),
                          child: Icon(sfIcon(e),
                              size: 20,
                              color: _emoji == e
                                  ? Color(_colorValue)
                                  : SFColors.textSecondary),
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 18),
            const Text('Color',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              children: SFColors.habitPalette
                  .map((c) => GestureDetector(
                        onTap: () => setState(() => _colorValue = c.value),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: c,
                            border: Border.all(
                              color: _colorValue == c.value
                                  ? SFColors.ink
                                  : Colors.transparent,
                              width: 2.5,
                            ),
                          ),
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 18),
            const Text('Type',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(height: 8),
            SegmentedButton<HabitType>(
              segments: const [
                ButtonSegment(
                    value: HabitType.binary,
                    label: Text('Do it'),
                    icon: Icon(Icons.check_rounded, size: 16)),
                ButtonSegment(
                    value: HabitType.timeLimit,
                    label: Text('Limit'),
                    icon: Icon(Icons.timer_outlined, size: 16)),
                ButtonSegment(
                    value: HabitType.challenge,
                    label: Text('30-day'),
                    icon: Icon(Icons.emoji_events_outlined, size: 16)),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
            const SizedBox(height: 14),
            if (_type != HabitType.challenge) ...[
              const Text('Goal',
                  style:
                      TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: glassCard(context, radius: 16),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: SFColors.cardElevated,
                      ),
                      child: Icon(
                          _type == HabitType.timeLimit
                              ? Icons.timer_outlined
                              : Icons.adjust_rounded,
                          color: SFColors.ink,
                          size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Text(
                            _type == HabitType.timeLimit
                                ? 'Daily limit (min)'
                                : 'Times per day',
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w800))),
                    if (_type == HabitType.timeLimit) ...[
                      IconButton(
                          onPressed: () => setState(
                              () => _goal = (_goal - 15).clamp(5, 600)),
                          icon: const Icon(Icons.remove_circle_outline)),
                      Text('$_goal',
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 16)),
                      IconButton(
                          onPressed: () => setState(
                              () => _goal = (_goal + 15).clamp(5, 600)),
                          icon: const Icon(Icons.add_circle_outline)),
                    ] else ...[
                      IconButton(
                          onPressed: () => setState(
                              () => _target = (_target - 1).clamp(1, 10)),
                          icon: const Icon(Icons.remove_circle_outline)),
                      Text('$_target',
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 16)),
                      IconButton(
                          onPressed: () => setState(
                              () => _target = (_target + 1).clamp(1, 10)),
                          icon: const Icon(Icons.add_circle_outline)),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 10),
            const Text('Reminder',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(height: 8),
            Container(
              decoration: glassCard(context, radius: 16),
              child: ListTile(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: SFColors.cardElevated,
                  ),
                  child: const Icon(Icons.schedule_rounded,
                      color: SFColors.ink, size: 20),
                ),
                title: const Text('Time',
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                        _reminder == null
                            ? 'Off'
                            : _reminder!.format(context),
                        style: const TextStyle(
                            color: SFColors.textSecondary, fontSize: 13)),
                    if (_reminder == null)
                      const Icon(Icons.chevron_right_rounded,
                          color: SFColors.textSecondary)
                    else
                      IconButton(
                        icon: const Icon(Icons.close_rounded,
                            color: SFColors.danger, size: 20),
                        onPressed: () => setState(() => _reminder = null),
                      ),
                  ],
                ),
                onTap: () async {
                  final t = await showTimePicker(
                      context: context,
                      initialTime:
                          _reminder ?? const TimeOfDay(hour: 20, minute: 0));
                  if (t != null) setState(() => _reminder = t);
                },
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: SFColors.ink,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30)),
              ),
              onPressed: _save,
              child: Text(isEdit ? 'Save changes' : 'Create habit',
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 15)),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _dec(String hint) => InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: SFColors.card,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none),
      );

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Give your habit a name')));
      return;
    }
    final app = context.read<AppState>();
    final reminderMin =
        _reminder == null ? null : _reminder!.hour * 60 + _reminder!.minute;

    if (widget.habit != null) {
      final h = widget.habit!;
      h.name = name;
      h.subtitle = _subtitle.text.trim();
      h.emoji = _emoji;
      h.colorValue = _colorValue;
      h.type = _type;
      h.goalValue = _type == HabitType.timeLimit ? _goal : null;
      h.targetCount = _type == HabitType.binary ? _target : 1;
      h.reminderMinutes = reminderMin;
      await app.updateHabit(h);
    } else {
      await app.addHabit(Habit(
        id: 'h_${DateTime.now().microsecondsSinceEpoch}',
        name: name,
        subtitle: _subtitle.text.trim(),
        emoji: _emoji,
        colorValue: _colorValue,
        type: _type,
        goalValue: _type == HabitType.timeLimit ? _goal : null,
        targetCount: _type == HabitType.binary ? _target : 1,
        createdAt: DateTime.now(),
        order: app.activeHabits.length,
        reminderMinutes: reminderMin,
      ));
    }
    if (mounted) Navigator.pop(context);
  }
}
