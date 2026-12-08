import 'package:flutter/material.dart';

/// Exact Yuni color palette preserved from the approved commonroom-preview UI.
class YuniColors {
  const YuniColors._();

  static const Color paper = Color(0xFFF5FAF7);
  static const Color ink = Color(0xFF1C2A26);
  static const Color mutedInk = Color(0xFF55675D);
  static const Color line = Color(0xFFE1E6E2);

  static const Color emerald = Color(0xFF10B981);
  static const Color emeraldDark = Color(0xFF132A24);
  static const Color forest = Color(0xFF246347);
  static const Color teal = Color(0xFF0F766E);

  static const Color amber = Color(0xFFFBBF24);
  static const Color amberSoft = Color(0xFFFDE68A);
  static const Color coral = Color(0xFFFB7185);

  static const Color mintBg = Color(0xFFDCFCE7);
  static const Color mintBorder = Color(0xFFBBF7D0);
  static const Color peachBg = Color(0xFFFFEDD5);
  static const Color peachBorder = Color(0xFFFED7AA);
  static const Color lilacBg = Color(0xFFEDE9FE);
  static const Color lilacBorder = Color(0xFFDDD6FE);
}

ThemeData buildYuniTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: YuniColors.paper,
    colorScheme: ColorScheme.fromSeed(
      seedColor: YuniColors.emerald,
      surface: YuniColors.paper,
      onSurface: YuniColors.ink,
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        fontSize: 25,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.7,
        color: YuniColors.ink,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: YuniColors.ink,
      ),
      titleMedium: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: YuniColors.ink,
      ),
      bodyMedium: TextStyle(
        fontSize: 13.5,
        height: 1.45,
        color: YuniColors.ink,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        color: YuniColors.mutedInk,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: YuniColors.forest,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: YuniColors.ink,
        side: const BorderSide(color: YuniColors.line),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    ),
  );
}
