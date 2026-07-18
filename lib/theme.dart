import 'package:flutter/material.dart';

/// StreakForge design system — "Cozy Light" palette.
/// White surfaces, black (ink) as the primary accent, mint for completion.
/// Spec: claude.ai/design ui_kits/streakforge (FLUTTER_HANDOFF.md).
class SFColors {
  // ---- Surfaces ----
  static const background = Color(0xFFF5F4F1); // warm off-white app bg
  static const card = Color(0xFFFFFFFF); // cards, inputs
  static const cardElevated = Color(0xFFE5F0EA); // mintCard: completed/highlight
  static const cardAlt = Color(0xFFFFFFFF); // bottom sheets / nav bar
  static const border = Color(0xFFECEAE6); // hairline dividers, borders

  // ---- Text + ink (black is the accent) ----
  static const textPrimary = Color(0xFF1B1B1B);
  static const textSecondary = Color(0xFF9B9B9B);
  static const ink = Color(0xFF1B1B1B); // black CTAs, active nav, selected chips
  static const inkSoft = Color(0xFF3A3A3A); // secondary emphasis text

  // ---- Accents ----
  static const mint = Color(0xFFA9E3C5); // soft completed fill
  static const mintDeep = Color(0xFF7CCFA6); // check circles
  static const success = Color(0xFF3EC13B); // vivid stats green (bars/rings)
  static const warning = Color(0xFFE6A700); // amber, readable on white
  static const danger = Color(0xFFFF6B6B);
  static const info = Color(0xFF6BA4E0); // detail bars, water blue
  static const streakFire = Color(0xFFFF6B35);
  static const gold = Color(0xFFE0A82B);
  static const pink = Color(0xFFF3C9CE);
  static const lavender = Color(0xFFB18AE0); // greeting / name accent

  /// Accent palette assigned to habits — pastel-deep so it reads on white.
  static const habitPalette = <Color>[
    mintDeep, info, streakFire, Color(0xFFB18AE0), warning,
    success, Color(0xFFE58BA0), Color(0xFF5BC8C8),
    Color(0xFFDF9A4D), Color(0xFF8FA5E5),
  ];
}

ThemeData buildLightTheme() {
  final base = ThemeData.light(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: SFColors.background,
    colorScheme: const ColorScheme.light(
      primary: SFColors.ink,
      onPrimary: Colors.white,
      secondary: SFColors.mintDeep,
      surface: SFColors.card,
      error: SFColors.danger,
      onSurface: SFColors.textPrimary,
    ),
    textTheme: base.textTheme
        .apply(
          bodyColor: SFColors.textPrimary,
          displayColor: SFColors.textPrimary,
          fontFamily: 'Fraunces',
        ),
    cardColor: SFColors.card,
    dividerColor: SFColors.border,
    splashFactory: InkRipple.splashFactory,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: SFColors.ink,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        textStyle: const TextStyle(
            fontFamily: 'Fraunces', fontWeight: FontWeight.w700),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: SFColors.ink,
      contentTextStyle: TextStyle(color: Colors.white, fontFamily: 'Fraunces'),
      behavior: SnackBarBehavior.floating,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: SFColors.background,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: SFColors.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
    }),
  ).copyWith(
    typography: Typography.material2021(platform: TargetPlatform.android),
  );
}

/// Card decoration used across the app: white surface, hairline border,
/// soft shadow. [elevated] switches to the mint highlight surface used for
/// completed / featured cards; [tint] blends a hint of the habit color in.
BoxDecoration glassCard(BuildContext context,
    {Color? tint, double radius = 18, bool elevated = false}) {
  final surface = elevated ? SFColors.cardElevated : SFColors.card;
  return BoxDecoration(
    borderRadius: BorderRadius.circular(radius),
    color: tint == null
        ? surface
        : Color.alphaBlend(tint.withOpacity(elevated ? 0.08 : 0.04), surface),
    border: Border.all(color: SFColors.border),
    boxShadow: const [
      BoxShadow(
        color: Color(0x11141E1E),
        blurRadius: 14,
        offset: Offset(0, 4),
      ),
    ],
  );
}
