import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_strings.dart';
import '../../providers/settings_provider.dart';
import '../../screens/settings_screen.dart';
import '../../services/pwa_install_service.dart';
import 'share_glass_sheet.dart';

class FloatingGlassDock extends StatelessWidget {
  final int activeIndex;
  final Function(int)? onItemTapped;

  const FloatingGlassDock({super.key, this.activeIndex = 0, this.onItemTapped});

  void _shareApp(BuildContext context) {
    try {
      HapticFeedback.mediumImpact();
    } catch (_) {}
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ShareGlassSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pwa = Provider.of<PwaInstallService>(context);
    final lang = Provider.of<SettingsProvider>(context).language;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      margin: EdgeInsets.only(left: 24, right: 24, bottom: bottomPadding + 14),
      height: 64,
      decoration: _dockOuterDecoration(isDark),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: _buildDockBody(context, isDark, pwa, lang),
        ),
      ),
    );
  }

  BoxDecoration _dockOuterDecoration(bool isDark) {
    final accent = isDark ? const Color(0xFF2DD4BF) : const Color(0xFF115E54);
    return BoxDecoration(
      borderRadius: BorderRadius.circular(32),
      boxShadow: [
        BoxShadow(
          color: isDark ? const Color(0x40000000) : const Color(0x1F115E54),
          blurRadius: 24,
          spreadRadius: -2,
          offset: const Offset(0, 8),
        ),
        BoxShadow(
          color: accent.withValues(alpha: isDark ? 0.08 : 0.04),
          blurRadius: 16,
          spreadRadius: 1,
        ),
      ],
    );
  }

  Widget _buildDockBody(BuildContext context, bool isDark, PwaInstallService pwa, String lang) {
    final dockBg = isDark ? const Color(0xD9131B2E) : const Color(0xEEFFFFFF);
    final borderColor = isDark ? const Color(0x382DD4BF) : const Color(0x22115E54);
    return Container(
      decoration: BoxDecoration(
        color: dockBg,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: borderColor, width: 1.2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: _buildDockItems(context, isDark, pwa, lang),
      ),
    );
  }

  List<Widget> _buildDockItems(
      BuildContext context, bool isDark, PwaInstallService pwa, String lang) {
    return [
      _DockItem(
        icon: Icons.home_rounded,
        label: AppStrings.get('home', lang),
        isActive: activeIndex == 0,
        isDark: isDark,
        onTap: () => _goHome(context),
      ),
      _DockItem(
        icon: Icons.share_rounded,
        label: AppStrings.get('share', lang),
        isActive: activeIndex == 1,
        isDark: isDark,
        onTap: () => _shareApp(context),
      ),
      if (pwa.shouldShowPrompt) _buildInstallItem(isDark, pwa, lang),
      _DockItem(
        icon: Icons.settings_rounded,
        label: AppStrings.get('settings', lang),
        isActive: activeIndex == 3,
        isDark: isDark,
        onTap: () => _openSettings(context),
      ),
    ];
  }

  Widget _buildInstallItem(bool isDark, PwaInstallService pwa, String lang) {
    return _DockItem(
      icon: Icons.download_rounded,
      label: AppStrings.get('install', lang),
      isActive: false,
      isDark: isDark,
      badgeColor: isDark ? const Color(0xFFF59E0B) : const Color(0xFFD97706),
      onTap: () async {
        try {
          HapticFeedback.mediumImpact();
        } catch (_) {}
        await pwa.promptInstall();
      },
    );
  }

  void _goHome(BuildContext context) {
    onItemTapped?.call(0);
    if (ModalRoute.of(context)?.settings.name != '/') {
      Navigator.popUntil(context, (route) => route.isFirst);
    }
  }

  void _openSettings(BuildContext context) {
    try {
      HapticFeedback.lightImpact();
    } catch (_) {}
    Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
  }
}

class _DockItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final bool isDark;
  final Color? badgeColor;
  final VoidCallback onTap;

  const _DockItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.isDark,
    this.badgeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = isDark ? const Color(0xFF2DD4BF) : const Color(0xFF115E54);
    final inactiveColor = isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8);
    final itemColor = isActive ? activeColor : inactiveColor;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? activeColor.withValues(alpha: isDark ? 0.18 : 0.10) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildIconWithBadge(itemColor),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 10.5,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: itemColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconWithBadge(Color itemColor) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon, size: 22, color: itemColor),
        if (badgeColor != null)
          Positioned(
            top: -2,
            right: -4,
            child: Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(shape: BoxShape.circle, color: badgeColor),
            ),
          ),
      ],
    );
  }
}
