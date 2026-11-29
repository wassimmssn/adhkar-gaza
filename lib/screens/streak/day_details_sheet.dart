import 'package:flutter/material.dart';
import '../../l10n/app_strings.dart';
import '../../models/daily_tracker.dart';

void showStreakDayDetails(BuildContext context, DateTime date, DayCompletion? entry, String lang) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _StreakDayDetailsSheet(date: date, entry: entry, lang: lang),
  );
}

class _StreakDayDetailsSheet extends StatelessWidget {
  final DateTime date;
  final DayCompletion? entry;
  final String lang;

  const _StreakDayDetailsSheet({required this.date, required this.entry, required this.lang});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0F172A) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(color: primaryColor.withValues(alpha: 0.2)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: 16),
            if (entry == null || !entry!.hasAnyActivity) _buildEmpty(isDark) else _buildRows(entry!),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            AppStrings.get('sijil_day_details', lang, {
              'day': '${date.day}',
              'month': AppStrings.get('month_${date.month}', lang),
              'year': '${date.year}',
            }),
            style: const TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800),
          ),
        ),
        IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.pop(context)),
      ],
    );
  }

  Widget _buildEmpty(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Center(
        child: Text(
          AppStrings.get('sijil_no_activity', lang),
          style: TextStyle(fontFamily: 'Cairo', color: isDark ? Colors.white60 : Colors.black54),
        ),
      ),
    );
  }

  Widget _buildRows(DayCompletion day) {
    final prayerNames = day.prayers.map((p) => AppStrings.get('prayer_${p}_name', lang)).join(', ');
    return Column(
      children: [
        _DayDetailRow(
          title: AppStrings.get('morning_title', lang),
          isCompleted: day.morning,
          icon: Icons.wb_sunny_rounded,
          color: const Color(0xFFF59E0B),
        ),
        const SizedBox(height: 10),
        _DayDetailRow(
          title: AppStrings.get('evening_title', lang),
          isCompleted: day.evening,
          icon: Icons.nightlight_round,
          color: const Color(0xFF8B5CF6),
        ),
        const SizedBox(height: 10),
        _DayDetailRow(
          title: AppStrings.get('sijil_prayers_count', lang, {'count': '${day.prayers.length}'}),
          isCompleted: day.prayers.isNotEmpty,
          subtitle: day.prayers.isEmpty ? AppStrings.get('sijil_not_recorded', lang) : prayerNames,
          icon: Icons.mosque_rounded,
          color: const Color(0xFF10B981),
        ),
      ],
    );
  }
}

class _DayDetailRow extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool isCompleted;
  final IconData icon;
  final Color color;

  const _DayDetailRow({
    required this.title,
    this.subtitle,
    required this.isCompleted,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(child: _buildTextColumn(isDark)),
          Icon(isCompleted ? Icons.check_circle_rounded : Icons.cancel_outlined, color: isCompleted ? const Color(0xFF10B981) : Colors.grey, size: 20),
        ],
      ),
    );
  }

  Widget _buildTextColumn(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontFamily: 'Cairo', fontSize: 13.5, fontWeight: FontWeight.w700)),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(subtitle!, style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: isDark ? Colors.white60 : Colors.black54)),
        ],
      ],
    );
  }
}
