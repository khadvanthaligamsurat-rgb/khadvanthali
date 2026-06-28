import 'package:flutter/material.dart';
import 'app_colors.dart';

/// BuildContext extension that resolves the correct AppColors token
/// for the current brightness (light or dark mode).
extension AdaptiveColors on BuildContext {
  bool get _dark => Theme.of(this).brightness == Brightness.dark;

  Color get clrInk => _dark ? AppColors.darkInk : AppColors.ink;
  Color get clrInk2 => _dark ? AppColors.darkInk2 : AppColors.ink2;
  Color get clrInk3 => _dark ? AppColors.darkInk3 : AppColors.ink3;
  Color get clrInk4 => _dark ? AppColors.darkInk4 : AppColors.ink4;

  Color get clrPaper => _dark ? AppColors.darkPaper : AppColors.paper;
  Color get clrCream => _dark ? AppColors.darkCream : AppColors.cream;
  Color get clrParchment => _dark ? AppColors.darkParchment : AppColors.parchment;

  Color get clrBorder => _dark ? AppColors.darkBorder : AppColors.border;
  Color get clrBorderStrong => _dark ? AppColors.darkBorderStrong : AppColors.borderStrong;

  Color get clrSand50 => _dark ? AppColors.darkSand50 : AppColors.sand50;
  Color get clrSand100 => _dark ? AppColors.darkSand100 : AppColors.sand100;
}
