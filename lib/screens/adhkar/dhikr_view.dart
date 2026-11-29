import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/dhikr.dart';
import '../../providers/adhkar_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/audio_service.dart';
import 'dhikr_progress_header.dart';
import 'dhikr_support_widgets.dart';
import 'tasbih_button.dart';

class DhikrView extends StatefulWidget {
  final AdhkarProvider provider;

  const DhikrView({super.key, required this.provider});

  @override
  State<DhikrView> createState() => _DhikrViewState();
}

class _DhikrViewState extends State<DhikrView> with TickerProviderStateMixin {
  final List<RippleEntry> _ripples = [];

  void _onCounterTap(AdhkarProvider provider, [Offset? tapPosition]) {
    final wasLastTap = provider.remainingCount == 1;
    if (wasLastTap) {
      try {
        Provider.of<AudioService>(context, listen: false).stop();
      } catch (_) {}
    }
    if (!provider.decrementCounter()) return;
    try {
      wasLastTap ? HapticFeedback.heavyImpact() : HapticFeedback.lightImpact();
    } catch (_) {}
    if (tapPosition != null && mounted) _spawnRipple(tapPosition);
  }

  void _spawnRipple(Offset center) {
    final controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    final entry = RippleEntry(
      center: center,
      controller: controller,
      animation: CurvedAnimation(parent: controller, curve: Curves.easeOut),
    );
    setState(() => _ripples.add(entry));
    controller.forward().then((_) {
      if (mounted) setState(() => _ripples.remove(entry));
      controller.dispose();
    });
  }

  @override
  void dispose() {
    for (final ripple in _ripples) {
      ripple.controller.dispose();
    }
    _ripples.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = widget.provider;
    final dhikr = provider.currentDhikr;
    if (dhikr == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final settings = Provider.of<SettingsProvider>(context);
    final audioService = Provider.of<AudioService>(context);
    final content = _buildMainColumn(context, provider, dhikr, settings, audioService, theme, isDark);

    if (!settings.tapToConfirm) return content;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapUp: (details) => _onCounterTap(provider, details.localPosition),
      child: Stack(children: [content, ..._buildRippleOverlays(theme)]),
    );
  }

  Widget _buildMainColumn(
    BuildContext context,
    AdhkarProvider provider,
    Dhikr dhikr,
    SettingsProvider settings,
    AudioService audioService,
    ThemeData theme,
    bool isDark,
  ) {
    return Column(
      children: [
        SizedBox(height: MediaQuery.of(context).padding.top + kToolbarHeight - 24),
        DhikrProgressHeader(
          currentIndex: provider.currentIndex,
          totalCount: provider.totalCount,
          requiredRepeatCount: dhikr.count,
          language: settings.language,
          theme: theme,
          isDark: isDark,
        ),
        _buildScrollableCard(provider, dhikr, settings, audioService, theme, isDark),
        if (!settings.tapToConfirm)
          TasbihButton(
            remainingCount: provider.remainingCount,
            theme: theme,
            onTap: () => _onCounterTap(provider),
          ),
      ],
    );
  }

  Widget _buildScrollableCard(
    AdhkarProvider provider,
    Dhikr dhikr,
    SettingsProvider settings,
    AudioService audioService,
    ThemeData theme,
    bool isDark,
  ) {
    return Expanded(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (child, anim) => FadeTransition(opacity: anim, child: child),
        child: SingleChildScrollView(
          key: ValueKey<int>(provider.currentIndex),
          padding: const EdgeInsets.only(left: 24, right: 24, bottom: 32),
          child: _buildDhikrContent(provider, dhikr, settings, audioService, theme, isDark),
        ),
      ),
    );
  }

  Widget _buildDhikrContent(
    AdhkarProvider provider,
    Dhikr dhikr,
    SettingsProvider settings,
    AudioService audioService,
    ThemeData theme,
    bool isDark,
  ) {
    return Column(
      children: [
        if (dhikr.reference.isNotEmpty) _buildReference(dhikr.reference, theme, isDark),
        if (dhikr.bienfaits.isNotEmpty) ...[
          const SizedBox(height: 8),
          BienfaitBox(text: dhikr.bienfaits, theme: theme, isDark: isDark),
        ],
        const SizedBox(height: 12),
        _buildArabicTextCard(dhikr.text, theme, isDark),
        const SizedBox(height: 14),
        if (settings.showAudio)
          AudioRecitationPill(dhikr: dhikr, audioService: audioService, theme: theme, isDark: isDark),
        if (settings.showPhonetic && dhikr.phonetic.isNotEmpty) ...[
          const SizedBox(height: 12),
          LanguageBox(
            icon: Icons.record_voice_over_rounded,
            title: settings.isFrench ? 'Transcription phonétique' : 'النطق الصوتي (Phonétique)',
            content: dhikr.phonetic,
            theme: theme,
            isDark: isDark,
            isLtr: true,
          ),
        ],
        const SizedBox(height: 16),
        if (settings.tapToConfirm) ...[
          const SizedBox(height: 12),
          FullscreenCounterBadge(remainingCount: provider.remainingCount, theme: theme, isDark: isDark),
          const SizedBox(height: 24),
        ],
      ],
    );
  }

  Widget _buildReference(String reference, ThemeData theme, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        reference,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF5A6B6B),
          fontStyle: FontStyle.italic,
          fontSize: 14,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildArabicTextCard(String text, ThemeData theme, bool isDark) {
    final ornamentColor = theme.colorScheme.primary.withValues(alpha: isDark ? 0.15 : 0.1);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: _arabicCardDecoration(theme, isDark),
      child: Column(
        children: [
          IslamicOrnament(color: ornamentColor),
          const SizedBox(height: 16),
          Text(
            text,
            style: TextStyle(fontFamily: 'Amiri', fontSize: 28, fontWeight: FontWeight.w700, height: 2.2, color: theme.colorScheme.onSurface),
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(height: 16),
          IslamicOrnament(color: ornamentColor),
        ],
      ),
    );
  }

  BoxDecoration _arabicCardDecoration(ThemeData theme, bool isDark) {
    return BoxDecoration(
      color: isDark ? Colors.white.withValues(alpha: 0.03) : Colors.white,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: theme.colorScheme.primary.withValues(alpha: isDark ? 0.1 : 0.08), width: 1),
      boxShadow: [
        BoxShadow(
          color: isDark ? Colors.black.withValues(alpha: 0.2) : theme.colorScheme.primary.withValues(alpha: 0.04),
          blurRadius: 20,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  List<Widget> _buildRippleOverlays(ThemeData theme) {
    return _ripples.map((ripple) {
      return AnimatedBuilder(
        animation: ripple.animation,
        builder: (context, _) {
          final maxRadius = MediaQuery.of(context).size.longestSide * 1.2;
          return Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: RipplePainter(
                  center: ripple.center,
                  radius: maxRadius * ripple.animation.value,
                  color: theme.colorScheme.primary.withValues(alpha: (1.0 - ripple.animation.value) * 0.18),
                ),
              ),
            ),
          );
        },
      );
    }).toList();
  }
}
