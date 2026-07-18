import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../services/backup_service.dart';
import '../services/notification_service.dart';
import '../state/app_state.dart';
import '../state/settings_state.dart';
import '../theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsState>();
    final app = context.read<AppState>();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            const Text('Settings',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            _section(context, 'Appearance', [
              RadioListTile<ThemeMode>(
                value: ThemeMode.dark,
                groupValue: settings.themeMode,
                onChanged: (v) => settings.setThemeMode(v!),
                title: const Text('Dark (recommended)',
                    style: TextStyle(fontSize: 14)),
                activeColor: SFColors.success,
              ),
              RadioListTile<ThemeMode>(
                value: ThemeMode.light,
                groupValue: settings.themeMode,
                onChanged: (v) => settings.setThemeMode(v!),
                title: const Text('Light', style: TextStyle(fontSize: 14)),
                activeColor: SFColors.success,
              ),
              RadioListTile<ThemeMode>(
                value: ThemeMode.system,
                groupValue: settings.themeMode,
                onChanged: (v) => settings.setThemeMode(v!),
                title: const Text('System', style: TextStyle(fontSize: 14)),
                activeColor: SFColors.success,
              ),
            ]),
            const SizedBox(height: 14),
            _section(context, 'Notifications', [
              SwitchListTile(
                value: settings.notificationsEnabled,
                activeColor: SFColors.success,
                title: const Text('Daily reminders',
                    style: TextStyle(fontSize: 14)),
                subtitle: const Text(
                    'Bedtime at 10:45 PM · "Feel proud" prompt at 9 PM · per-habit times in habit editor',
                    style: TextStyle(
                        color: SFColors.textSecondary, fontSize: 11.5)),
                onChanged: (v) async {
                  await settings.setNotificationsEnabled(v);
                  await NotificationService.syncFromHabits(
                      app.allHabits, v);
                },
              ),
            ]),
            const SizedBox(height: 14),
            _section(context, 'Data', [
              ListTile(
                leading: const Icon(Icons.file_download_outlined,
                    color: SFColors.info),
                title: const Text('Export backup (JSON)',
                    style: TextStyle(fontSize: 14)),
                onTap: () => _export(context, json: true),
              ),
              ListTile(
                leading: const Icon(Icons.table_chart_outlined,
                    color: SFColors.info),
                title: const Text('Export history (CSV)',
                    style: TextStyle(fontSize: 14)),
                onTap: () => _export(context, json: false),
              ),
              ListTile(
                leading: const Icon(Icons.file_upload_outlined,
                    color: SFColors.warning),
                title: const Text('Import backup (JSON)',
                    style: TextStyle(fontSize: 14)),
                subtitle: const Text('Paste a previously exported backup',
                    style: TextStyle(
                        color: SFColors.textSecondary, fontSize: 11.5)),
                onTap: () => _import(context),
              ),
            ]),
            const SizedBox(height: 14),
            _section(context, 'About', [
              const ListTile(
                leading: Text('🔥', style: TextStyle(fontSize: 24)),
                title: Text('StreakForge',
                    style: TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text(
                    'v1.0 · Your personal consistency coach.\n100% offline — your data never leaves this device.',
                    style: TextStyle(
                        color: SFColors.textSecondary, fontSize: 12)),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _section(BuildContext context, String title, List<Widget> children) {
    return Container(
      decoration: glassCard(context),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(title,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: SFColors.textSecondary)),
          ),
          ...children,
        ],
      ),
    );
  }

  Future<void> _export(BuildContext context, {required bool json}) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final path =
          json ? await BackupService.exportJson() : await BackupService.exportCsv();
      // Also copy the file content so it can be pasted anywhere.
      if (json) {
        await Clipboard.setData(
            ClipboardData(text: await File(path).readAsString()));
      }
      messenger.showSnackBar(SnackBar(
        content: Text(json
            ? 'Backup saved & copied to clipboard\n$path'
            : 'CSV saved to\n$path'),
        duration: const Duration(seconds: 5),
      ));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Export failed: $e')));
    }
  }

  Future<void> _import(BuildContext context) async {
    final app = context.read<AppState>();
    final controller = TextEditingController();
    // Pre-fill from clipboard if it looks like a backup.
    final clip = await Clipboard.getData(Clipboard.kTextPlain);
    if (clip?.text != null && clip!.text!.contains('"StreakForge"')) {
      controller.text = clip.text!;
    }
    if (!context.mounted) return;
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
            const Text('Import backup',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            const Text(
                'Paste the JSON from a previous export. Existing habits with matching IDs will be overwritten.',
                style:
                    TextStyle(color: SFColors.textSecondary, fontSize: 12)),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              maxLines: 6,
              style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
              decoration: InputDecoration(
                hintText: '{ "app": "StreakForge", ... }',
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
                onPressed: () async {
                  final nav = Navigator.of(sheetCtx);
                  final messenger = ScaffoldMessenger.of(context);
                  try {
                    final (h, l) =
                        await BackupService.importJson(controller.text);
                    await app.reloadFromDisk();
                    nav.pop();
                    messenger.showSnackBar(SnackBar(
                        content:
                            Text('Imported $h habits and $l log entries ✅')));
                  } catch (e) {
                    messenger.showSnackBar(SnackBar(
                        content: Text('Import failed — invalid backup ($e)')));
                  }
                },
                child: const Text('Import'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
