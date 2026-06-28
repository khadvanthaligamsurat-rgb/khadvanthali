import 'package:flutter/material.dart';
import '../../config/app_colors.dart';

class GamToran extends StatelessWidget {
  const GamToran({super.key, this.height = 22, this.color});
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity, height: height,
      child: CustomPaint(painter: _ToranPainter(color ?? context.clrBorderStrong)),
    );
  }
}

class _ToranPainter extends CustomPainter {
  _ToranPainter(this.threadColor);
  final Color? threadColor;

  static const _palette = [
    AppColors.saffron500,
    AppColors.haldi,
    AppColors.sindoor,
    AppColors.mehndi,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final w = size.width;

    final thread = Paint()
      ..color = (threadColor ?? AppColors.borderStrong).withValues(alpha: 0.4)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    final path = Path()..moveTo(0, h * 0.1);
    const step = 40.0;
    for (double x = 0; x < w; x += step) {
      path.quadraticBezierTo(x + step / 2, h * 0.6, x + step, h * 0.1);
    }
    canvas.drawPath(path, thread);

    const beadStep = 20.0;
    int i = 0;
    for (double x = beadStep / 2; x < w; x += beadStep) {
      final c = _palette[i % _palette.length];
      final paint = Paint()..color = c;
      final cy = h * 0.65;
      if (i.isEven) {
        canvas.drawOval(
          Rect.fromCenter(center: Offset(x, cy), width: 6, height: 10),
          paint,
        );
      } else {
        canvas.drawCircle(Offset(x, cy), 2.6, paint);
      }
      i++;
    }
  }

  @override
  bool shouldRepaint(covariant _ToranPainter old) => false;
}
