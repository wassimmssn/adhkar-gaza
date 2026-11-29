import 'package:flutter/material.dart';
import '../../l10n/app_strings.dart';

class StreakHeroBanner extends StatelessWidget {
  final bool isDark;
  final Color primaryColor;
  final Color secondaryColor;
  final String lang;

  const StreakHeroBanner({
    super.key,
    required this.isDark,
    required this.primaryColor,
    required this.secondaryColor,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      decoration: _bannerDecoration(),
      child: Column(
        children: [
          _buildIconBadge(),
          const SizedBox(height: 12),
          Text(
            AppStrings.get('sijil_subtitle', lang),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            AppStrings.get('sijil_hadith', lang),
            style: TextStyle(fontFamily: 'Amiri', fontSize: 16, fontWeight: FontWeight.w600, color: secondaryColor),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  BoxDecoration _bannerDecoration() {
    return BoxDecoration(
      gradient: LinearGradient(
        colors: isDark
            ? [const Color(0xFF1E293B).withValues(alpha: 0.8), const Color(0xFF0F172A).withValues(alpha: 0.9)]
            : const [Color(0xFFFFFFFF), Color(0xFFF0FDF4)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: primaryColor.withValues(alpha: isDark ? 0.25 : 0.15), width: 1),
      boxShadow: [
        BoxShadow(color: primaryColor.withValues(alpha: isDark ? 0.12 : 0.06), blurRadius: 20, offset: const Offset(0, 8)),
      ],
    );
  }

  Widget _buildIconBadge() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: primaryColor.withValues(alpha: isDark ? 0.15 : 0.1),
        border: Border.all(color: primaryColor.withValues(alpha: 0.3), width: 1),
      ),
      child: Icon(Icons.auto_graph_rounded, color: primaryColor, size: 32),
    );
  }
}

class StreakKpiRow extends StatelessWidget {
  final int currentStreak;
  final int bestStreak;
  final int totalSessions;
  final bool isDark;
  final Color primaryColor;
  final String lang;

  const StreakKpiRow({
    super.key,
    required this.currentStreak,
    required this.bestStreak,
    required this.totalSessions,
    required this.isDark,
    required this.primaryColor,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    final daysUnit = AppStrings.get('sijil_unit_days', lang);
    return Row(
      children: [
        Expanded(
          child: _StreakKpiCard(
            icon: Icons.local_fire_department_rounded,
            iconColor: const Color(0xFFF97316),
            value: '$currentStreak',
            unit: daysUnit,
            title: AppStrings.get('sijil_current_streak', lang),
            isDark: isDark,
            primaryColor: primaryColor,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StreakKpiCard(
            icon: Icons.emoji_events_rounded,
            iconColor: const Color(0xFFEAB308),
            value: '$bestStreak',
            unit: daysUnit,
            title: AppStrings.get('sijil_best_streak', lang),
            isDark: isDark,
            primaryColor: primaryColor,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StreakKpiCard(
            icon: Icons.check_circle_rounded,
            iconColor: const Color(0xFF10B981),
            value: '$totalSessions',
            unit: AppStrings.get('sijil_unit_sessions', lang),
            title: AppStrings.get('sijil_total_sessions', lang),
            isDark: isDark,
            primaryColor: primaryColor,
          ),
        ),
      ],
    );
  }
}

class _StreakKpiCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String unit;
  final String title;
  final bool isDark;
  final Color primaryColor;

  const _StreakKpiCard({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.unit,
    required this.title,
    required this.isDark,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B).withValues(alpha: 0.6) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primaryColor.withValues(alpha: isDark ? 0.18 : 0.1)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.03), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(height: 8),
          _buildValueRow(),
          const SizedBox(height: 2),
          Text(
            title,
            style: TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w600, color: isDark ? Colors.white70 : const Color(0xFF64748B)),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildValueRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(value, style: const TextStyle(fontFamily: 'Cairo', fontSize: 22, fontWeight: FontWeight.w900)),
        const SizedBox(width: 3),
        Text(unit, style: TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w600, color: isDark ? Colors.white60 : Colors.black54)),
      ],
    );
  }
}

class StreakWisdomCard extends StatelessWidget {
  final bool isDark;
  final Color primaryColor;
  final Color secondaryColor;
  final String lang;

  const StreakWisdomCard({
    super.key,
    required this.isDark,
    required this.primaryColor,
    required this.secondaryColor,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: primaryColor.withValues(alpha: isDark ? 0.08 : 0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primaryColor.withValues(alpha: isDark ? 0.2 : 0.12)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline_rounded, color: secondaryColor, size: 24),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.get('sijil_wisdom_title', lang),
                  style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700, fontSize: 14, color: isDark ? Colors.white : const Color(0xFF1E293B)),
                ),
                const SizedBox(height: 4),
                Text(
                  AppStrings.get('sijil_wisdom_text', lang),
                  style: TextStyle(fontFamily: 'Amiri', fontSize: 15, height: 1.8, color: isDark ? Colors.white70 : const Color(0xFF475569)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
