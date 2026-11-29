import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_strings.dart';
import '../../providers/adhkar_provider.dart';
import '../../providers/streak_provider.dart';
import 'completion_painters.dart';

class CompletionBodyContent extends StatelessWidget {
  final AdhkarProvider provider;
  final bool isAfterPrayer;
  final String lang;
  final ThemeData theme;
  final bool isDark;
  final Color primaryColor;

  const CompletionBodyContent({
    super.key,
    required this.provider,
    required this.isAfterPrayer,
    required this.lang,
    required this.theme,
    required this.isDark,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildTitle(),
        const SizedBox(height: 12),
        _buildSubtitlePill(),
        CompletionStreakBadge(lang: lang, isDark: isDark),
        const SizedBox(height: 36),
        CompletionQuoteCard(
          isAfterPrayer: isAfterPrayer,
          lang: lang,
          theme: theme,
          isDark: isDark,
          primaryColor: primaryColor,
        ),
        const SizedBox(height: 40),
        _buildActionRow(context),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildTitle() {
    return ShaderMask(
      shaderCallback: (bounds) => LinearGradient(
        colors: [primaryColor, primaryColor.withValues(alpha: 0.6)],
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
      ).createShader(bounds),
      child: Text(
        isAfterPrayer ? AppStrings.get('completion_prayer_title', lang) : AppStrings.get('completed_title', lang),
        style: theme.textTheme.displayLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 34),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildSubtitlePill() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: primaryColor.withValues(alpha: isDark ? 0.12 : 0.06),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: primaryColor.withValues(alpha: 0.15), width: 1),
      ),
      child: Text(
        isAfterPrayer ? AppStrings.get('completion_prayer_subtitle', lang) : AppStrings.get('completion_general_subtitle', lang),
        style: theme.textTheme.titleMedium?.copyWith(color: primaryColor, fontWeight: FontWeight.w700),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildActionRow(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: CompletionActionButton(
            icon: Icons.home_rounded,
            label: AppStrings.get('back_home', lang),
            isPrimary: false,
            primaryColor: primaryColor,
            isDark: isDark,
            scaffoldColor: theme.scaffoldBackgroundColor,
            onTap: () => Navigator.of(context).popUntil((route) => route.isFirst),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: CompletionActionButton(
            icon: Icons.refresh_rounded,
            label: AppStrings.get('repeat', lang),
            isPrimary: true,
            primaryColor: primaryColor,
            isDark: isDark,
            scaffoldColor: theme.scaffoldBackgroundColor,
            onTap: provider.reset,
          ),
        ),
      ],
    );
  }
}

class CompletionStreakBadge extends StatelessWidget {
  final String lang;
  final bool isDark;

  const CompletionStreakBadge({super.key, required this.lang, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final streak = Provider.of<StreakProvider>(context).currentStreak;
    if (streak <= 0) return const SizedBox.shrink();
    final label = lang == 'fr' && streak == 1 ? 'jour consécutif' : AppStrings.get('streak_active_days', lang);
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.85, end: 1.0),
        duration: const Duration(milliseconds: 700),
        curve: Curves.elasticOut,
        builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
        child: _buildBadgeContainer(streak, label),
      ),
    );
  }

  Widget _buildBadgeContainer(int streak, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [
          const Color(0xFFF59E0B).withValues(alpha: isDark ? 0.22 : 0.14),
          const Color(0xFFEA580C).withValues(alpha: isDark ? 0.14 : 0.08),
        ]),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.4), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.local_fire_department_rounded, color: Color(0xFFF59E0B), size: 20),
          const SizedBox(width: 6),
          Text(
            '$streak $label',
            style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w800, color: isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309)),
          ),
        ],
      ),
    );
  }
}

class CompletionQuoteCard extends StatelessWidget {
  final bool isAfterPrayer;
  final String lang;
  final ThemeData theme;
  final bool isDark;
  final Color primaryColor;

  const CompletionQuoteCard({
    super.key,
    required this.isAfterPrayer,
    required this.lang,
    required this.theme,
    required this.isDark,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    final attribution = AppStrings.get(isAfterPrayer ? 'completion_hadith_title' : 'completion_quote_title', lang);
    final quote = AppStrings.get(isAfterPrayer ? 'completion_hadith_text' : 'completion_quote_text', lang);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        _buildQuoteBody(attribution, quote),
        Positioned(top: -18, left: 24, child: QuoteBadge(character: '\u201C', primaryColor: primaryColor, scaffoldColor: theme.scaffoldBackgroundColor)),
        Positioned(bottom: -18, right: 24, child: QuoteBadge(character: '\u201D', primaryColor: primaryColor, scaffoldColor: theme.scaffoldBackgroundColor)),
      ],
    );
  }

  Widget _buildQuoteBody(String attribution, String quote) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryColor.withValues(alpha: isDark ? 0.1 : 0.04), primaryColor.withValues(alpha: isDark ? 0.03 : 0.01)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: primaryColor.withValues(alpha: isDark ? 0.2 : 0.1), width: 1),
        boxShadow: [BoxShadow(color: isDark ? Colors.black.withValues(alpha: 0.2) : primaryColor.withValues(alpha: 0.04), blurRadius: 24, offset: const Offset(0, 8))],
      ),
      child: Column(
        children: [
          _buildAttributionRow(attribution),
          const SizedBox(height: 18),
          Text(
            quote,
            style: TextStyle(fontFamily: 'Amiri', fontSize: 21, fontWeight: FontWeight.w600, height: 1.9, color: theme.colorScheme.onSurface.withValues(alpha: 0.88)),
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
          ),
        ],
      ),
    );
  }

  Widget _buildAttributionRow(String attribution) {
    final line = Container(height: 1, width: 32, color: primaryColor.withValues(alpha: 0.25));
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        line,
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            attribution,
            style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, fontWeight: FontWeight.bold, color: primaryColor),
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
          ),
        ),
        const SizedBox(width: 10),
        line,
      ],
    );
  }
}
