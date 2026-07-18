import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'analytics_screen.dart';
import 'habit_edit_sheet.dart';
import 'manage_screen.dart';
import 'month_screen.dart';
import 'settings_screen.dart';
import 'today_screen.dart';
import 'week_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _screens = [
    TodayScreen(),
    WeekScreen(),
    MonthScreen(),
    AnalyticsScreen(),
    ManageScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        switchInCurve: Curves.easeInOut,
        switchOutCurve: Curves.easeInOut,
        transitionBuilder: (child, anim) => FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween<Offset>(
                    begin: const Offset(0.03, 0), end: Offset.zero)
                .animate(anim),
            child: child,
          ),
        ),
        child: KeyedSubtree(
            key: ValueKey(_index), child: _screens[_index]),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.fromLTRB(14, 0, 14, 10),
          height: 62,
          decoration: BoxDecoration(
            color: SFColors.card,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: SFColors.border),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x14141E1E),
                  blurRadius: 18,
                  offset: Offset(0, 6)),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _NavItem(
                  icon: Icons.home_rounded,
                  active: _index == 0,
                  onTap: () => setState(() => _index = 0)),
              _NavItem(
                  icon: Icons.grid_view_rounded,
                  active: _index == 1,
                  onTap: () => setState(() => _index = 1)),
              _NavItem(
                  icon: Icons.calendar_today_rounded,
                  active: _index == 2,
                  onTap: () => setState(() => _index = 2)),
              _PlusButton(onTap: () => _showQuickAdd(context)),
              _NavItem(
                  icon: Icons.access_time_rounded,
                  active: _index == 3,
                  onTap: () => setState(() => _index = 3)),
              _NavItem(
                  icon: Icons.checklist_rounded,
                  active: _index == 4,
                  onTap: () => setState(() => _index = 4)),
              _NavItem(
                  icon: Icons.person_outline_rounded,
                  active: _index == 5,
                  onTap: () => setState(() => _index = 5)),
            ],
          ),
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
              leading: const Icon(Icons.flag_rounded, color: SFColors.ink),
              title: const Text('New habit'),
              subtitle: const Text('Add a habit or 30-day challenge',
                  style:
                      TextStyle(color: SFColors.textSecondary, fontSize: 12)),
              onTap: () {
                Navigator.pop(sheetCtx);
                showHabitEditSheet(context);
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.edit_note_rounded, color: SFColors.ink),
              title: const Text('Note for today'),
              subtitle: const Text('A quick journal line for this day',
                  style:
                      TextStyle(color: SFColors.textSecondary, fontSize: 12)),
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
    final today = dateOnly(DateTime.now());
    final controller = TextEditingController(text: app.dayNote(today));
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
            Text('Note · ${DateFormat('EEE, d MMM').format(today)}',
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
                  app.setDayNote(today, controller.text.trim());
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

class _NavItem extends StatelessWidget {
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _NavItem(
      {required this.icon, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: active ? SFColors.ink : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon,
            size: 21,
            color: active ? Colors.white : SFColors.textSecondary),
      ),
    );
  }
}

class _PlusButton extends StatelessWidget {
  final VoidCallback onTap;

  const _PlusButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: const BoxDecoration(
          color: Color(0xFFF1EFE9),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.add_rounded, size: 24, color: SFColors.ink),
      ),
    );
  }
}
