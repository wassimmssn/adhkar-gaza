import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_strings.dart';
import '../../models/daily_tracker.dart';
import '../../providers/settings_provider.dart';
import '../../providers/streak_provider.dart';
import '../../widgets/glass_widgets.dart';
import '../streak_dashboard_screen.dart';

class HomeStreakSummaryCard extends StatelessWidget {
  const HomeStreakSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = Provider.of<SettingsProvider>(context).language;
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;

    return Consumer<StreakProvider>(
      builder: (context, streakProvider, _) => GlassContainer(
        borderRadius: 24,
        padding: const EdgeInsets.all(20),
        borderColor: primaryColor.withValues(alpha: isDark ? 0.22 : 0.15),
        glowColor: primaryColor.withValues(alpha: 0.08),
        gradientColors: isDark
            ? [const Color(0xFF1E293B).withValues(alpha: 0.6), const Color(0xFF0F172A).withValues(alpha: 0.7)]
            : const [Colors.white, Color(0xFFF0FDF4)],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTopHeader(context, streakProvider.currentStreak, isDark, primaryColor, lang),
            const SizedBox(height: 16),
            _buildStatusPillsRow(streakProvider.todayData, isDark, lang),
          ],
        ),
      ),
    );
  }

  Widget _buildTopHeader(
      BuildContext context, int streak, bool isDark, Color primaryColor, String lang) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFFF59E0B).withValues(alpha: 0.15)),
              child: const Icon(Icons.local_fire_department_rounded, color: Color(0xFFF59E0B), size: 20),
            ),
            const SizedBox(width: 10),
            _buildStreakTitleColumn(streak, isDark, lang),
          ],
        ),
        _buildDetailsButton(context, isDark, primaryColor, lang),
      ],
    );
  }

  Widget _buildStreakTitleColumn(int streak, bool isDark, String lang) {
    final subtitle = streak > 0
        ? (lang == 'fr'
            ? 'Série consécutive : $streak jour${streak > 1 ? "s" : ""}'
            : 'سلسلة متتالية: $streak ${streak == 1 ? "يوم" : "أيام"}')
        : AppStrings.get('start_streak_today', lang);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppStrings.get('streak_title', lang), style: const TextStyle(fontFamily: 'Cairo', fontSize: 14.5, fontWeight: FontWeight.w800)),
        Text(subtitle, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600, color: isDark ? Colors.white70 : const Color(0xFF64748B))),
      ],
    );
  }

  Widget _buildDetailsButton(BuildContext context, bool isDark, Color primaryColor, String lang) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StreakDashboardScreen())),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: primaryColor.withValues(alpha: isDark ? 0.15 : 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: primaryColor.withValues(alpha: 0.2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppStrings.get('streak_details', lang), style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700, color: primaryColor)),
            const SizedBox(width: 4),
            Transform.scale(
              scaleX: Directionality.of(context) == TextDirection.rtl ? -1 : 1,
              child: Icon(Icons.arrow_forward_ios_rounded, size: 11, color: primaryColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusPillsRow(DayCompletion today, bool isDark, String lang) {
    return Row(
      children: [
        Expanded(child: _MiniStatusPill(label: AppStrings.get('badge_morning', lang), isDone: today.morning, isDark: isDark)),
        const SizedBox(width: 8),
        Expanded(child: _MiniStatusPill(label: AppStrings.get('badge_evening', lang), isDone: today.evening, isDark: isDark)),
        const SizedBox(width: 8),
        Expanded(child: _MiniStatusPill(label: '${AppStrings.get("badge_prayers", lang)} (${today.prayers.length}/5)', isDone: today.prayers.isNotEmpty, isDark: isDark)),
      ],
    );
  }
}

class _MiniStatusPill extends StatelessWidget {
  final String label;
  final bool isDone;
  final bool isDark;

  const _MiniStatusPill({required this.label, required this.isDone, required this.isDark});

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF10B981);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      decoration: BoxDecoration(
        color: isDone ? green.withValues(alpha: 0.14) : (isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF1F5F9)),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDone ? green.withValues(alpha: 0.35) : (isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.06))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(isDone ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 13, color: isDone ? green : (isDark ? Colors.white38 : Colors.black38)),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, fontWeight: isDone ? FontWeight.w800 : FontWeight.w600, color: isDone ? green : (isDark ? Colors.white70 : const Color(0xFF64748B))),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
