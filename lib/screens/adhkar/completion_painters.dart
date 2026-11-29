import 'dart:math' as math;
import 'package:flutter/material.dart';

class QuoteBadge extends StatelessWidget {
  final String character;
  final Color primaryColor;
  final Color scaffoldColor;

  const QuoteBadge({
    super.key,
    required this.character,
    required this.primaryColor,
    required this.scaffoldColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryColor, primaryColor.withValues(alpha: 0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: primaryColor.withValues(alpha: 0.25), blurRadius: 10, offset: const Offset(0, 3))],
        border: Border.all(color: scaffoldColor, width: 3),
      ),
      child: Center(
        child: Transform.translate(
          offset: const Offset(0, 4),
          child: Text(character, style: const TextStyle(fontFamily: 'Amiri', fontSize: 24, height: 1.0, color: Colors.white, fontWeight: FontWeight.w900)),
        ),
      ),
    );
  }
}

class CompletionActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isPrimary;
  final Color primaryColor;
  final bool isDark;
  final Color scaffoldColor;
  final VoidCallback onTap;

  const CompletionActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.isPrimary,
    required this.primaryColor,
    required this.isDark,
    required this.scaffoldColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: _buttonDecoration(),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: isPrimary ? Colors.white : primaryColor, size: 22),
              const SizedBox(width: 8),
              Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700, color: isPrimary ? Colors.white : primaryColor)),
            ],
          ),
        ),
      ),
    );
  }

  BoxDecoration _buttonDecoration() {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      gradient: isPrimary ? LinearGradient(colors: [primaryColor, primaryColor.withValues(alpha: 0.8)]) : null,
      color: isPrimary ? null : scaffoldColor,
      border: isPrimary ? null : Border.all(color: primaryColor.withValues(alpha: 0.25), width: 1.5),
      boxShadow: [
        BoxShadow(
          color: isPrimary
              ? primaryColor.withValues(alpha: 0.3)
              : (isDark ? Colors.black.withValues(alpha: 0.15) : primaryColor.withValues(alpha: 0.04)),
          blurRadius: isPrimary ? 16 : 10,
          offset: Offset(0, isPrimary ? 6 : 3),
        ),
      ],
    );
  }
}

class RubElHizbPainter extends CustomPainter {
  final Color color;
  final Color glowColor;
  final bool isDark;

  const RubElHizbPainter({required this.color, required this.glowColor, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.4;
    canvas.drawCircle(center, radius * 0.7, Paint()..color = glowColor..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15));

    final fill = Paint()..color = color.withValues(alpha: isDark ? 0.25 : 0.15)..style = PaintingStyle.fill;
    final stroke = Paint()..color = color.withValues(alpha: isDark ? 0.5 : 0.3)..style = PaintingStyle.stroke..strokeWidth = 1.5;

    _drawRotatedSquare(canvas, center, radius, 0, fill);
    _drawRotatedSquare(canvas, center, radius, 0, stroke);
    _drawRotatedSquare(canvas, center, radius, math.pi / 4, fill);
    _drawRotatedSquare(canvas, center, radius, math.pi / 4, stroke);

    canvas.drawCircle(center, radius * 0.5, Paint()..color = color.withValues(alpha: isDark ? 0.08 : 0.05)..style = PaintingStyle.fill);
    canvas.drawCircle(center, radius * 0.5, Paint()..color = color.withValues(alpha: isDark ? 0.3 : 0.2)..style = PaintingStyle.stroke..strokeWidth = 1);
  }

  void _drawRotatedSquare(Canvas canvas, Offset center, double radius, double angle, Paint paint) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: radius * 2, height: radius * 2), paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant RubElHizbPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.isDark != isDark;
}

class ConfettiParticle {
  final double angle;
  final double speed;
  final double size;
  final Color color;

  const ConfettiParticle({required this.angle, required this.speed, required this.size, required this.color});
}

class ConfettiPainter extends CustomPainter {
  final List<ConfettiParticle> particles;
  final double progress;

  const ConfettiPainter({required this.particles, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height * 0.15;
    final opacity = (1.0 - progress).clamp(0.0, 1.0);

    for (final p in particles) {
      final dist = p.speed * progress;
      final x = centerX + math.cos(p.angle) * dist;
      final y = centerY + math.sin(p.angle) * dist + (progress * progress * 100);
      final s = p.size * (1.0 - progress * 0.5);
      final path = Path()
        ..moveTo(x, y - s)
        ..quadraticBezierTo(x, y, x + s, y)
        ..quadraticBezierTo(x, y, x, y + s)
        ..quadraticBezierTo(x, y, x - s, y)
        ..quadraticBezierTo(x, y, x, y - s);
      canvas.drawPath(path, Paint()..color = p.color.withValues(alpha: opacity * 0.8)..style = PaintingStyle.fill);
    }
  }

  @override
  bool shouldRepaint(covariant ConfettiPainter oldDelegate) => oldDelegate.progress != progress;
}
