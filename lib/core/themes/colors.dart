// lib/core/themes/colors.dart
import 'package:flutter/material.dart';

class AppColors {
  // Primary
  static const Color primary = Color(0xFF0F62FE);
  static const Color primaryVariant = Color(0xFF0847B6);
  static const MaterialColor primarySwatch = MaterialColor(
    0xFF0F62FE,
    <int, Color>{
      50: Color(0xFFEFF4FF),
      100: Color(0xFFD6E7FF),
      200: Color(0xFFADD0FF),
      300: Color(0xFF85B8FF),
      400: Color(0xFF5EA0FF),
      500: Color(0xFF0F62FE), // base
      600: Color(0xFF0C56E6),
      700: Color(0xFF0847B6),
      800: Color(0xFF063892),
      900: Color(0xFF04286F),
    },
  );

  // Secondary / neutral
  static const Color secondary = Color(0xFF4B5563);
  static const Color background = Color(0xFFF7FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onBackground = Color(0xFF111827);
  static const Color muted = Color(0xFF6B7280);

  // States
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);

  // Accent
  static const Color accent = Color(0xFF7C93FF);

  // Dark theme tokens
  static const Color darkBackground = Color(0xFF0B1220);
  static const Color darkSurface = Color(0xFF0F1724);
  static const Color darkOnSurface = Color(0xFFE6EEF8);
}
