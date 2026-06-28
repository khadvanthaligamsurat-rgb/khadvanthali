import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../config/app_colors.dart';

class GamMarigold extends StatelessWidget {
  const GamMarigold({super.key, this.size = 24, this.color, this.center});
  final double size;
  final Color? color;
  final Color? center;

  @override
  Widget build(BuildContext context) {
    final petal = color ?? AppColors.saffron500;
    final ctr   = center ?? Colors.white;
    return SizedBox(
      width: size, height: size,
      child: CustomPaint(painter: _MarigoldPainter(petal, ctr)),
    );
  }
}

class _MarigoldPainter extends CustomPainter {
  _MarigoldPainter(this.petal, this.center);
  final Color petal;
  final Color center;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final cx = w / 2, cy = h / 2;
    final petalPaint = Paint()..color = petal.withValues(alpha: petal.a * 0.85);

    for (int i = 0; i < 8; i++) {
      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(i * math.pi / 4);
      final rect = Rect.fromCenter(
        center: Offset(0, -h * 0.25),
        width: w * 0.20, height: h * 0.34,
      );
      canvas.drawOval(rect, petalPaint);
      canvas.restore();
    }
    canvas.drawCircle(Offset(cx, cy), w * 0.10, Paint()..color = center);
    canvas.drawCircle(Offset(cx, cy), w * 0.04, Paint()..color = petal);
  }

  @override
  bool shouldRepaint(covariant _MarigoldPainter old) =>
      old.petal != petal || old.center != center;
}
