import 'package:flutter/material.dart';
import '../../l10n/app_strings.dart';
import '../../models/daily_tracker.dart';

class TodayChecklistCard extends StatelessWidget {
  final DayCompletion todayData;
  final bool isDark;
  final Color primaryColor;
  final Color secondaryColor;
  final String lang;

  const TodayChecklistCard({
    super.key,
    required this.todayData,
    required this.isDark,
    required this.primaryColor,
    required this.secondaryColor,
    required this.lang,
  });

  static const _prayerIds = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B).withValues(alpha: 0.6) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primaryColor.withValues(alpha: isDark ? 0.2 : 0.12)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.03), blurRadius: 14, offset: const Offset(0, 6))],
      ),
      child: Column(
        children: [
          _ChecklistItem(
            title: AppStrings.get('morning_title', lang),
            isDone: todayData.morning,
            icon: Icons.wb_sunny_rounded,
            color: const Color(0xFFF59E0B),
            isDark: isDark,
            lang: lang,
          ),
          const Divider(height: 20),
          _ChecklistItem(
            title: AppStrings.get('evening_title', lang),
            isDone: todayData.evening,
            icon: Icons.nightlight_round,
            color: const Color(0xFF8B5CF6),
            isDark: isDark,
            lang: lang,
          ),
          const Divider(height: 20),
          _buildPrayersSection(),
        ],
      ),
    );
  }

  Widget _buildPrayersSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildPrayersHeader(),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: _prayerIds
              .map((id) => _PrayerChip(
                    name: AppStrings.get('prayer_${id}_name', lang),
                    isDone: todayData.prayers.contains(id),
                    isDark: isDark,
                  ))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildPrayersHeader() {
    const green = Color(0xFF10B981);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(shape: BoxShape.circle, color: green.withValues(alpha: 0.15)),
              child: const Icon(Icons.mosque_rounded, color: green, size: 18),
            ),
            const SizedBox(width: 12),
            Text(AppStrings.get('sijil_after_prayers', lang), style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700)),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: green.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
          child: Text(
            AppStrings.get('sijil_prayers_ratio', lang, {'count': '${todayData.prayers.length}'}),
            style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w800, color: green),
          ),
        ),
      ],
    );
  }
}

class _ChecklistItem extends StatelessWidget {
  final String title;
  final bool isDone;
  final IconData icon;
  final Color color;
  final bool isDark;
  final String lang;

  const _ChecklistItem({
    required this.title,
    required this.isDone,
    required this.icon,
    required this.color,
    required this.isDark,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: 0.15)),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 12),
            Text(title, style: const TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700)),
          ],
        ),
        _buildStatusPill(),
      ],
    );
  }

  Widget _buildStatusPill() {
    const green = Color(0xFF10B981);
    final labelColor = isDone ? green : (isDark ? Colors.white60 : Colors.black54);
    final iconColor = isDone ? green : (isDark ? Colors.white38 : Colors.black38);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isDone ? green.withValues(alpha: 0.15) : (isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05)),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDone ? green.withValues(alpha: 0.3) : Colors.transparent),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isDone ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 14, color: iconColor),
          const SizedBox(width: 5),
          Text(
            isDone ? AppStrings.get('sijil_completed', lang) : AppStrings.get('sijil_pending', lang),
            style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, fontWeight: FontWeight.w700, color: labelColor),
          ),
        ],
      ),
    );
  }
}

class _PrayerChip extends StatelessWidget {
  final String name;
  final bool isDone;
  final bool isDark;

  const _PrayerChip({required this.name, required this.isDone, required this.isDark});

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF10B981);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDone ? green.withValues(alpha: 0.15) : (isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF1F5F9)),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isDone ? green.withValues(alpha: 0.4) : (isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.06))),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isDone) const Padding(padding: EdgeInsets.only(left: 4), child: Icon(Icons.check_rounded, size: 12, color: green)),
          Text(
            name,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 11.5,
              fontWeight: isDone ? FontWeight.w800 : FontWeight.w600,
              color: isDone ? green : (isDark ? Colors.white70 : const Color(0xFF64748B)),
            ),
          ),
        ],
      ),
    );
  }
}
