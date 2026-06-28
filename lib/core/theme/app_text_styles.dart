// lib/core/theme/app_text_styles.dart
//
// Aangan typography tokens:
//   · Newsreader  — editorial display serif (headlines, hero, accent italics)
//   · DM Sans     — UI body & labels
//   · Noto Serif Gujarati — ગુજરાતી script

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  // ── Display · Newsreader (editorial serif) ──────────────────
  static TextStyle displayHero(Color color) => GoogleFonts.newsreader(
        fontSize: 56, fontWeight: FontWeight.w500,
        height: 1.0, letterSpacing: -0.5, color: color,
      );
  static TextStyle displayLarge(Color color) => GoogleFonts.newsreader(
        fontSize: 40, fontWeight: FontWeight.w500,
        height: 1.05, letterSpacing: -0.4, color: color,
      );
  static TextStyle displayMedium(Color color) => GoogleFonts.newsreader(
        fontSize: 30, fontWeight: FontWeight.w500,
        height: 1.1, letterSpacing: -0.3, color: color,
      );
  static TextStyle headline(Color color) => GoogleFonts.newsreader(
        fontSize: 22, fontWeight: FontWeight.w500,
        height: 1.15, letterSpacing: -0.2, color: color,
      );
  static TextStyle title(Color color) => GoogleFonts.newsreader(
        fontSize: 17, fontWeight: FontWeight.w500,
        height: 1.2, color: color,
      );
  static TextStyle serifItalic(Color color) => GoogleFonts.newsreader(
        fontSize: 16, fontStyle: FontStyle.italic, fontWeight: FontWeight.w400,
        color: color, height: 1.4,
      );

  // ── Body · DM Sans (UI) ─────────────────────────────────────
  static TextStyle bodyLarge(Color color) => GoogleFonts.dmSans(
        fontSize: 15, fontWeight: FontWeight.w400,
        height: 1.45, letterSpacing: -0.005, color: color,
      );
  static TextStyle bodyMedium(Color color) => GoogleFonts.dmSans(
        fontSize: 13, fontWeight: FontWeight.w400,
        height: 1.45, color: color,
      );
  static TextStyle bodySmall(Color color) => GoogleFonts.dmSans(
        fontSize: 11.5, fontWeight: FontWeight.w400,
        height: 1.4, color: color,
      );

  // ── Labels / UI chrome ──────────────────────────────────────
  static TextStyle labelLarge(Color color) => GoogleFonts.dmSans(
        fontSize: 13, fontWeight: FontWeight.w600,
        letterSpacing: 0.01, color: color,
      );
  static TextStyle labelMedium(Color color) => GoogleFonts.dmSans(
        fontSize: 11, fontWeight: FontWeight.w600,
        letterSpacing: 0.02, color: color,
      );

  static TextStyle eyebrow(Color color) => GoogleFonts.dmSans(
        fontSize: 10, fontWeight: FontWeight.w700,
        letterSpacing: 1.8, color: color,
      );

  static TextStyle numerals(Color color, {double size = 24, FontWeight weight = FontWeight.w500}) =>
      GoogleFonts.newsreader(
        fontSize: size, fontWeight: weight, color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
        height: 1.0,
      );

  // ── Gujarati (Noto Serif Gujarati) ──────────────────────────
  static TextStyle gujarati(Color color, {double size = 13, FontWeight weight = FontWeight.w400}) =>
      GoogleFonts.notoSerifGujarati(
        fontSize: size, fontWeight: weight, color: color, height: 1.3,
      );

  static TextStyle gujaratiTitle(Color color, {double size = 20}) =>
      GoogleFonts.notoSerifGujarati(
        fontSize: size, fontWeight: FontWeight.w500, color: color, height: 1.15,
      );

  // ── Material 3 TextTheme builder ────────────────────────────
  static TextTheme textTheme({required bool dark}) {
    final ink  = dark ? AppColors.darkInk  : AppColors.ink;
    final ink2 = dark ? AppColors.darkInk2 : AppColors.ink2;
    final ink3 = dark ? AppColors.darkInk3 : AppColors.ink3;

    return TextTheme(
      displayLarge:   displayHero(ink),
      displayMedium:  displayLarge(ink),
      displaySmall:   displayMedium(ink),
      headlineLarge:  headline(ink),
      headlineMedium: headline(ink),
      headlineSmall:  title(ink),
      titleLarge:     title(ink),
      titleMedium:    GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w600, color: ink),
      titleSmall:     GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w600, color: ink),
      bodyLarge:      bodyLarge(ink),
      bodyMedium:     bodyMedium(ink2),
      bodySmall:      bodySmall(ink3),
      labelLarge:     labelLarge(ink),
      labelMedium:    labelMedium(ink3),
      labelSmall:     eyebrow(ink3),
    );
  }
}
