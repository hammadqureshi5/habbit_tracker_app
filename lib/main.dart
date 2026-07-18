import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'screens/home_shell.dart';
import 'services/db_service.dart';
import 'services/notification_service.dart';
import 'state/app_state.dart';
import 'state/settings_state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DbService.init();
  await NotificationService.init();

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  runApp(const StreakForgeApp());
}

class StreakForgeApp extends StatefulWidget {
  const StreakForgeApp({super.key});

  @override
  State<StreakForgeApp> createState() => _StreakForgeAppState();
}

class _StreakForgeAppState extends State<StreakForgeApp> {
  final _app = AppState();
  final _settings = SettingsState();

  @override
  void initState() {
    super.initState();
    // Sync reminders once per launch.
    NotificationService.syncFromHabits(
        _app.allHabits, _settings.notificationsEnabled);
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AppState>.value(value: _app),
        ChangeNotifierProvider<SettingsState>.value(value: _settings),
      ],
      child: Consumer<SettingsState>(
        builder: (context, settings, _) => MaterialApp(
          title: 'StreakForge',
          debugShowCheckedModeBanner: false,
          themeMode: settings.themeMode,
          theme: buildLightTheme(),
          darkTheme: buildDarkTheme(),
          home: const HomeShell(),
        ),
      ),
    );
  }
}
