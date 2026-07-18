import 'package:flutter/material.dart';

/// StreakForge design system - "Dark Premium" palette.
class SFColors {
  static const background = Color(0xFF0D1117);
  static const card = Color(0xFF161B22);
  static const cardElevated = Color(0xFF30363D);
  static const cardAlt = Color(0xFF1C2128);
  static const border = Color(0xFF30363D);
  static const textPrimary = Color(0xFFE6EDF3);
  static const textSecondary = Color(0xFF8B949E);
  static const success = Color(0xFF00D4AA);
  static const warning = Color(0xFFFFD93D);
  static const danger = Color(0xFFFF6B6B);
  static const info = Color(0xFF4D96FF);
  static const streakFire = Color(0xFFFF6B35);
  static const gold = Color(0xFFFFC53D);

  /// Accent palette assigned to habits.
  static const habitPalette = <Color>[
    success, info, streakFire, Color(0xFFB180F0), warning,
    Color(0xFF3DDC97), Color(0xFFFF8FA3), Color(0xFF64DFDF),
    Color(0xFFFFA94D), Color(0xFF9DB4FF),
  ];
}

ThemeData buildDarkTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: SFColors.background,
    colorScheme: const ColorScheme.dark(
      primary: SFColors.success,
      secondary: SFColors.info,
      surface: SFColors.card,
      error: SFColors.danger,
      onPrimary: Color(0xFF06251F),
      onSurface: SFColors.textPrimary,
    ),
    textTheme: base.textTheme.apply(
      bodyColor: SFColors.textPrimary,
      displayColor: SFColors.textPrimary,
    ),
    cardColor: SFColors.card,
    dividerColor: SFColors.border,
    splashFactory: InkRipple.splashFactory,
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: SFColors.cardElevated,
      contentTextStyle: TextStyle(color: SFColors.textPrimary),
      behavior: SnackBarBehavior.floating,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: SFColors.cardAlt,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: SFColors.cardAlt,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
    }),
  );
}

ThemeData buildLightTheme() {
  final base = ThemeData.light(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: const Color(0xFFF4F6FA),
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF00A886),
      secondary: SFColors.info,
      surface: Colors.white,
      error: SFColors.danger,
    ),
    cardColor: Colors.white,
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
    }),
  );
}

/// Glassmorphism card decoration used across the app.
BoxDecoration glassCard(BuildContext context,
    {Color? tint, double radius = 20, bool elevated = false}) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  final surface = dark
      ? (elevated ? SFColors.cardElevated : SFColors.card)
      : Colors.white;
  return BoxDecoration(
    borderRadius: BorderRadius.circular(radius),
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        (tint ?? surface).withOpacity(dark ? 0.16 : 0.10),
        surface.withOpacity(dark ? 0.92 : 1.0),
      ],
    ),
    border: Border.all(
      color: (tint ?? SFColors.border).withOpacity(dark ? 0.35 : 0.20),
      width: 1,
    ),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(dark ? 0.35 : 0.08),
        blurRadius: 14,
        offset: const Offset(0, 6),
      ),
    ],
  );
}
