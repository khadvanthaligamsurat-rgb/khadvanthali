import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import 'gam_eyebrow.dart';

class GamInput extends StatelessWidget {
  const GamInput({
    super.key,
    required this.label,
    this.gujaratiLabel,
    this.controller,
    this.hint,
    this.value,
    this.prefixIcon,
    this.suffixIcon,
    this.suffix,
    this.error,
    this.keyboardType,
    this.obscure = false,
    this.enabled = true,
    this.onChanged,
    this.maxLines = 1,
    this.validator,
  });

  final String label;
  final String? gujaratiLabel;
  final TextEditingController? controller;
  final String? hint;
  final String? value;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final Widget? suffix;
  final String? error;
  final TextInputType? keyboardType;
  final bool obscure;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final int maxLines;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    final dark   = Theme.of(context).brightness == Brightness.dark;
    final border = dark ? AppColors.darkBorder : context.clrBorder;
    final paper  = dark ? AppColors.darkPaper  : context.clrPaper;
    final ink3   = dark ? AppColors.darkInk3   : context.clrInk3;
    final ink4   = dark ? AppColors.darkInk4   : context.clrInk4;

    final ctl = controller ?? (value != null ? TextEditingController(text: value) : null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            GamEyebrow(label, fontSize: 10),
            if (gujaratiLabel != null) ...[
              const SizedBox(width: 6),
              Text(gujaratiLabel!, style: AppTextStyles.gujarati(ink3, size: 11)),
            ],
          ],
        ),
        const SizedBox(height: 6),
        TextField(
          controller: ctl,
          enabled: enabled,
          obscureText: obscure,
          keyboardType: keyboardType,
          maxLines: maxLines,
          onChanged: onChanged,
          style: AppTextStyles.bodyLarge(dark ? AppColors.darkInk : context.clrInk),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTextStyles.bodyMedium(ink4),
            errorText: error,
            filled: true,
            fillColor: paper,
            prefixIcon: prefixIcon != null ? Icon(prefixIcon, size: 16, color: ink3) : null,
            suffixIcon: suffixIcon != null ? Icon(suffixIcon, size: 16, color: ink3) : suffix,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
          ),
        ),
      ],
    );
  }
}
