import 'package:flutter/material.dart';
import '../../utils/responsive.dart';

/// Centralised responsive size tokens.
/// All values scale up slightly on desktop for better visual weight.
class AppSizes {
  AppSizes._();

  // ─── Avatar / CircleAvatar radii ─────────────────────────────────────────

  /// Inline tiny (message avatars, comment chips): 14 → 16
  static double avatarXS(BuildContext context) =>
      Responsive.isDesktop(context) ? 16 : 14;

  /// Small list row (approval list, comment author): 20 → 22
  static double avatarSm(BuildContext context) =>
      Responsive.isDesktop(context) ? 22 : 20;

  /// Medium list row (members list, groups list): 26 → 28
  static double avatarMd(BuildContext context) =>
      Responsive.isDesktop(context) ? 28 : 26;

  /// Large card / header row: 32 → 36
  static double avatarLg(BuildContext context) =>
      Responsive.isDesktop(context) ? 36 : 32;

  /// XL profile / family head card: 44 → 52
  static double avatarXL(BuildContext context) =>
      Responsive.isDesktop(context) ? 52 : 44;

  /// Hero profile page: 60 → 72
  static double avatarHero(BuildContext context) =>
      Responsive.isDesktop(context) ? 72 : 60;

  // ─── Square container thumbnails (use for non-circle images) ─────────────

  /// Group / member list thumbnail: 56 → 68
  static double thumbSm(BuildContext context) =>
      Responsive.isDesktop(context) ? 68 : 56;

  /// Group info / create group hero: 100 → 120
  static double thumbLg(BuildContext context) =>
      Responsive.isDesktop(context) ? 120 : 100;

  // ─── Icon sizes ───────────────────────────────────────────────────────────

  /// Tiny metadata icons (date, status dots): 12
  static const double iconXS = 12;

  /// Small annotation icons (reply, forward): 14
  static const double iconSm = 14;

  /// Default UI icons (AppBar actions, buttons): 20
  static const double iconMd = 20;

  /// Prominent action icons (FAB, card headers): 24
  static const double iconLg = 24;

  /// Section / feature card icons: 22–26, use iconMd/iconLg
  static const double iconXL = 28;

  /// Empty-state illustration icons (scales with screen): responsive
  static double iconEmpty(BuildContext context) =>
      Responsive.isDesktop(context) ? 80 : Responsive.isTablet(context) ? 68 : 56;

  /// Avatar fallback icons (scales with avatar): derived from avatar size
  static double iconAvatar(double avatarRadius) => avatarRadius * 0.85;

  // ─── Logo / Branding ─────────────────────────────────────────────────────

  /// Square logo container: 80 → 100
  static double logoContainer(BuildContext context) =>
      Responsive.isDesktop(context) ? 100 : 80;

  /// Icon inside logo container: 40 → 50
  static double logoIcon(BuildContext context) =>
      Responsive.isDesktop(context) ? 50 : 40;

  // ─── Message media constraints ────────────────────────────────────────────

  /// Max width for image/video bubbles in chat
  static double messageMediaMaxWidth(BuildContext context) {
    if (Responsive.isDesktop(context)) return 380;
    if (Responsive.isTablet(context)) return 320;
    return 260;
  }

  /// Max height for image bubbles in chat
  static const double messageImageMaxHeight = 360;

  /// Video preview size in chat
  static double videoPreviewWidth(BuildContext context) =>
      Responsive.isDesktop(context) ? 280 : 220;

  static double videoPreviewHeight(BuildContext context) =>
      Responsive.isDesktop(context) ? 160 : 130;

  // ─── SliverAppBar ─────────────────────────────────────────────────────────

  /// Collapsible header height (mobile home screen)
  static const double sliverHeaderHeight = 200.0;

  // ─── Misc ─────────────────────────────────────────────────────────────────

  /// Photo picker / image upload preview circle
  static double photoPicker(BuildContext context) =>
      Responsive.isDesktop(context) ? 200 : 160;

  /// Border radius for image containers
  static const double imageRadius = 16;
  static const double cardRadius = 24;

  // ─── Font Sizes ────────────────────────────────────────────────────────────

  /// Hero / splash display text: 28 → 32 → 36
  static double displayFont(BuildContext context) {
    if (Responsive.isDesktop(context)) return 36;
    if (Responsive.isTablet(context)) return 32;
    return 28;
  }

  /// Page headings / section titles: 20 → 22 → 24
  static double headingFont(BuildContext context) {
    if (Responsive.isDesktop(context)) return 24;
    if (Responsive.isTablet(context)) return 22;
    return 20;
  }

  /// Card titles / list item names: 15 → 16 → 17
  static double titleFont(BuildContext context) {
    if (Responsive.isDesktop(context)) return 17;
    if (Responsive.isTablet(context)) return 16;
    return 15;
  }

  /// Body text / descriptions: 13 → 14 → 15
  static double bodyFont(BuildContext context) {
    if (Responsive.isDesktop(context)) return 15;
    if (Responsive.isTablet(context)) return 14;
    return 13;
  }

  /// Small labels / captions: 11 → 12 → 12
  static double captionFont(BuildContext context) {
    if (Responsive.isDesktop(context)) return 12;
    if (Responsive.isTablet(context)) return 12;
    return 11;
  }

  // ─── Spacing ──────────────────────────────────────────────────────────────

  /// Section gap between major page blocks: 20 → 24 → 28
  static double sectionGap(BuildContext context) {
    if (Responsive.isDesktop(context)) return 28;
    if (Responsive.isTablet(context)) return 24;
    return 20;
  }

  /// Item gap inside a section: 12 → 14 → 16
  static double itemGap(BuildContext context) {
    if (Responsive.isDesktop(context)) return 16;
    if (Responsive.isTablet(context)) return 14;
    return 12;
  }

  /// Card inner padding: 16 → 20 → 24
  static double cardPadding(BuildContext context) {
    if (Responsive.isDesktop(context)) return 24;
    if (Responsive.isTablet(context)) return 20;
    return 16;
  }

  /// Card border radius: 20 → 24 → 28
  static double cardBorderRadius(BuildContext context) {
    if (Responsive.isDesktop(context)) return 28;
    if (Responsive.isTablet(context)) return 24;
    return 20;
  }
}
