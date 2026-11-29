import 'package:flutter/material.dart';

class CardParticlesPainter extends CustomPainter {
  final double animationValue;
  const CardParticlesPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.1)..style = PaintingStyle.fill;
    _drawStar(canvas, paint, Offset(size.width * 0.15, size.height * 0.3), 7.0 + 3.0 * animationValue);
    _drawStar(canvas, paint, Offset(size.width * 0.85, size.height * 0.25), 5.0 + 2.0 * (1.0 - animationValue));
    _drawStar(canvas, paint, Offset(size.width * 0.75, size.height * 0.75), 4.0 + 1.5 * animationValue);
  }

  void _drawStar(Canvas canvas, Paint paint, Offset center, double size) {
    final path = Path()
      ..moveTo(center.dx, center.dy - size)
      ..quadraticBezierTo(center.dx, center.dy, center.dx + size, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy + size)
      ..quadraticBezierTo(center.dx, center.dy, center.dx - size, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy - size);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CardParticlesPainter oldDelegate) =>
      oldDelegate.animationValue != animationValue;
}

class IslamicPatternPainter extends CustomPainter {
  final Color color;
  const IslamicPatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 0.8;
    const step = 52.0;
    for (double i = -step; i < size.width + step; i += step) {
      for (double j = -step; j < size.height + step; j += step) {
        _drawTile(canvas, paint, i, j, step);
      }
    }
  }

  void _drawTile(Canvas canvas, Paint paint, double i, double j, double step) {
    canvas.drawRect(Rect.fromLTWH(i, j, step, step), paint);
    canvas.save();
    canvas.translate(i + step / 2, j + step / 2);
    canvas.rotate(0.785398);
    canvas.drawRect(Rect.fromLTRB(-step / 2, -step / 2, step / 2, step / 2), paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
