import 'package:flutter/material.dart';
import '../../config/app_colors.dart';

class GamDottedDivider extends StatelessWidget {
  const GamDottedDivider({
    super.key,
    this.color,
    this.gap = 6,
    this.dot = 1.4,
    this.padding = const EdgeInsets.symmetric(vertical: 10),
  });

  final Color? color;
  final double gap;
  final double dot;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: padding,
      child: SizedBox(
        height: dot * 2,
        child: CustomPaint(
          painter: _DotPainter(
            color ?? (dark ? AppColors.darkBorderStrong : context.clrBorderStrong),
            gap, dot,
          ),
          size: const Size(double.infinity, 0),
        ),
      ),
    );
  }
}

class _DotPainter extends CustomPainter {
  _DotPainter(this.color, this.gap, this.r);
  final Color color;
  final double gap;
  final double r;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    final y = size.height / 2;
    for (double x = r; x < size.width; x += gap + r) {
      canvas.drawCircle(Offset(x, y), r, p);
    }
  }

  @override
  bool shouldRepaint(covariant _DotPainter old) =>
      old.color != color || old.gap != gap || old.r != r;
}
