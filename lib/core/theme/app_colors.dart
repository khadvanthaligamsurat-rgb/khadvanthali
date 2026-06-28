// lib/core/theme/app_colors.dart
//
// Aangan · GAM design system — color tokens.
// Drawn from marigold, kumkum, haldi, mehndi, peacock & indigo.

import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Brand · Marigold / Saffron (PRIMARY) ─────────────────────
  static const Color saffron50  = Color(0xFFFEF8EE);
  static const Color saffron100 = Color(0xFFFCEDD2);
  static const Color saffron200 = Color(0xFFF9D9A5);
  static const Color saffron300 = Color(0xFFF4BC6E);
  static const Color saffron400 = Color(0xFFED9A3D);
  static const Color saffron500 = Color(0xFFE07A1B); // PRIMARY · marigold
  static const Color saffron600 = Color(0xFFC2580E); // deep saffron
  static const Color saffron700 = Color(0xFF9C420C);
  static const Color saffron800 = Color(0xFF7A3410);
  static const Color saffron900 = Color(0xFF5C2810);

  static const Color primary      = saffron500;
  static const Color primaryDark  = saffron700;
  static const Color primaryLight = saffron300;

  // ── Festival pigments · cultural accents ─────────────────────
  static const Color terracotta   = Color(0xFFB0481E);
  static const Color sindoor      = Color(0xFF8E1B2C);
  static const Color sindoorSoft  = Color(0xFFF4D5D9);
  static const Color haldi        = Color(0xFFE0A52D);
  static const Color haldiSoft    = Color(0xFFF6DC8E);
  static const Color mehndi       = Color(0xFF4D7C0F);
  static const Color mehndiSoft   = Color(0xFFDCEAB8);
  static const Color peacock      = Color(0xFF0E7490);
  static const Color peacockSoft  = Color(0xFFCEE7EC);
  static const Color indigo       = Color(0xFF312E81);
  static const Color indigoSoft   = Color(0xFFDEDCF0);

  static const Color secondary    = peacock;
  static const Color accent       = haldi;

  // ── Neutrals · warm parchment + ink ──────────────────────────
  static const Color parchment    = Color(0xFFFBF6EC);
  static const Color cream        = Color(0xFFFFFCF5);
  static const Color paper        = Color(0xFFFFFFFF);
  static const Color sand50       = Color(0xFFF5EEDD);
  static const Color sand100      = Color(0xFFECE0C5);
  static const Color border       = Color(0xFFE8DCC8);
  static const Color borderStrong = Color(0xFFD3C2A0);
  static const Color ink          = Color(0xFF2A1810);
  static const Color ink2         = Color(0xFF4A3422);
  static const Color ink3         = Color(0xFF6B5544);
  static const Color ink4         = Color(0xFFA89684);

  static const Color background       = parchment;
  static const Color surface          = cream;
  static const Color cardBackground   = paper;
  static const Color textPrimary      = ink;
  static const Color textSecondary    = ink3;
  static const Color textMuted        = ink4;
  static const Color textOnPrimary    = Colors.white;
  static const Color divider          = border;

  // ── Semantic ────────────────────────────────────────────────
  static const Color success = mehndi;
  static const Color warning = haldi;
  static const Color error   = Color(0xFFB0282E);
  static const Color info    = peacock;

  // ── Dark mode pair ──────────────────────────────────────────
  static const Color darkParchment    = Color(0xFF1A1108);
  static const Color darkCream        = Color(0xFF241910);
  static const Color darkPaper        = Color(0xFF2D2014);
  static const Color darkSand50       = Color(0xFF3A2A1A);
  static const Color darkSand100      = Color(0xFF4A3826);
  static const Color darkBorder       = Color(0xFF4A3826);
  static const Color darkBorderStrong = Color(0xFF6B5544);
  static const Color darkInk          = Color(0xFFF5E8D2);
  static const Color darkInk2         = Color(0xFFE2CDA8);
  static const Color darkInk3         = Color(0xFFC9B594);
  static const Color darkInk4         = Color(0xFF8E7960);

  // ── Shadows · warm tint ─────────────────────────────────────
  static const Color shadowColor  = Color(0x0A40200C);
  static const Color shadowStrong = Color(0x1440200C);

  // Backwards compat
  static const Color shadow = Color(0x14E07A1B);
  static const Color intenseShadow = Color(0x1EE07A1B);

  // ── Gradients ──────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [saffron500, saffron700],
  );

  static const LinearGradient marigoldGlow = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [saffron300, saffron500, saffron700],
    stops: [0.0, 0.55, 1.0],
  );

  static const LinearGradient inkPlate = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1F140A), Color(0xFF3A2412), ink],
  );

  static const LinearGradient parchmentSheet = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [parchment, Color(0xFFF4E8CC)],
  );

  static const LinearGradient surfaceGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [paper, parchment],
  );
}
