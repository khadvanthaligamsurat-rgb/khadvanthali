import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../config/app_spacing.dart';

enum GamSurface { paper, cream, ink, sand }

class GamCard extends StatelessWidget {
  const GamCard({
    super.key,
    required this.child,
    this.surface = GamSurface.paper,
    this.padding = AppSpacing.cardPadding,
    this.borderRadius,
    this.elevation = 0,
    this.borderless = false,
    this.onTap,
    this.width,
    this.height,
  });

  final Widget child;
  final GamSurface surface;
  final EdgeInsetsGeometry padding;
  final BorderRadius? borderRadius;
  final int elevation;
  final bool borderless;
  final VoidCallback? onTap;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bg = switch (surface) {
      GamSurface.paper => dark ? AppColors.darkPaper : context.clrPaper,
      GamSurface.cream => dark ? AppColors.darkCream : context.clrCream,
      GamSurface.ink   => context.clrInk,
      GamSurface.sand  => dark ? AppColors.darkSand50 : context.clrSand50,
    };
    final border = dark ? AppColors.darkBorder : context.clrBorder;

    final shadow = switch (elevation) {
      1 => AppShadows.level1,
      2 => AppShadows.level2,
      3 => AppShadows.level3,
      _ => const <BoxShadow>[],
    };

    final radius = borderRadius ?? AppRadii.card;

    final body = Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: radius,
        border: borderless ? null : Border.all(color: border, width: 1),
        boxShadow: shadow,
      ),
      child: child,
    );

    if (onTap == null) return body;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: body,
      ),
    );
  }
}
