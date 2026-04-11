import 'package:flutter/material.dart';

class AppColors {
  // Main Theme Color
  static const Color primary = Color(0xFF17989E);
  static const Color primaryLight = Color(0xFF22B2B9);
  static const Color primaryDark = Color(0xFF0F6B70);

  // Backgrounds
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Colors.white;
  static const Color cardBackground = Colors.white;

  // Accents & Neutrals
  static const Color secondary = Color(0xFFE0F2F3);
  static const Color accent = Color(0xFFFF7E5F); // Soft Coral for highlights

  // Text Colors
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color textOnPrimary = Colors.white;

  // Semantic Colors
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFE11D48);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF0EA5E9);

  // Borders & Dividers
  static const Color border = Color(0xFFE2E8F0);
  static const Color divider = Color(0xFFF1F5F9);

  // Shadow Colors
  static Color shadow = const Color(0xFF17989E).withAlpha(20); // ~0.08 * 255
  static Color intenseShadow = const Color(0xFF17989E).withAlpha(30); // ~0.12 * 255

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryLight],
  );

  static const LinearGradient surfaceGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [surface, background],
  );
}
