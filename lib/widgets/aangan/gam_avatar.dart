import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../config/app_text_styles.dart';

class GamAvatar extends StatelessWidget {
  const GamAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.size = 36,
    this.hue,
  });

  final String name;
  final String? imageUrl;
  final double size;
  final double? hue;

  @override
  Widget build(BuildContext context) {
    final initials = _initials(name);
    final h = hue ?? 30.0;

    final fallback = Container(
      width: size, height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [
            HSLColor.fromAHSL(1, h, 0.55, 0.72).toColor(),
            HSLColor.fromAHSL(1, (h + 15) % 360, 0.60, 0.50).toColor(),
          ],
        ),
      ),
      child: Text(
        initials,
        style: AppTextStyles.title(Colors.white).copyWith(
          fontSize: size * 0.38,
          fontWeight: FontWeight.w500,
          height: 1,
        ),
      ),
    );

    if (imageUrl == null || imageUrl!.isEmpty) return fallback;

    return ClipOval(
      child: CachedNetworkImage(
        width: size, height: size,
        imageUrl: imageUrl!,
        fit: BoxFit.cover,
        placeholder: (_, _) => fallback,
        errorWidget: (_, _, _) => fallback,
      ),
    );
  }

  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts[1][0]).toUpperCase();
  }
}
