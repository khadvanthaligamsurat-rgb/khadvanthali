import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../config/app_colors.dart';
import '../config/app_spacing.dart';

/// Unified circular avatar widget. New code can use GamAvatar directly.
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.radius,
    this.imageUrl,
    this.fallbackIcon = Icons.person_rounded,
    this.fallbackColor,
    this.fallbackIconColor,
    this.label,
    this.backgroundColor,
    this.border,
    this.elevation = 0,
  });

  final double radius;
  final String? imageUrl;
  final IconData fallbackIcon;
  final Color? fallbackColor;
  final Color? fallbackIconColor;
  final String? label;
  final Color? backgroundColor;
  final BoxBorder? border;
  final double elevation;

  @override
  Widget build(BuildContext context) {
    final bg        = backgroundColor ?? AppColors.saffron50;
    final iconColor = fallbackIconColor ?? AppColors.saffron600;
    final iconSize  = (radius * 1.0).clamp(12.0, 56.0);

    return Material(
      elevation: elevation,
      shape: const CircleBorder(),
      color: Colors.transparent,
      child: Container(
        width: radius * 2,
        height: radius * 2,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: imageUrl != null ? Colors.transparent : bg,
          border: border,
        ),
        clipBehavior: Clip.antiAlias,
        child: imageUrl != null
            ? CachedNetworkImage(
                imageUrl: imageUrl!,
                fit: BoxFit.cover,
                placeholder: (_, _) => Container(color: context.clrSand100),
                errorWidget: (_, _, _) => _fallback(bg, iconColor, iconSize),
              )
            : _fallback(bg, iconColor, iconSize),
      ),
    );
  }

  Widget _fallback(Color bg, Color iconColor, double iconSize) {
    if (label != null && label!.isNotEmpty) {
      return Container(
        color: bg,
        child: Center(
          child: Text(
            label![0].toUpperCase(),
            style: TextStyle(
              color: iconColor,
              fontSize: iconSize * 0.65,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
    }
    return Container(
      color: bg,
      child: Center(child: Icon(fallbackIcon, size: iconSize, color: iconColor)),
    );
  }
}

/// Rounded-rectangle image thumbnail.
class AppThumbnail extends StatelessWidget {
  const AppThumbnail({
    super.key,
    required this.size,
    this.imageUrl,
    this.fallbackIcon = Icons.image_rounded,
    this.fallbackColor,
    this.borderRadius,
    this.border,
    this.fit = BoxFit.cover,
  });

  final double size;
  final String? imageUrl;
  final IconData fallbackIcon;
  final Color? fallbackColor;
  final double? borderRadius;
  final BoxBorder? border;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final radius    = borderRadius ?? AppRadii.r3.toDouble();
    final bg        = fallbackColor ?? context.clrSand50;
    final iconColor = AppColors.saffron600;
    final iconSize  = (size * 0.5).clamp(16.0, 48.0);

    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(radius),
        border: border,
      ),
      clipBehavior: Clip.antiAlias,
      child: imageUrl != null
          ? CachedNetworkImage(
              imageUrl: imageUrl!,
              fit: fit,
              placeholder: (_, _) => Container(color: context.clrSand100),
              errorWidget: (_, _, _) => Center(
                child: Icon(fallbackIcon, size: iconSize, color: iconColor),
              ),
            )
          : Center(child: Icon(fallbackIcon, size: iconSize, color: iconColor)),
    );
  }
}

/// Full-width network image with shimmer and error state.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.errorIcon = Icons.broken_image_rounded,
  });

  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final IconData errorIcon;

  @override
  Widget build(BuildContext context) {
    Widget img = CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      placeholder: (_, _) => Container(
        width: width, height: height,
        color: context.clrSand100,
        child: Center(
          child: SizedBox(
            width: 20, height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2, color: AppColors.saffron500.withValues(alpha: 0.6)),
          ),
        ),
      ),
      errorWidget: (_, _, _) => Container(
        width: width, height: height,
        color: context.clrSand50,
        child: Center(child: Icon(errorIcon, color: context.clrInk4, size: 28)),
      ),
    );

    if (borderRadius != null) {
      img = ClipRRect(borderRadius: borderRadius!, child: img);
    }
    return img;
  }
}
