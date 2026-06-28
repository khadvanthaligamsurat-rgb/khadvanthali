import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';

enum GamChipTone { neutral, saffron, mehndi, haldi, sindoor, ink }

class GamChip extends StatelessWidget {
  const GamChip(
    this.label, {
    super.key,
    this.tone = GamChipTone.neutral,
    this.icon,
    this.compact = false,
    this.onTap,
  });

  final String label;
  final GamChipTone tone;
  final IconData? icon;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final pair = _palette(tone, dark: Theme.of(context).brightness == Brightness.dark);
    final pad = compact
        ? const EdgeInsets.symmetric(horizontal: 7, vertical: 2)
        : const EdgeInsets.symmetric(horizontal: 9, vertical: 4);

    return Material(
      color: pair.bg,
      shape: StadiumBorder(side: BorderSide(color: pair.border)),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: pad,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: compact ? 11 : 12, color: pair.fg),
                const SizedBox(width: 4),
              ],
              Text(label,
                  style: AppTextStyles.labelMedium(pair.fg).copyWith(
                    fontSize: compact ? 10 : 11,
                    fontWeight: FontWeight.w600,
                  )),
            ],
          ),
        ),
      ),
    );
  }

  ({Color bg, Color fg, Color border}) _palette(GamChipTone t, {required bool dark}) {
    switch (t) {
      case GamChipTone.saffron:
        return (bg: AppColors.saffron50, fg: AppColors.saffron700, border: AppColors.saffron200);
      case GamChipTone.mehndi:
        return (bg: AppColors.mehndiSoft, fg: AppColors.mehndi, border: const Color(0xFFC5D896));
      case GamChipTone.haldi:
        return (bg: const Color(0xFFFCEBC1), fg: const Color(0xFF8B6913), border: AppColors.haldiSoft);
      case GamChipTone.sindoor:
        return (bg: AppColors.sindoorSoft, fg: AppColors.sindoor, border: const Color(0xFFE6B0B8));
      case GamChipTone.ink:
        return (bg: dark ? AppColors.darkInk : AppColors.ink, fg: dark ? AppColors.darkCream : AppColors.cream, border: dark ? AppColors.darkInk : AppColors.ink);
      case GamChipTone.neutral:
        return (
          bg: dark ? AppColors.darkSand50 : AppColors.sand50,
          fg: dark ? AppColors.darkInk2 : AppColors.ink2,
          border: dark ? AppColors.darkBorder : AppColors.border,
        );
    }
  }
}
