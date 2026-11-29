import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/adhkar_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/streak_provider.dart';
import '../../services/auth_service.dart';
import 'completion_content.dart';
import 'completion_painters.dart';

class CompletionView extends StatefulWidget {
  final AdhkarProvider provider;
  const CompletionView({super.key, required this.provider});

  @override
  State<CompletionView> createState() => _CompletionViewState();
}

class _CompletionViewState extends State<CompletionView> with TickerProviderStateMixin {
  late final AnimationController _mainController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))..forward();
  late final Animation<double> _fadeAnimation = CurvedAnimation(parent: _mainController, curve: Curves.easeOut);
  late final Animation<Offset> _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
      .animate(CurvedAnimation(parent: _mainController, curve: const Interval(0.2, 1.0, curve: Curves.easeOutCubic)));

  late final AnimationController _rubController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..forward();
  late final Animation<double> _rubRotation = Tween<double>(begin: -0.5, end: 0.0).animate(CurvedAnimation(parent: _rubController, curve: Curves.easeOutCubic));
  late final Animation<double> _rubScale = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _rubController, curve: const Interval(0.0, 0.7, curve: Curves.elasticOut)));

  late final AnimationController _confettiController = AnimationController(vsync: this, duration: const Duration(milliseconds: 2000));
  late final List<ConfettiParticle> _particles = _generateParticles();

  static List<ConfettiParticle> _generateParticles() {
    final rng = math.Random(42);
    const palette = [Color(0xFFD4AF37), Color(0xFFF59E0B), Color(0xFF2DD4BF), Color(0xFFFFD700)];
    return List.generate(
      20,
      (i) => ConfettiParticle(angle: rng.nextDouble() * 2 * math.pi, speed: 80 + rng.nextDouble() * 120, size: 3.0 + rng.nextDouble() * 4.0, color: palette[i % 4]),
    );
  }

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _confettiController.forward();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _recordAndSyncCompletion());
    try {
      HapticFeedback.heavyImpact();
    } catch (_) {}
  }

  Future<void> _recordAndSyncCompletion() async {
    if (!mounted) return;
    final streakProvider = Provider.of<StreakProvider>(context, listen: false);
    final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
    final authService = Provider.of<AuthService>(context, listen: false);
    await streakProvider.recordCompletion(widget.provider.currentCategory, dhikrsCount: widget.provider.totalCount);
    if (authService.isLoggedIn) {
      await authService.syncToCloud(settingsData: settingsProvider.toJson(), streakData: streakProvider.toJson());
    }
  }

  @override
  void dispose() {
    _mainController.dispose();
    _rubController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;
    final lang = Provider.of<SettingsProvider>(context).language;

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Stack(
        children: [
          _buildScrollBody(context, theme, isDark, primaryColor, lang),
          _buildConfettiLayer(context),
        ],
      ),
    );
  }

  Widget _buildScrollBody(BuildContext context, ThemeData theme, bool isDark, Color primaryColor, String lang) {
    final isAfterPrayer = widget.provider.currentCategory.startsWith('after_') || widget.provider.currentCategory == 'after_prayer';
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        children: [
          const SizedBox(height: 24),
          _buildAnimatedRubElHizb(primaryColor, isDark),
          const SizedBox(height: 32),
          SlideTransition(
            position: _slideAnimation,
            child: CompletionBodyContent(
              provider: widget.provider,
              isAfterPrayer: isAfterPrayer,
              lang: lang,
              theme: theme,
              isDark: isDark,
              primaryColor: primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedRubElHizb(Color primaryColor, bool isDark) {
    return AnimatedBuilder(
      animation: _rubController,
      builder: (context, child) => Transform.scale(
        scale: _rubScale.value,
        child: Transform.rotate(angle: _rubRotation.value * math.pi, child: child),
      ),
      child: SizedBox(
        width: 130,
        height: 130,
        child: CustomPaint(
          painter: RubElHizbPainter(color: primaryColor, glowColor: primaryColor.withValues(alpha: 0.3), isDark: isDark),
          child: Center(child: Icon(Icons.check_rounded, size: 44, color: primaryColor)),
        ),
      ),
    );
  }

  Widget _buildConfettiLayer(BuildContext context) {
    return AnimatedBuilder(
      animation: _confettiController,
      builder: (context, _) => IgnorePointer(
        child: CustomPaint(size: MediaQuery.of(context).size, painter: ConfettiPainter(particles: _particles, progress: _confettiController.value)),
      ),
    );
  }
}
