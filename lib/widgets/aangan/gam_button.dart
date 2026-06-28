import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';

enum GamButtonStyle { primary, secondary, ghost, ink, destructive, success }

enum GamButtonSize { small, medium, large }

class GamButton extends StatelessWidget {
  const GamButton(
    this.label, {
    super.key,
    this.variant = GamButtonStyle.primary,
    this.size = GamButtonSize.medium,
    this.icon,
    this.trailing,
    this.onPressed,
    this.fullWidth = false,
    this.isLoading = false,
  });

  final String label;
  final GamButtonStyle variant;
  final GamButtonSize size;
  final IconData? icon;
  final IconData? trailing;
  final VoidCallback? onPressed;
  final bool fullWidth;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final p = _palette(variant, dark);
    final dims = _dims(size);

    final child = isLoading
        ? Center(
            child: SizedBox(
              width: dims.font + 4,
              height: dims.font + 4,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(p.fg),
              ),
            ),
          )
        : Row(
            mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: dims.iconSize, color: p.fg),
                SizedBox(width: dims.iconGap),
              ],
              Text(
                label,
                style: AppTextStyles.labelLarge(
                  p.fg,
                ).copyWith(fontSize: dims.font),
              ),
              if (trailing != null) ...[
                SizedBox(width: dims.iconGap),
                Icon(trailing, size: dims.iconSize, color: p.fg),
              ],
            ],
          );

    final body = Material(
      color: (onPressed == null && !isLoading) ? context.clrSand100 : p.bg,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.button,
        side: BorderSide(color: p.border ?? p.bg),
      ),
      elevation: 0,
      child: InkWell(
        borderRadius: AppRadii.button,
        onTap: isLoading ? null : onPressed,
        child: Padding(padding: dims.padding, child: child),
      ),
    );

    return fullWidth ? SizedBox(width: double.infinity, child: body) : body;
  }

  ({Color bg, Color fg, Color? border}) _palette(GamButtonStyle v, bool dark) {
    switch (v) {
      case GamButtonStyle.primary:
        return (
          bg: AppColors.saffron500,
          fg: Colors.white,
          border: AppColors.saffron600,
        );
      case GamButtonStyle.secondary:
        return (
          bg: dark ? AppColors.darkPaper : AppColors.paper,
          fg: dark ? AppColors.darkInk : AppColors.ink,
          border: dark ? AppColors.darkBorderStrong : AppColors.borderStrong,
        );
      case GamButtonStyle.ghost:
        return (
          bg: Colors.transparent,
          fg: dark ? AppColors.darkInk2 : AppColors.ink2,
          border: Colors.transparent,
        );
      case GamButtonStyle.ink:
        return (
          bg: dark ? AppColors.darkInk : AppColors.ink,
          fg: dark ? AppColors.darkCream : AppColors.cream,
          border: dark ? AppColors.darkInk : AppColors.ink,
        );
      case GamButtonStyle.destructive:
        return (
          bg: AppColors.sindoorSoft,
          fg: AppColors.sindoor,
          border: const Color(0xFFE6B0B8),
        );
      case GamButtonStyle.success:
        return (
          bg: AppColors.mehndiSoft,
          fg: AppColors.mehndi,
          border: const Color(0xFFC5D896),
        );
    }
  }

  ({EdgeInsets padding, double font, double iconSize, double iconGap}) _dims(
    GamButtonSize s,
  ) {
    switch (s) {
      case GamButtonSize.small:
        return (
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          font: 11,
          iconSize: 12,
          iconGap: 5,
        );
      case GamButtonSize.medium:
        return (
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          font: 13,
          iconSize: 14,
          iconGap: 6,
        );
      case GamButtonSize.large:
        return (
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          font: 14,
          iconSize: 16,
          iconGap: 8,
        );
    }
  }
}
