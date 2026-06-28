import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/app_colors.dart';

class GamLogo extends StatelessWidget {
  const GamLogo({
    super.key,
    this.size = 40,
    this.color,
    this.glyphColor,
    this.usePremiumAsset = true,
  });

  final double size;
  final Color? color;
  final Color? glyphColor;
  final bool usePremiumAsset;

  @override
  Widget build(BuildContext context) {
    // Check if colors are defaults or custom
    final isDefaultColor = color == null || color == AppColors.saffron500;
    final isDefaultGlyph = glyphColor == null || glyphColor == Colors.white;

    if (usePremiumAsset && isDefaultColor && isDefaultGlyph) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.10),
              blurRadius: size * 0.15,
              offset: Offset(0, size * 0.05),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(size * 0.22), // Sleek rounded app icon style
          child: Image.asset(
            'assets/app_icon/gam_icon_1024.png',
            width: size,
            height: size,
            fit: BoxFit.cover,
          ),
        ),
      );
    }

    final c = color ?? AppColors.saffron500;
    final g = glyphColor ?? Colors.white;
    return SizedBox(
      width: size, height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(painter: _HexPainter(c), size: Size(size, size)),
          Padding(
            padding: EdgeInsets.only(top: size * 0.05),
            child: Text(
              'K',
              style: GoogleFonts.newsreader(
                fontSize: size * 0.55,
                fontWeight: FontWeight.w700,
                color: g, height: 1.0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HexPainter extends CustomPainter {
  _HexPainter(this.fill);
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final path = Path()
      ..moveTo(w * 0.50, h * 0.04)
      ..lineTo(w * 0.90, h * 0.26)
      ..lineTo(w * 0.90, h * 0.74)
      ..lineTo(w * 0.50, h * 0.96)
      ..lineTo(w * 0.10, h * 0.74)
      ..lineTo(w * 0.10, h * 0.26)
      ..close();
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(path, Paint()
      ..color = Colors.black.withValues(alpha: 0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1);
  }

  @override
  bool shouldRepaint(covariant _HexPainter old) => old.fill != fill;
}
