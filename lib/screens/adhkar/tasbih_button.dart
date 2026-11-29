import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/settings_provider.dart';

class TasbihButton extends StatelessWidget {
  final int remainingCount;
  final ThemeData theme;
  final VoidCallback onTap;

  const TasbihButton({
    super.key,
    required this.remainingCount,
    required this.theme,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final isFrench = Provider.of<SettingsProvider>(context, listen: false).isFrench;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: screenHeight * 0.25,
        decoration: _buttonDecoration(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('$remainingCount', style: const TextStyle(fontFamily: 'Cairo', fontSize: 52, fontWeight: FontWeight.w700, color: Colors.white)),
            const SizedBox(height: 4),
            Text(
              isFrench ? 'Toucher' : 'اضغط',
              style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w500, color: Colors.white.withValues(alpha: 0.85)),
            ),
          ],
        ),
      ),
    );
  }

  BoxDecoration _buttonDecoration() {
    return BoxDecoration(
      gradient: LinearGradient(
        colors: [theme.colorScheme.primary, theme.colorScheme.primary.withValues(alpha: 0.80)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ),
      borderRadius: const BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
      boxShadow: [BoxShadow(color: theme.colorScheme.primary.withValues(alpha: 0.35), blurRadius: 24, offset: const Offset(0, -6))],
    );
  }
}

class FullscreenCounterBadge extends StatelessWidget {
  final int remainingCount;
  final ThemeData theme;
  final bool isDark;

  const FullscreenCounterBadge({
    super.key,
    required this.remainingCount,
    required this.theme,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
      child: Container(
        key: ValueKey<int>(remainingCount),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              theme.colorScheme.primary.withValues(alpha: isDark ? 0.18 : 0.1),
              theme.colorScheme.primary.withValues(alpha: isDark ? 0.08 : 0.04),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.15)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.touch_app_rounded, size: 22, color: theme.colorScheme.primary.withValues(alpha: 0.6)),
            const SizedBox(width: 10),
            Text('$remainingCount', style: TextStyle(fontFamily: 'Cairo', fontSize: 32, fontWeight: FontWeight.w700, color: theme.colorScheme.primary)),
          ],
        ),
      ),
    );
  }
}

class RippleEntry {
  final Offset center;
  final AnimationController controller;
  final Animation<double> animation;

  RippleEntry({required this.center, required this.controller, required this.animation});
}

class RipplePainter extends CustomPainter {
  final Offset center;
  final double radius;
  final Color color;

  const RipplePainter({required this.center, required this.radius, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(center, radius, Paint()..color = color..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(RipplePainter old) =>
      old.radius != radius || old.color != color || old.center != center;
}
