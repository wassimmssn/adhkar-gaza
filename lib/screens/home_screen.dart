import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../providers/adhkar_provider.dart';
import '../providers/settings_provider.dart';
import '../services/auth_service.dart';
import '../services/pwa_install_service.dart';
import '../services/url_param_stub.dart' if (dart.library.js_interop) '../services/url_param_web.dart';
import '../widgets/auth_dialog.dart';
import '../widgets/glass_widgets.dart';
import '../widgets/user_avatar.dart';
import 'adhkar_screen.dart';
import 'home/home_category_and_quick_mode.dart';
import 'home/home_header_and_banner.dart';
import 'home/home_install_ribbon.dart';
import 'home/home_painters.dart';
import 'home/home_streak_summary_card.dart';
import 'home/language_onboarding_dialog.dart';
import 'prayer_selection_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController = AnimationController(duration: const Duration(milliseconds: 1000), vsync: this)..forward();
  late final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0.0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (mounted) setState(() => _scrollOffset = _scrollController.offset);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _handleUrlParameters();
      _checkFirstLaunchLanguageSelection();
    });
  }

  void _handleUrlParameters() {
    final category = readInitialCategoryParam();
    if (category != 'morning' && category != 'evening') return;
    _navigateToAdhkar(context, category!);
    clearInitialUrlParams();
  }

  void _checkFirstLaunchLanguageSelection() {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    if (settings.hasCompletedOnboarding) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => LanguageOnboardingDialog(settingsProvider: settings),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = Provider.of<SettingsProvider>(context).language;
    final pwaService = Provider.of<PwaInstallService>(context);

    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(theme, lang),
      bottomNavigationBar: const FloatingGlassDock(activeIndex: 0),
      body: Stack(
        children: [
          _buildBackgroundPattern(theme),
          _buildMainColumn(context, theme, lang, pwaService),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(ThemeData theme, String lang) {
    return GlassAppBar(
      title: AppStrings.get('app_title', lang),
      scrollOffset: _scrollOffset,
      actions: [_buildAccountAction(theme)],
    );
  }

  Widget _buildAccountAction(ThemeData theme) {
    return Consumer<AuthService>(
      builder: (context, authService, _) {
        final isLoggedIn = authService.isLoggedIn;
        return Padding(
          padding: const EdgeInsetsDirectional.only(end: 12),
          child: InkWell(
            onTap: () => isLoggedIn ? showUserProfileSheet(context) : showGoogleSignInDialog(context),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.3), width: 1.5)),
              child: UserAvatar(size: 32, photoUrl: authService.effectivePhotoUrl, displayName: authService.currentUser?.displayName ?? '', isLoggedIn: isLoggedIn),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBackgroundPattern(ThemeData theme) {
    final alpha = theme.brightness == Brightness.light ? 0.025 : 0.012;
    return Positioned.fill(
      child: RepaintBoundary(
        child: CustomPaint(painter: IslamicPatternPainter(color: theme.colorScheme.primary.withValues(alpha: alpha))),
      ),
    );
  }

  Widget _buildMainColumn(BuildContext context, ThemeData theme, String lang, PwaInstallService pwaService) {
    return Column(
      children: [
        if (pwaService.shouldShowPrompt)
          HomeInstallRibbon(onTap: () => _handleInstall(context, pwaService), onDismiss: pwaService.dismissPrompt),
        Expanded(
          child: SingleChildScrollView(
            controller: _scrollController,
            padding: EdgeInsets.only(left: 24, right: 24, top: MediaQuery.of(context).padding.top + kToolbarHeight + 16, bottom: 110),
            child: _buildScrollChildren(context, theme, lang),
          ),
        ),
      ],
    );
  }

  Widget _buildScrollChildren(BuildContext context, ThemeData theme, String lang) {
    final isDark = theme.brightness == Brightness.dark;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _staggerScale(0.0, 0.4, 0.8, const HeaderHero()),
        const SizedBox(height: 16),
        _staggerFade(0.0, 0.4, GazaDedicationBanner(lang: lang, isDark: isDark, theme: theme)),
        const SizedBox(height: 20),
        _staggerSlide(0.2, 0.6, BasmalaGreeting(lang: lang, theme: theme)),
        const SizedBox(height: 28),
        _staggerSlide(0.35, 0.75, QuickModeToggleCard(theme: theme, lang: lang)),
        const SizedBox(height: 32),
        ..._buildCategoryCards(context, lang),
        const SizedBox(height: 24),
        const HomeStreakSummaryCard(),
      ],
    );
  }

  List<Widget> _buildCategoryCards(BuildContext context, String lang) {
    return [
      _staggerScale(0.5, 0.9, 0.9, HomeCategoryCard(title: AppStrings.get('morning_title', lang), subtitle: AppStrings.get('morning_subtitle', lang), icon: Icons.wb_sunny_rounded, gradientColors: const [Color(0xFFFCD34D), Color(0xFFF97316)], glowColor: const Color(0xFFF97316), onTap: () => _navigateToAdhkar(context, 'morning'))),
      const SizedBox(height: 20),
      _staggerScale(0.6, 0.95, 0.9, HomeCategoryCard(title: AppStrings.get('evening_title', lang), subtitle: AppStrings.get('evening_subtitle', lang), icon: Icons.nightlight_round, gradientColors: const [Color(0xFF818CF8), Color(0xFF6D28D9)], glowColor: const Color(0xFF6D28D9), onTap: () => _navigateToAdhkar(context, 'evening'))),
      const SizedBox(height: 20),
      _staggerScale(0.7, 1.0, 0.9, HomeCategoryCard(title: AppStrings.get('prayer_title', lang), subtitle: AppStrings.get('prayer_subtitle', lang), icon: Icons.mosque_rounded, gradientColors: const [Color(0xFF38BDF8), Color(0xFF1D4ED8)], glowColor: const Color(0xFF1D4ED8), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PrayerSelectionScreen())))),
    ];
  }

  Widget _staggerScale(double start, double end, double beginScale, Widget child) {
    final fade = CurvedAnimation(parent: _entranceController, curve: Interval(start, end, curve: Curves.easeOut));
    final scale = Tween<double>(begin: beginScale, end: 1.0).animate(CurvedAnimation(parent: _entranceController, curve: Interval(start, end, curve: Curves.easeOutBack)));
    return AnimatedBuilder(
      animation: _entranceController,
      builder: (context, c) => Opacity(opacity: fade.value, child: Transform.scale(scale: scale.value, child: c)),
      child: child,
    );
  }

  Widget _staggerFade(double start, double end, Widget child) {
    final fade = CurvedAnimation(parent: _entranceController, curve: Interval(start, end, curve: Curves.easeOut));
    return AnimatedBuilder(animation: _entranceController, builder: (context, c) => Opacity(opacity: fade.value, child: c), child: child);
  }

  Widget _staggerSlide(double start, double end, Widget child) {
    final fade = CurvedAnimation(parent: _entranceController, curve: Interval(start, end, curve: Curves.easeOut));
    final slide = Tween<double>(begin: 15.0, end: 0.0).animate(CurvedAnimation(parent: _entranceController, curve: Interval(start, end, curve: Curves.easeOut)));
    return AnimatedBuilder(
      animation: _entranceController,
      builder: (context, c) => Opacity(opacity: fade.value, child: Transform.translate(offset: Offset(0.0, slide.value), child: c)),
      child: child,
    );
  }

  void _navigateToAdhkar(BuildContext context, String category) {
    final lang = Provider.of<SettingsProvider>(context, listen: false).language;
    Provider.of<AdhkarProvider>(context, listen: false).loadAdhkar(category);
    final key = category == 'morning' ? 'morning_title' : (category == 'evening' ? 'evening_title' : 'prayer_title');
    Navigator.push(context, MaterialPageRoute(builder: (_) => AdhkarScreen(title: AppStrings.get(key, lang))));
  }

  Future<void> _handleInstall(BuildContext context, PwaInstallService pwa) async {
    if (pwa.isIos) {
      showManualInstallDialog(context, isIos: true);
      return;
    }
    final success = await pwa.promptInstall();
    if (!success && context.mounted) showManualInstallDialog(context, isIos: false);
  }
}
