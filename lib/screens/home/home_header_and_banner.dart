import 'package:flutter/material.dart';
import '../../l10n/app_strings.dart';
import '../../widgets/glass_widgets.dart';

class HeaderHero extends StatefulWidget {
  const HeaderHero({super.key});

  @override
  State<HeaderHero> createState() => _HeaderHeroState();
}

class _HeaderHeroState extends State<HeaderHero> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat(reverse: true);
  late final Animation<double> _glowAnimation = Tween<double>(begin: 0.85, end: 1.2).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  late final Animation<double> _scaleAnimation = Tween<double>(begin: 0.97, end: 1.03).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _buildRadialGlow(theme, isDark),
          _buildOuterRing(theme, isDark),
        ],
      ),
    );
  }

  Widget _buildRadialGlow(ThemeData theme, bool isDark) {
    return AnimatedBuilder(
      animation: _glowAnimation,
      builder: (context, _) => Container(
        width: 100 * _glowAnimation.value,
        height: 100 * _glowAnimation.value,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [theme.colorScheme.primary.withValues(alpha: isDark ? 0.18 : 0.15), theme.colorScheme.primary.withValues(alpha: 0.0)],
          ),
        ),
      ),
    );
  }

  Widget _buildOuterRing(ThemeData theme, bool isDark) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.2), width: 1.5)),
      padding: const EdgeInsets.all(6),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [theme.colorScheme.primary.withValues(alpha: isDark ? 0.15 : 0.08), theme.colorScheme.primary.withValues(alpha: isDark ? 0.08 : 0.03)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.15), width: 1),
        ),
        child: Icon(Icons.mosque_rounded, size: 32, color: theme.colorScheme.primary),
      ),
    );
  }
}

class ShimmerText extends StatefulWidget {
  final String text;
  final TextStyle style;

  const ShimmerText({super.key, required this.text, required this.style});

  @override
  State<ShimmerText> createState() => _ShimmerTextState();
}

class _ShimmerTextState extends State<ShimmerText> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (bounds) => LinearGradient(
          colors: [widget.style.color ?? Colors.black, Theme.of(context).colorScheme.secondary, widget.style.color ?? Colors.black],
          stops: const [0.3, 0.5, 0.7],
          begin: Alignment(-1.5 + (_controller.value * 3.0), -0.2),
          end: Alignment(-0.5 + (_controller.value * 3.0), 0.2),
        ).createShader(bounds),
        child: Text(widget.text, style: widget.style, textAlign: TextAlign.center),
      ),
    );
  }
}

class GazaDedicationBanner extends StatelessWidget {
  final String lang;
  final bool isDark;
  final ThemeData theme;

  const GazaDedicationBanner({super.key, required this.lang, required this.isDark, required this.theme});

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: 20,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      borderColor: const Color(0x33EF4444),
      glowColor: const Color(0x14EF4444),
      gradientColors: isDark ? const [Color(0x28EF4444), Color(0x10EF4444)] : const [Color(0x18EF4444), Color(0x0AEF4444)],
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.favorite, color: Color(0xFFEF4444), size: 18),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              AppStrings.get('gaza_banner', lang),
              style: theme.textTheme.bodySmall?.copyWith(color: isDark ? Colors.white : const Color(0xFF1A2A2A), fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class BasmalaGreeting extends StatelessWidget {
  final String lang;
  final ThemeData theme;

  const BasmalaGreeting({super.key, required this.lang, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShimmerText(
          text: 'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ',
          style: theme.textTheme.titleMedium!.copyWith(color: theme.colorScheme.secondary, fontWeight: FontWeight.w700, letterSpacing: 0.5),
        ),
        const SizedBox(height: 8),
        Text(
          AppStrings.get('choose_adhkar', lang),
          style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
