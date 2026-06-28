import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';

class GamBilingual extends StatelessWidget {
  const GamBilingual({
    super.key,
    required this.english,
    required this.gujarati,
    this.style,
    this.gujaratiStyle,
    this.stacked = false,
    this.separator = ' · ',
  });

  final String english;
  final String gujarati;
  final TextStyle? style;
  final TextStyle? gujaratiStyle;
  final bool stacked;
  final String separator;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink  = dark ? AppColors.darkInk  : context.clrInk;
    final ink3 = dark ? AppColors.darkInk3 : context.clrInk3;

    final enStyle = style ?? AppTextStyles.title(ink);
    final guStyle = gujaratiStyle ?? AppTextStyles.gujarati(ink3, size: 13);

    if (stacked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(english, style: enStyle),
          const SizedBox(height: 1),
          Text(gujarati, style: guStyle),
        ],
      );
    }
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(text: english, style: enStyle),
          TextSpan(text: separator, style: enStyle.copyWith(color: ink3)),
          TextSpan(text: gujarati, style: guStyle),
        ],
      ),
    );
  }
}
