import 'package:flutter/material.dart';
import 'prayer_info_model.dart';

class PrayerCard extends StatefulWidget {
  final PrayerInfo prayer;
  final bool isDark;
  final String lang;
  final VoidCallback onTap;

  const PrayerCard({
    super.key,
    required this.prayer,
    required this.isDark,
    required this.lang,
    required this.onTap,
  });

  @override
  State<PrayerCard> createState() => _PrayerCardState();
}

class _PrayerCardState extends State<PrayerCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressController = AnimationController(
    duration: const Duration(milliseconds: 120),
    vsync: this,
  );
  late final Animation<double> _scaleAnim = Tween<double>(begin: 1.0, end: 0.96).animate(
    CurvedAnimation(parent: _pressController, curve: Curves.easeInOut),
  );

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnim,
      builder: (context, child) => Transform.scale(scale: _scaleAnim.value, child: child),
      child: GestureDetector(
        onTapDown: (_) => _pressController.forward(),
        onTapUp: (_) {
          _pressController.reverse();
          widget.onTap();
        },
        onTapCancel: () => _pressController.reverse(),
        child: _buildCardSurface(context),
      ),
    );
  }

  Widget _buildCardSurface(BuildContext context) {
    final prayer = widget.prayer;
    final isDark = widget.isDark;
    return Container(
      decoration: _cardDecoration(prayer, isDark),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            _buildGlowBubble(prayer, isDark),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              child: Row(
                children: [
                  _buildIconBox(prayer),
                  const SizedBox(width: 16),
                  _buildTexts(prayer, isDark),
                  _buildChevron(context, prayer, isDark),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration(PrayerInfo prayer, bool isDark) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          prayer.gradientColors[0].withValues(alpha: isDark ? 0.15 : 0.10),
          prayer.gradientColors[1].withValues(alpha: isDark ? 0.08 : 0.05),
        ],
      ),
      border: Border.all(
        color: prayer.gradientColors[0].withValues(alpha: isDark ? 0.25 : 0.20),
        width: 1.2,
      ),
      boxShadow: [
        BoxShadow(
          color: prayer.glowColor.withValues(alpha: isDark ? 0.12 : 0.08),
          blurRadius: 20,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  Widget _buildGlowBubble(PrayerInfo prayer, bool isDark) {
    return Positioned(
      left: -30,
      top: -20,
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              prayer.glowColor.withValues(alpha: isDark ? 0.10 : 0.07),
              Colors.transparent,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIconBox(PrayerInfo prayer) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: prayer.gradientColors,
        ),
        boxShadow: [
          BoxShadow(
            color: prayer.glowColor.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(prayer.icon, color: Colors.white, size: 28),
    );
  }

  Widget _buildTexts(PrayerInfo prayer, bool isDark) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            prayer.getName(widget.lang),
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : const Color(0xFF1A2A2A),
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            prayer.getSubtitle(widget.lang),
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF5A6B6B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChevron(BuildContext context, PrayerInfo prayer, bool isDark) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: prayer.gradientColors[0].withValues(alpha: isDark ? 0.15 : 0.10),
      ),
      child: Transform.scale(
        scaleX: Directionality.of(context) == TextDirection.rtl ? -1 : 1,
        child: Icon(Icons.arrow_forward_ios_rounded, color: prayer.gradientColors[0], size: 16),
      ),
    );
  }
}
