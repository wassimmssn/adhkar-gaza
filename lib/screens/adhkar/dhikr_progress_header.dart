import 'package:flutter/material.dart';
import '../../l10n/app_strings.dart';

class DhikrProgressHeader extends StatelessWidget {
  final int currentIndex;
  final int totalCount;
  final int requiredRepeatCount;
  final String language;
  final ThemeData theme;
  final bool isDark;

  const DhikrProgressHeader({
    super.key,
    required this.currentIndex,
    required this.totalCount,
    required this.requiredRepeatCount,
    required this.language,
    required this.theme,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (currentIndex + 1) / totalCount;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 2),
      child: Column(
        children: [
          _buildTopRow(progress),
          const SizedBox(height: 6),
          _buildGradientBar(progress),
          const SizedBox(height: 10),
          if (totalCount <= 15) _buildStepDots(),
          const SizedBox(height: 8),
          _buildRequiredCountBadge(),
        ],
      ),
    );
  }

  Widget _buildTopRow(double progress) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildStepCounterBadge(),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: progress),
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOut,
          builder: (context, value, _) => Text(
            '${(value * 100).toInt()}%',
            style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800, color: theme.colorScheme.primary),
          ),
        ),
      ],
    );
  }

  Widget _buildStepCounterBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary.withValues(alpha: isDark ? 0.18 : 0.1),
            theme.colorScheme.primary.withValues(alpha: isDark ? 0.06 : 0.03),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.15)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.menu_book_rounded, size: 13, color: theme.colorScheme.primary),
          const SizedBox(width: 5),
          Text(
            'الذكر ${currentIndex + 1} من $totalCount',
            style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, fontWeight: FontWeight.w700, color: theme.colorScheme.primary),
          ),
        ],
      ),
    );
  }

  Widget _buildGradientBar(double progress) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: progress),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      builder: (context, value, _) => LayoutBuilder(
        builder: (context, constraints) => _buildProgressStack(constraints.maxWidth, value),
      ),
    );
  }

  Widget _buildProgressStack(double barWidth, double value) {
    final fillWidth = barWidth * value;
    final clampedFill = fillWidth.clamp(6.0, barWidth);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            height: 6,
            width: barWidth,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: isDark ? 0.08 : 0.06),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          if (fillWidth > 0) _buildFillSegment(clampedFill),
          if (fillWidth > 4) _buildTipDot(clampedFill),
        ],
      ),
    );
  }

  Widget _buildFillSegment(double width) {
    return Positioned(
      right: 0,
      top: 0,
      child: Container(
        height: 6,
        width: width,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [theme.colorScheme.primary.withValues(alpha: 0.6), theme.colorScheme.primary],
            begin: Alignment.centerRight,
            end: Alignment.centerLeft,
          ),
          borderRadius: BorderRadius.circular(4),
          boxShadow: [BoxShadow(color: theme.colorScheme.primary.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 2))],
        ),
      ),
    );
  }

  Widget _buildTipDot(double clampedFill) {
    return Positioned(
      right: clampedFill - 7,
      top: -4,
      child: Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          border: Border.all(color: theme.colorScheme.primary, width: 2.5),
          boxShadow: [BoxShadow(color: theme.colorScheme.primary.withValues(alpha: 0.4), blurRadius: 10, spreadRadius: 1)],
        ),
      ),
    );
  }

  Widget _buildStepDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalCount, _buildSingleDot),
    );
  }

  Widget _buildSingleDot(int index) {
    final isCompleted = index < currentIndex;
    final isCurrent = index == currentIndex;
    final color = isCompleted
        ? theme.colorScheme.primary
        : isCurrent
            ? theme.colorScheme.primary.withValues(alpha: 0.7)
            : theme.colorScheme.primary.withValues(alpha: isDark ? 0.12 : 0.1);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      margin: const EdgeInsets.symmetric(horizontal: 3),
      width: isCurrent ? 20 : 8,
      height: 8,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        color: color,
        boxShadow: isCurrent ? [BoxShadow(color: theme.colorScheme.primary.withValues(alpha: 0.4), blurRadius: 6)] : null,
      ),
    );
  }

  Widget _buildRequiredCountBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.secondary.withValues(alpha: isDark ? 0.15 : 0.1),
            theme.colorScheme.secondary.withValues(alpha: isDark ? 0.06 : 0.03),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.colorScheme.secondary.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.repeat_rounded, size: 14, color: theme.colorScheme.secondary),
          const SizedBox(width: 6),
          Text(
            AppStrings.get('required_count', language, {'count': '$requiredRepeatCount'}),
            style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600, color: theme.colorScheme.secondary),
          ),
        ],
      ),
    );
  }
}
