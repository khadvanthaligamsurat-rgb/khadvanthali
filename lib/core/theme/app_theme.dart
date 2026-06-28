// lib/core/theme/app_theme.dart
//
// Aangan · GAM Material 3 theme.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_text_styles.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme => _build(dark: false);
  static ThemeData get darkTheme  => _build(dark: true);

  static ThemeData _build({required bool dark}) {
    final scheme       = dark ? _darkScheme : _lightScheme;
    final ink          = dark ? AppColors.darkInk         : AppColors.ink;
    final ink3         = dark ? AppColors.darkInk3        : AppColors.ink3;
    final ink4         = dark ? AppColors.darkInk4        : AppColors.ink4;
    final paper        = dark ? AppColors.darkPaper       : AppColors.paper;
    final cream        = dark ? AppColors.darkCream       : AppColors.cream;
    final border       = dark ? AppColors.darkBorder      : AppColors.border;
    final borderStrong = dark ? AppColors.darkBorderStrong: AppColors.borderStrong;
    final parchment    = dark ? AppColors.darkParchment   : AppColors.parchment;

    return ThemeData(
      useMaterial3: true,
      brightness: dark ? Brightness.dark : Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: parchment,
      canvasColor: parchment,
      dividerColor: border,
      hintColor: ink4,

      textTheme: AppTextStyles.textTheme(dark: dark),
      primaryTextTheme: AppTextStyles.textTheme(dark: dark),

      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: parchment,
        foregroundColor: ink,
        systemOverlayStyle: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        iconTheme: IconThemeData(color: ink, size: 20),
        titleTextStyle: AppTextStyles.title(ink),
      ),

      cardTheme: CardThemeData(
        elevation: 0,
        color: paper,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.card,
          side: BorderSide(color: border, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: paper,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        hintStyle: AppTextStyles.bodyMedium(ink4),
        labelStyle: AppTextStyles.eyebrow(ink3),
        floatingLabelStyle: AppTextStyles.eyebrow(AppColors.saffron600),
        border: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: const BorderSide(color: AppColors.saffron500, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.saffron500,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.sand100,
          disabledForegroundColor: ink4,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: AppRadii.button),
          textStyle: AppTextStyles.labelLarge(Colors.white),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.ink,
          foregroundColor: AppColors.cream,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: AppRadii.button),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          side: BorderSide(color: borderStrong),
          backgroundColor: paper,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: AppRadii.button),
          textStyle: AppTextStyles.labelLarge(ink),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.saffron600,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          textStyle: AppTextStyles.labelMedium(AppColors.saffron600),
        ),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: dark ? AppColors.darkSand50 : AppColors.sand50,
        selectedColor: AppColors.saffron100,
        side: BorderSide(color: border),
        labelStyle: AppTextStyles.labelMedium(ink),
        secondaryLabelStyle: AppTextStyles.labelMedium(AppColors.saffron700),
        shape: RoundedRectangleBorder(borderRadius: AppRadii.chip),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: paper,
        indicatorColor: AppColors.saffron50,
        elevation: 0,
        labelTextStyle: WidgetStatePropertyAll(
          AppTextStyles.labelMedium(ink3).copyWith(fontSize: 10.5),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppColors.saffron600, size: 22);
          }
          return IconThemeData(color: ink3, size: 22);
        }),
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),

      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: cream,
        indicatorColor: AppColors.saffron50,
        elevation: 0,
        selectedIconTheme: const IconThemeData(color: AppColors.saffron600, size: 22),
        unselectedIconTheme: IconThemeData(color: ink3, size: 20),
        selectedLabelTextStyle: AppTextStyles.labelMedium(AppColors.saffron700),
        unselectedLabelTextStyle: AppTextStyles.labelMedium(ink3),
      ),

      dividerTheme: DividerThemeData(color: border, thickness: 1, space: 1),

      listTileTheme: ListTileThemeData(
        tileColor: paper,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: AppRadii.card),
        titleTextStyle: AppTextStyles.title(ink),
        subtitleTextStyle: AppTextStyles.bodySmall(ink3),
      ),

      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(color: ink, borderRadius: AppRadii.button),
        textStyle: AppTextStyles.bodySmall(cream),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: ink,
        contentTextStyle: AppTextStyles.bodyMedium(cream),
        shape: RoundedRectangleBorder(borderRadius: AppRadii.button),
        behavior: SnackBarBehavior.floating,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.saffron500,
      ),
      iconTheme: IconThemeData(color: ink, size: 20),
      visualDensity: VisualDensity.adaptivePlatformDensity,
    );
  }

  static const _lightScheme = ColorScheme.light(
    primary: AppColors.saffron500,
    onPrimary: Colors.white,
    primaryContainer: AppColors.saffron100,
    onPrimaryContainer: AppColors.saffron900,
    secondary: AppColors.haldi,
    onSecondary: AppColors.ink,
    secondaryContainer: AppColors.haldiSoft,
    onSecondaryContainer: AppColors.saffron900,
    tertiary: AppColors.mehndi,
    onTertiary: Colors.white,
    tertiaryContainer: AppColors.mehndiSoft,
    onTertiaryContainer: AppColors.saffron900,
    surface: AppColors.paper,
    onSurface: AppColors.ink,
    surfaceContainerHighest: AppColors.sand50,
    surfaceContainerHigh: AppColors.cream,
    surfaceContainer: AppColors.parchment,
    surfaceContainerLow: AppColors.cream,
    surfaceContainerLowest: AppColors.paper,
    error: AppColors.error,
    onError: Colors.white,
    errorContainer: AppColors.sindoorSoft,
    onErrorContainer: AppColors.sindoor,
    outline: AppColors.border,
    outlineVariant: AppColors.borderStrong,
    inverseSurface: AppColors.ink,
    onInverseSurface: AppColors.cream,
  );

  static const _darkScheme = ColorScheme.dark(
    primary: AppColors.saffron400,
    onPrimary: AppColors.saffron900,
    primaryContainer: AppColors.saffron700,
    onPrimaryContainer: AppColors.saffron100,
    secondary: AppColors.haldi,
    onSecondary: AppColors.darkParchment,
    secondaryContainer: AppColors.saffron700,
    onSecondaryContainer: AppColors.saffron100,
    tertiary: AppColors.haldi,
    onTertiary: AppColors.darkParchment,
    surface: AppColors.darkPaper,
    onSurface: AppColors.darkInk,
    surfaceContainerHighest: AppColors.darkSand100,
    surfaceContainerHigh: AppColors.darkCream,
    surfaceContainer: AppColors.darkParchment,
    error: Color(0xFFE57580),
    onError: AppColors.darkParchment,
    outline: AppColors.darkBorder,
    outlineVariant: AppColors.darkBorderStrong,
    inverseSurface: AppColors.cream,
    onInverseSurface: AppColors.ink,
  );
}
