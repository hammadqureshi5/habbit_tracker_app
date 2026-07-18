import 'package:flutter/material.dart';

import '../services/db_service.dart';

class SettingsState extends ChangeNotifier {
  ThemeMode get themeMode {
    final v = DbService.settings.get('themeMode', defaultValue: 'dark') as String;
    switch (v) {
      case 'light':
        return ThemeMode.light;
      case 'system':
        return ThemeMode.system;
      default:
        return ThemeMode.dark;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await DbService.settings.put('themeMode', mode.name);
    notifyListeners();
  }

  bool get notificationsEnabled =>
      DbService.settings.get('notifications', defaultValue: true) as bool;

  Future<void> setNotificationsEnabled(bool v) async {
    await DbService.settings.put('notifications', v);
    notifyListeners();
  }
}
