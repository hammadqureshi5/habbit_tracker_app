import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'habit_edit_sheet.dart';

class ManageScreen extends StatelessWidget {
  const ManageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final habits = app.activeHabits;
    final archived = app.archivedHabits;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: SFColors.success,
        foregroundColor: Colors.black87,
        onPressed: () => showHabitEditSheet(context),
        icon: const Icon(Icons.add_rounded),
        label:
            const Text('New habit', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Text('Habits',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text('Long-press and drag to reorder',
                  style:
                      TextStyle(color: SFColors.textSecondary, fontSize: 12)),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ReorderableListView.builder(
                padding: const EdgeInsets.only(bottom: 96),
                itemCount: habits.length,
                onReorder: (a, b) => app.reorder(a, b),
                footer: archived.isEmpty
                    ? null
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.fromLTRB(20, 18, 20, 6),
                            child: Text('Archived',
                                style: TextStyle(
                                    color: SFColors.textSecondary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13)),
                          ),
                          ...archived.map((h) => _HabitTile(
                              key: ValueKey('arch_${h.id}'),
                              habit: h,
                              archived: true)),
                        ],
                      ),
                itemBuilder: (context, i) => _HabitTile(
                    key: ValueKey(habits[i].id), habit: habits[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitTile extends StatelessWidget {
  final Habit habit;
  final bool archived;

  const _HabitTile({super.key, required this.habit, this.archived = false});

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppState>();
    final color = Color(habit.colorValue);
    return Opacity(
      opacity: archived ? 0.55 : 1,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: glassCard(context, radius: 16),
        child: ListTile(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.18),
              border: Border.all(color: color.withOpacity(0.4)),
            ),
            child: Center(
                child:
                    Text(habit.emoji, style: const TextStyle(fontSize: 18))),
          ),
          title: Text(habit.name,
              style:
                  const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700)),
          subtitle: Text(
            switch (habit.type) {
              HabitType.timeLimit => 'Limit · ${habit.goalValue} min/day',
              HabitType.challenge =>
                '30-day challenge · day ${app.stats.challengeDay(habit)}',
              HabitType.binary => habit.targetCount > 1
                  ? '${habit.targetCount}× per day'
                  : 'Daily habit',
            },
            style:
                const TextStyle(color: SFColors.textSecondary, fontSize: 11.5),
          ),
          trailing: PopupMenuButton<String>(
            color: SFColors.cardElevated,
            icon: const Icon(Icons.more_vert_rounded,
                color: SFColors.textSecondary),
            onSelected: (v) async {
              switch (v) {
                case 'edit':
                  showHabitEditSheet(context, habit: habit);
                case 'archive':
                  await app.setArchived(habit, !archived);
                case 'delete':
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (dctx) => AlertDialog(
                      title: const Text('Delete habit?'),
                      content: Text(
                          '"${habit.name}" and all its history will be removed. This cannot be undone.'),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(dctx, false),
                            child: const Text('Cancel')),
                        TextButton(
                            onPressed: () => Navigator.pop(dctx, true),
                            child: const Text('Delete',
                                style:
                                    TextStyle(color: SFColors.danger))),
                      ],
                    ),
                  );
                  if (ok == true) await app.deleteHabit(habit);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'edit', child: Text('Edit')),
              PopupMenuItem(
                  value: 'archive',
                  child: Text(archived ? 'Unarchive' : 'Archive')),
              const PopupMenuItem(
                  value: 'delete',
                  child:
                      Text('Delete', style: TextStyle(color: SFColors.danger))),
            ],
          ),
        ),
      ),
    );
  }
}
