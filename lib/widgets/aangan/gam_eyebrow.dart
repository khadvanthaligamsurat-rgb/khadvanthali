import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';

class GamEyebrow extends StatelessWidget {
  const GamEyebrow(this.text, {super.key, this.color, this.fontSize = 10});

  final String text;
  final Color? color;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Text(
      text.toUpperCase(),
      style: AppTextStyles.eyebrow(color
              ?? (dark ? AppColors.saffron300 : AppColors.saffron600))
          .copyWith(fontSize: fontSize),
    );
  }
}
