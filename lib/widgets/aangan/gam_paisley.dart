import 'package:flutter/material.dart';

class GamPaisley extends StatelessWidget {
  const GamPaisley({super.key, this.size = 24, this.color, this.opacity = 1.0});

  final double size;
  final Color? color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final c = (color ?? Theme.of(context).colorScheme.primary).withValues(alpha: opacity);
    return SizedBox(
      width: size, height: size,
      child: CustomPaint(painter: _PaisleyPainter(c)),
    );
  }
}

class _PaisleyPainter extends CustomPainter {
  _PaisleyPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final stroke = Paint()
      ..color = color
      ..strokeWidth = w * 0.05
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(w * 0.5, h * 0.08)
      ..cubicTo(w * 0.92, h * 0.08, w * 0.95, h * 0.50, w * 0.66, h * 0.90)
      ..cubicTo(w * 0.40, h * 1.05, w * 0.10, h * 0.85, w * 0.10, h * 0.50)
      ..cubicTo(w * 0.10, h * 0.30, w * 0.25, h * 0.20, w * 0.45, h * 0.20)
      ..cubicTo(w * 0.60, h * 0.20, w * 0.66, h * 0.32, w * 0.66, h * 0.42)
      ..cubicTo(w * 0.66, h * 0.55, w * 0.55, h * 0.60, w * 0.45, h * 0.58);

    canvas.drawPath(path, stroke);

    final dot = Paint()..color = color.withValues(alpha: color.a * 0.5);
    canvas.drawCircle(Offset(w * 0.42, h * 0.55), w * 0.045, dot);
  }

  @override
  bool shouldRepaint(covariant _PaisleyPainter old) => old.color != color;
}
