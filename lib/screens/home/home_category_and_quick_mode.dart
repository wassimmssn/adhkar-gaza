import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_strings.dart';
import '../../providers/adhkar_provider.dart';
import 'home_painters.dart';

class QuickModeToggleCard extends StatelessWidget {
  final ThemeData theme;
  final String lang;

  const QuickModeToggleCard({super.key, required this.theme, required this.lang});

  @override
  Widget build(BuildContext context) {
    final isDark = theme.brightness == Brightness.dark;
    return Consumer<AdhkarProvider>(
      builder: (context, provider, _) => GestureDetector(
        onTap: () => provider.setQuickMode(!provider.quickMode),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: _toggleDecoration(provider.quickMode, isDark),
            child: _buildToggleRow(provider),
          ),
        ),
      ),
    );
  }

  BoxDecoration _toggleDecoration(bool active, bool isDark) {
    final bgColor = active
        ? theme.colorScheme.primary.withValues(alpha: isDark ? 0.15 : 0.08)
        : (isDark ? Colors.white.withValues(alpha: 0.04) : Colors.white.withValues(alpha: 0.7));
    final borderColor = active
        ? theme.colorScheme.primary.withValues(alpha: isDark ? 0.4 : 0.25)
        : (isDark ? Colors.white.withValues(alpha: 0.06) : theme.colorScheme.primary.withValues(alpha: 0.06));
    return BoxDecoration(
      color: bgColor,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: borderColor, width: 1.5),
      boxShadow: [
        BoxShadow(
          color: active
              ? theme.colorScheme.primary.withValues(alpha: 0.12)
              : (isDark ? Colors.black.withValues(alpha: 0.15) : theme.colorScheme.primary.withValues(alpha: 0.03)),
          blurRadius: active ? 16 : 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  Widget _buildToggleRow(AdhkarProvider provider) {
    final active = provider.quickMode;
    final labelColor = active ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: active ? theme.colorScheme.primary.withValues(alpha: 0.2) : theme.colorScheme.onSurface.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.bolt_rounded, size: 20, color: labelColor),
        ),
        const SizedBox(width: 12),
        Text(AppStrings.get('quick_mode', lang), style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: labelColor)),
        const SizedBox(width: 16),
        SizedBox(
          height: 20,
          width: 36,
          child: Transform.scale(scale: 0.85, child: Switch.adaptive(value: active, onChanged: provider.setQuickMode)),
        ),
      ],
    );
  }
}

class HomeCategoryCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradientColors;
  final Color glowColor;
  final VoidCallback onTap;

  const HomeCategoryCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradientColors,
    required this.glowColor,
    required this.onTap,
  });

  @override
  State<HomeCategoryCard> createState() => _HomeCategoryCardState();
}

class _HomeCategoryCardState extends State<HomeCategoryCard> with TickerProviderStateMixin {
  late final AnimationController _pressController = AnimationController(duration: const Duration(milliseconds: 150), vsync: this);
  late final AnimationController _pulseController = AnimationController(duration: const Duration(seconds: 4), vsync: this)..repeat(reverse: true);
  late final Animation<double> _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(CurvedAnimation(parent: _pressController, curve: Curves.easeInOut));

  @override
  void dispose() {
    _pressController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) => Transform.scale(scale: _scaleAnimation.value, child: child),
      child: GestureDetector(
        onTapDown: (_) => _pressController.forward(),
        onTapUp: (_) {
          _pressController.reverse();
          widget.onTap();
        },
        onTapCancel: () => _pressController.reverse(),
        child: _buildCardSurface(context, isDark),
      ),
    );
  }

  Widget _buildCardSurface(BuildContext context, bool isDark) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 420),
      decoration: _cardDecoration(isDark),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            _buildParticlesLayer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              child: Row(
                children: [
                  _buildIconRing(),
                  const SizedBox(width: 20),
                  _buildTitleColumn(),
                  _buildTrailingArrow(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration(bool isDark) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(28),
      gradient: LinearGradient(colors: widget.gradientColors, begin: Alignment.topLeft, end: Alignment.bottomRight),
      boxShadow: [
        BoxShadow(color: widget.glowColor.withValues(alpha: isDark ? 0.25 : 0.3), blurRadius: 28, offset: const Offset(0, 12), spreadRadius: -4),
        if (isDark) BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 12, offset: const Offset(0, 4)),
      ],
      border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 1),
    );
  }

  Widget _buildParticlesLayer() {
    return Positioned.fill(
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, _) => CustomPaint(painter: CardParticlesPainter(animationValue: _pulseController.value)),
      ),
    );
  }

  Widget _buildIconRing() {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white.withValues(alpha: 0.18), width: 1.5)),
      padding: const EdgeInsets.all(4),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1),
        ),
        child: Icon(widget.icon, size: 28, color: Colors.white),
      ),
    );
  }

  Widget _buildTitleColumn() {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.3,
              shadows: [Shadow(color: Colors.black26, offset: Offset(0, 2), blurRadius: 6)],
            ),
          ),
          const SizedBox(height: 4),
          Text(widget.subtitle, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.white.withValues(alpha: 0.85))),
        ],
      ),
    );
  }

  Widget _buildTrailingArrow(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)),
      child: Transform.scale(
        scaleX: Directionality.of(context) == TextDirection.rtl ? -1 : 1,
        child: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 16),
      ),
    );
  }
}
