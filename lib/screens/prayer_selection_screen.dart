import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../providers/adhkar_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/glass_widgets.dart';
import 'adhkar_screen.dart';
import 'prayers/prayer_card.dart';
import 'prayers/prayer_info_model.dart';

class PrayerSelectionScreen extends StatefulWidget {
  const PrayerSelectionScreen({super.key});

  @override
  State<PrayerSelectionScreen> createState() => _PrayerSelectionScreenState();
}

class _PrayerSelectionScreenState extends State<PrayerSelectionScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    duration: const Duration(milliseconds: 1200),
    vsync: this,
  )..forward();
  late final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0.0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (mounted) setState(() => _scrollOffset = _scrollController.offset);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onPrayerTap(BuildContext context, PrayerInfo prayer) {
    try {
      HapticFeedback.mediumImpact();
    } catch (_) {}
    Provider.of<AdhkarProvider>(context, listen: false).loadAdhkar('after_${prayer.id}');
    final lang = Provider.of<SettingsProvider>(context, listen: false).language;
    final title = AppStrings.get('adhkar_after_prayer_title', lang, {'prayer': prayer.getName(lang)});
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, _, _) => AdhkarScreen(title: title),
        transitionsBuilder: (_, anim, _, child) => _buildRouteTransition(anim, child),
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  Widget _buildRouteTransition(Animation<double> animation, Widget child) {
    final slide = Tween<Offset>(begin: const Offset(0.0, 0.05), end: Offset.zero)
        .animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
    return FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: SlideTransition(position: slide, child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lang = Provider.of<SettingsProvider>(context).language;

    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: AppStrings.get('choose_prayer', lang), scrollOffset: _scrollOffset),
      bottomNavigationBar: const FloatingGlassDock(activeIndex: 0),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? const [Color(0xFF090D16), Color(0xFF0F1729), Color(0xFF090D16)]
                : const [Color(0xFFFAF8F5), Color(0xFFF0EBE4), Color(0xFFFAF8F5)],
          ),
        ),
        child: _buildList(context, isDark, lang),
      ),
    );
  }

  Widget _buildList(BuildContext context, bool isDark, String lang) {
    return ListView(
      controller: _scrollController,
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: MediaQuery.of(context).padding.top + kToolbarHeight + 16,
        bottom: 100,
      ),
      children: [
        _buildAnimatedHeader(context, isDark, lang),
        ...kDailyPrayers.asMap().entries.map(
              (entry) => _buildAnimatedCard(context, entry.key, entry.value, isDark, lang),
            ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildAnimatedHeader(BuildContext context, bool isDark, String lang) {
    final fade = CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.3, curve: Curves.easeOut));
    final slide = Tween<Offset>(begin: const Offset(0, -0.15), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.35, curve: Curves.easeOutCubic)));
    return SlideTransition(
      position: slide,
      child: FadeTransition(
        opacity: fade,
        child: Column(
          children: [
            Icon(Icons.mosque_rounded, size: 48, color: isDark ? const Color(0xFF2DD4BF) : const Color(0xFF115E54)),
            const SizedBox(height: 10),
            Text(
              AppStrings.get('prayer_title', lang),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.3),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              AppStrings.get('choose_prayer_desc', lang),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF5A6B6B)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedCard(
      BuildContext context, int index, PrayerInfo prayer, bool isDark, String lang) {
    final start = 0.15 + (index * 0.10);
    final end = (start + 0.35).clamp(0.0, 1.0);
    final fade = CurvedAnimation(parent: _controller, curve: Interval(start, end, curve: Curves.easeOut));
    final slide = Tween<Offset>(begin: const Offset(0, 0.25), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: Interval(start, end, curve: Curves.easeOutCubic)));

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => Opacity(opacity: fade.value, child: SlideTransition(position: slide, child: child)),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: PrayerCard(prayer: prayer, isDark: isDark, lang: lang, onTap: () => _onPrayerTap(context, prayer)),
      ),
    );
  }
}
