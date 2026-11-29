import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../providers/settings_provider.dart';
import '../providers/streak_provider.dart';
import '../widgets/glass_widgets.dart';
import 'streak/day_details_sheet.dart';
import 'streak/month_calendar_card.dart';
import 'streak/streak_kpi_and_hero.dart';
import 'streak/today_checklist_card.dart';

class StreakDashboardScreen extends StatefulWidget {
  const StreakDashboardScreen({super.key});

  @override
  State<StreakDashboardScreen> createState() => _StreakDashboardScreenState();
}

class _StreakDashboardScreenState extends State<StreakDashboardScreen> {
  late DateTime _selectedMonth;

  @override
  void initState() {
    super.initState();
    _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);
  }

  void _prevMonth() {
    setState(() => _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1, 1));
  }

  void _nextMonth() {
    final next = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 1);
    final currentMonthStart = DateTime(DateTime.now().year, DateTime.now().month, 1);
    if (!next.isAfter(currentMonthStart)) setState(() => _selectedMonth = next);
  }

  bool _isCurrentMonth(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;
    final secondaryColor = theme.colorScheme.secondary;
    final lang = Provider.of<SettingsProvider>(context).language;

    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: AppStrings.get('sijil_title', lang), showBackButton: true, scrollOffset: 50),
      body: Consumer<StreakProvider>(
        builder: (context, streakProvider, _) => _buildBodyList(
          context,
          theme,
          isDark,
          primaryColor,
          secondaryColor,
          lang,
          streakProvider,
        ),
      ),
    );
  }

  Widget _buildBodyList(
    BuildContext context,
    ThemeData theme,
    bool isDark,
    Color primaryColor,
    Color secondaryColor,
    String lang,
    StreakProvider streakProvider,
  ) {
    return ListView(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: MediaQuery.of(context).padding.top + kToolbarHeight + 16,
        bottom: 60,
      ),
      children: [
        StreakHeroBanner(isDark: isDark, primaryColor: primaryColor, secondaryColor: secondaryColor, lang: lang),
        const SizedBox(height: 24),
        StreakKpiRow(
          currentStreak: streakProvider.currentStreak,
          bestStreak: streakProvider.bestStreak,
          totalSessions: streakProvider.totalSessions,
          isDark: isDark,
          primaryColor: primaryColor,
          lang: lang,
        ),
        const SizedBox(height: 28),
        Text(AppStrings.get('sijil_today_adhkar', lang), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        TodayChecklistCard(
          todayData: streakProvider.todayData,
          isDark: isDark,
          primaryColor: primaryColor,
          secondaryColor: secondaryColor,
          lang: lang,
        ),
        const SizedBox(height: 28),
        _buildCalendarHeader(theme, isDark, primaryColor, lang),
        const SizedBox(height: 12),
        MonthCalendarCard(
          month: _selectedMonth,
          data: streakProvider.data,
          isDark: isDark,
          primaryColor: primaryColor,
          onDayTapped: (date, entry) => showStreakDayDetails(context, date, entry, lang),
        ),
        const SizedBox(height: 28),
        StreakWisdomCard(isDark: isDark, primaryColor: primaryColor, secondaryColor: secondaryColor, lang: lang),
      ],
    );
  }

  Widget _buildCalendarHeader(ThemeData theme, bool isDark, Color primaryColor, String lang) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(AppStrings.get('sijil_calendar', lang), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: primaryColor.withValues(alpha: isDark ? 0.12 : 0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: primaryColor.withValues(alpha: 0.2)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(icon: const Icon(Icons.chevron_right_rounded, size: 20), padding: EdgeInsets.zero, constraints: const BoxConstraints(), onPressed: _prevMonth),
              const SizedBox(width: 8),
              Text('${AppStrings.get('month_${_selectedMonth.month}', lang)} ${_selectedMonth.year}', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: primaryColor)),
              const SizedBox(width: 8),
              IconButton(icon: const Icon(Icons.chevron_left_rounded, size: 20), padding: EdgeInsets.zero, constraints: const BoxConstraints(), onPressed: _isCurrentMonth(_selectedMonth) ? null : _nextMonth),
            ],
          ),
        ),
      ],
    );
  }
}
