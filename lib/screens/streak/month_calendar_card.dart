import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_strings.dart';
import '../../models/daily_tracker.dart';
import '../../providers/settings_provider.dart';
import '../../services/streak_service.dart';

class MonthCalendarCard extends StatelessWidget {
  final DateTime month;
  final Map<String, DayCompletion> data;
  final bool isDark;
  final Color primaryColor;
  final Function(DateTime, DayCompletion?) onDayTapped;

  const MonthCalendarCard({
    super.key,
    required this.month,
    required this.data,
    required this.isDark,
    required this.primaryColor,
    required this.onDayTapped,
  });

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<SettingsProvider>(context).language;
    final weekDays = List.generate(7, (i) => AppStrings.get('weekday_$i', lang));
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          _buildWeekdayRow(weekDays),
          const SizedBox(height: 12),
          _buildDaysGrid(),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: isDark ? const Color(0xFF1E293B).withValues(alpha: 0.6) : Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: primaryColor.withValues(alpha: isDark ? 0.2 : 0.12)),
      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.03), blurRadius: 14, offset: const Offset(0, 6))],
    );
  }

  Widget _buildWeekdayRow(List<String> weekDays) {
    final style = TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700, color: isDark ? Colors.white60 : const Color(0xFF64748B));
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: weekDays.map((d) => Expanded(child: Center(child: Text(d, style: style)))).toList(),
    );
  }

  Widget _buildDaysGrid() {
    final firstDay = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final startWeekday = firstDay.weekday % 7;
    final now = DateTime.now();
    final todayKey = StreakService.formatDateKey(now);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: startWeekday + daysInMonth,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1.0,
      ),
      itemBuilder: (context, index) => _buildCell(index, startWeekday, now, todayKey),
    );
  }

  Widget _buildCell(int index, int startWeekday, DateTime now, String todayKey) {
    if (index < startWeekday) return const SizedBox.shrink();
    final dayNum = index - startWeekday + 1;
    final cellDate = DateTime(month.year, month.month, dayNum);
    final cellKey = StreakService.formatDateKey(cellDate);
    final entry = data[cellKey];
    final isFuture = cellDate.isAfter(now);
    return _CalendarDayCell(
      dayNumber: dayNum,
      isToday: cellKey == todayKey,
      isFuture: isFuture,
      entry: entry,
      isDark: isDark,
      onTap: isFuture ? null : () => onDayTapped(cellDate, entry),
    );
  }
}

class _CalendarDayCell extends StatelessWidget {
  final int dayNumber;
  final bool isToday;
  final bool isFuture;
  final DayCompletion? entry;
  final bool isDark;
  final VoidCallback? onTap;

  const _CalendarDayCell({
    required this.dayNumber,
    required this.isToday,
    required this.isFuture,
    required this.entry,
    required this.isDark,
    this.onTap,
  });

  (Color, Color) _resolveColors(bool hasActivity, bool isPerfect) {
    if (isFuture) return (Colors.transparent, isDark ? Colors.white24 : Colors.black26);
    if (isPerfect) return (const Color(0xFF10B981), Colors.white);
    if (hasActivity) {
      return (
        const Color(0xFF10B981).withValues(alpha: isDark ? 0.35 : 0.2),
        isDark ? const Color(0xFF34D399) : const Color(0xFF047857),
      );
    }
    return (
      isDark ? Colors.white.withValues(alpha: 0.03) : const Color(0xFFF8FAFC),
      isDark ? Colors.white70 : const Color(0xFF475569),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasActivity = entry != null && entry!.hasAnyActivity;
    final isPerfect = entry != null && entry!.isPerfectDay;
    final (bgColor, textColor) = _resolveColors(hasActivity, isPerfect);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
          border: isToday ? Border.all(color: const Color(0xFFF59E0B), width: 2) : null,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$dayNumber',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, fontWeight: (hasActivity || isToday) ? FontWeight.w800 : FontWeight.w600, color: textColor),
              ),
              if (hasActivity && !isPerfect)
                Container(
                  margin: const EdgeInsets.only(top: 2),
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: textColor),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
