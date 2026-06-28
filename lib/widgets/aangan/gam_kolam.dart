import 'dart:math' as math;
import 'package:flutter/material.dart';

class GamKolamCorner extends StatelessWidget {
  const GamKolamCorner({super.key, this.size = 80, this.color, this.opacity = 0.18});
  final double size;
  final Color? color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final c = (color ?? Theme.of(context).colorScheme.primary).withValues(alpha: opacity);
    return SizedBox(
      width: size, height: size,
      child: CustomPaint(painter: _KolamPainter(c)),
    );
  }
}

class _KolamPainter extends CustomPainter {
  _KolamPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2, cy = size.height / 2;
    final r  = size.shortestSide;
    final stroke = Paint()
      ..color = color
      ..strokeWidth = r * 0.015
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(Offset(cx, cy), r * 0.075, stroke);
    canvas.drawCircle(Offset(cx, cy), r * 0.175, stroke);
    canvas.drawCircle(Offset(cx, cy), r * 0.275, stroke);

    for (int i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(a);
      canvas.drawLine(Offset(0, -r * 0.325), Offset(0, -r * 0.425), stroke);
      canvas.restore();
    }

    final fill = Paint()..color = color;
    for (int i = 0; i < 4; i++) {
      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(i * math.pi / 2);
      final path = Path()
        ..moveTo(0, -r * 0.18)
        ..quadraticBezierTo(r * 0.05, -r * 0.13, 0, -r * 0.08)
        ..quadraticBezierTo(-r * 0.05, -r * 0.13, 0, -r * 0.18)
        ..close();
      canvas.drawPath(path, fill);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _KolamPainter old) => old.color != color;
}
