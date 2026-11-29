import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class GlassContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final double blur;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final List<Color>? gradientColors;
  final Color? borderColor;
  final Color? glowColor;
  final VoidCallback? onTap;

  const GlassContainer({
    super.key,
    required this.child,
    this.borderRadius = 24.0,
    this.blur = 16.0,
    this.padding,
    this.margin,
    this.gradientColors,
    this.borderColor,
    this.glowColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = gradientColors ??
        (isDark
            ? [const Color(0x2B131B2E), const Color(0x1A090D16)]
            : [const Color(0xCCFFFFFF), const Color(0x99FAF8F5)]);
    final border = borderColor ??
        (isDark ? const Color(0x332DD4BF) : const Color(0x22115E54));
    final glow = glowColor ??
        (isDark ? const Color(0x1A2DD4BF) : const Color(0x0C115E54));

    final card = _buildGlassCard(colors, border, glow);
    return onTap != null ? _GlassTapWrapper(onTap: onTap!, child: card) : card;
  }

  Widget _buildGlassCard(List<Color> colors, Color border, Color glow) {
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(color: glow, blurRadius: 20, spreadRadius: -2, offset: const Offset(0, 8)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding ?? const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: colors,
              ),
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(color: border, width: 1.2),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _GlassTapWrapper extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const _GlassTapWrapper({required this.child, required this.onTap});

  @override
  State<_GlassTapWrapper> createState() => _GlassTapWrapperState();
}

class _GlassTapWrapperState extends State<_GlassTapWrapper>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(milliseconds: 120), vsync: this);
    _scale = Tween<double>(begin: 1.0, end: 0.97)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scale,
      builder: (context, child) => Transform.scale(scale: _scale.value, child: child),
      child: GestureDetector(
        onTapDown: (_) => _controller.forward(),
        onTapUp: (_) {
          _controller.reverse();
          try {
            HapticFeedback.lightImpact();
          } catch (_) {}
          widget.onTap();
        },
        onTapCancel: () => _controller.reverse(),
        child: widget.child,
      ),
    );
  }
}
