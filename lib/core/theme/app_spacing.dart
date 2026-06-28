// lib/core/theme/app_spacing.dart
//
// Aangan spacing / radii / shadows / motion tokens.

import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppSpacing {
  AppSpacing._();

  static const double s1  = 4;
  static const double s2  = 8;
  static const double s3  = 12;
  static const double s4  = 16;
  static const double s5  = 20;
  static const double s6  = 24;
  static const double s8  = 32;
  static const double s10 = 40;
  static const double s12 = 48;
  static const double s16 = 64;

  static const EdgeInsets pagePadding      = EdgeInsets.symmetric(horizontal: 16, vertical: 12);
  static const EdgeInsets pagePaddingWide  = EdgeInsets.symmetric(horizontal: 28, vertical: 20);
  static const EdgeInsets cardPadding      = EdgeInsets.all(14);
  static const EdgeInsets cardPaddingTight = EdgeInsets.symmetric(horizontal: 12, vertical: 10);
  static const EdgeInsets listRowPadding   = EdgeInsets.symmetric(horizontal: 14, vertical: 11);
}

class AppRadii {
  AppRadii._();

  static const double r1   = 4;
  static const double r2   = 8;
  static const double r3   = 12;
  static const double r4   = 16;
  static const double r5   = 20;
  static const double pill = 999;

  static BorderRadius get card      => BorderRadius.circular(r3);
  static BorderRadius get cardLarge => BorderRadius.circular(r4);
  static BorderRadius get chip      => BorderRadius.circular(pill);
  static BorderRadius get button    => BorderRadius.circular(r2);
  static BorderRadius get input     => BorderRadius.circular(r2);
  static BorderRadius get hero      => BorderRadius.circular(r5);
}

class AppShadows {
  AppShadows._();

  static const List<BoxShadow> level1 = [
    BoxShadow(color: AppColors.shadowColor, blurRadius: 2, offset: Offset(0, 1)),
  ];
  static const List<BoxShadow> level2 = [
    BoxShadow(color: AppColors.shadowColor, blurRadius: 8, offset: Offset(0, 2)),
    BoxShadow(color: AppColors.shadowColor, blurRadius: 2, offset: Offset(0, 1)),
  ];
  static const List<BoxShadow> level3 = [
    BoxShadow(color: AppColors.shadowStrong, blurRadius: 24, offset: Offset(0, 8)),
    BoxShadow(color: AppColors.shadowColor,  blurRadius: 6,  offset: Offset(0, 2)),
  ];
  static const List<BoxShadow> level4 = [
    BoxShadow(color: AppColors.shadowStrong, blurRadius: 40, offset: Offset(0, 16)),
    BoxShadow(color: AppColors.shadowStrong, blurRadius: 12, offset: Offset(0, 4)),
  ];
}

class AppMotion {
  AppMotion._();

  static const Duration fast   = Duration(milliseconds: 120);
  static const Duration medium = Duration(milliseconds: 220);
  static const Duration slow   = Duration(milliseconds: 380);
  static const Curve emphasized = Curves.easeOutQuart;
}
