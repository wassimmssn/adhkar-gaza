import 'package:flutter/material.dart';
import '../../l10n/app_strings.dart';

class SettingsSectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final ThemeData theme;

  const SettingsSectionHeader({super.key, required this.icon, required this.title, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 10),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class SettingsSectionBlock extends StatelessWidget {
  final IconData icon;
  final String title;
  final ThemeData theme;
  final Widget child;

  const SettingsSectionBlock({super.key, required this.icon, required this.title, required this.theme, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [SettingsSectionHeader(icon: icon, title: title, theme: theme), const SizedBox(height: 12), child],
    );
  }
}

class SettingsGlassCard extends StatelessWidget {
  final ThemeData theme;
  final bool isDark;
  final Widget child;

  const SettingsGlassCard({super.key, required this.theme, required this.isDark, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : theme.colorScheme.primary.withValues(alpha: 0.06),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withValues(alpha: 0.2) : theme.colorScheme.primary.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class SettingsSwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const SettingsSwitchTile({
    super.key, required this.icon, required this.title, required this.subtitle, required this.value, required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: isDark ? 0.15 : 0.08),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: theme.colorScheme.primary, size: 22),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(subtitle, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Switch.adaptive(value: value, onChanged: onChanged),
      ],
    );
  }
}

class SlidingThemeSelector extends StatelessWidget {
  final ThemeMode currentMode;
  final ValueChanged<ThemeMode> onChanged;
  final ThemeData theme;
  final bool isDark;
  final String lang;

  const SlidingThemeSelector({
    super.key,
    required this.currentMode,
    required this.onChanged,
    required this.theme,
    required this.isDark,
    required this.lang,
  });

  static const _modes = [ThemeMode.system, ThemeMode.light, ThemeMode.dark];

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _modes.indexOf(currentMode);
    return LayoutBuilder(
      builder: (context, constraints) => _buildTrack(constraints.maxWidth / 3, selectedIndex),
    );
  }

  Widget _buildTrack(double segmentWidth, int selectedIndex) {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.05) : theme.colorScheme.primary.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              left: selectedIndex * segmentWidth + 4,
              top: 4,
              bottom: 4,
              width: segmentWidth - 8,
              child: Container(decoration: _pillDecoration()),
            ),
            Row(
              children: [
                _buildSegment(0, Icons.brightness_auto_outlined, AppStrings.get('theme_system', lang), segmentWidth),
                _buildSegment(1, Icons.wb_sunny_outlined, AppStrings.get('theme_light', lang), segmentWidth),
                _buildSegment(2, Icons.nightlight_outlined, AppStrings.get('theme_dark', lang), segmentWidth),
              ],
            ),
          ],
        ),
      ),
    );
  }

  BoxDecoration _pillDecoration() {
    return BoxDecoration(
      color: isDark ? theme.colorScheme.primary.withValues(alpha: 0.2) : Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: theme.colorScheme.primary.withValues(alpha: isDark ? 0.3 : 0.12), width: 1),
      boxShadow: [
        BoxShadow(
          color: theme.colorScheme.primary.withValues(alpha: isDark ? 0.15 : 0.08),
          blurRadius: 12,
          spreadRadius: isDark ? -2 : 0,
          offset: isDark ? Offset.zero : const Offset(0, 3),
        ),
      ],
    );
  }

  Widget _buildSegment(int index, IconData icon, String label, double width) {
    final isSelected = _modes[index] == currentMode;
    final color = isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant;
    return GestureDetector(
      onTap: () => onChanged(_modes[index]),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: width,
        height: 52,
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
              Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500, color: color)),
            ],
          ),
        ),
      ),
    );
  }
}

class SlidingLanguageSelector extends StatelessWidget {
  final String currentLanguage;
  final ValueChanged<String> onChanged;
  final ThemeData theme;
  final bool isDark;

  const SlidingLanguageSelector({
    super.key,
    required this.currentLanguage,
    required this.onChanged,
    required this.theme,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final isArabic = currentLanguage == 'ar';
    return LayoutBuilder(
      builder: (context, constraints) => _buildTrack(constraints.maxWidth / 2, isArabic),
    );
  }

  Widget _buildTrack(double halfWidth, bool isArabic) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.05) : theme.colorScheme.primary.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOutCubic,
              left: isArabic ? 4 : halfWidth + 2,
              top: 4,
              bottom: 4,
              width: halfWidth - 6,
              child: Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(13),
                  boxShadow: [BoxShadow(color: theme.colorScheme.primary.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 2))],
                ),
              ),
            ),
            Row(
              children: [
                _buildLangOption('العربية', 'ar', isArabic),
                _buildLangOption('Français', 'fr', !isArabic),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLangOption(String title, String code, bool selected) {
    final textColor = selected ? Colors.white : (isDark ? Colors.white70 : theme.colorScheme.onSurface);
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => onChanged(code),
        child: Center(
          child: Text(title, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.bold, color: textColor)),
        ),
      ),
    );
  }
}
