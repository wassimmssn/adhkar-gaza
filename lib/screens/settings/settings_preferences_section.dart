import 'package:flutter/material.dart';
import '../../l10n/app_strings.dart';
import '../../providers/settings_provider.dart';
import 'settings_shared_widgets.dart';

class SettingsPreferencesSections extends StatelessWidget {
  final ThemeData theme;
  final bool isDark;
  final String lang;
  final ThemeMode currentThemeMode;
  final ValueChanged<ThemeMode> onThemeChanged;
  final SettingsProvider settingsProvider;

  const SettingsPreferencesSections({
    super.key,
    required this.theme,
    required this.isDark,
    required this.lang,
    required this.currentThemeMode,
    required this.onThemeChanged,
    required this.settingsProvider,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildAppearanceSection(),
        const SizedBox(height: 28),
        _buildInteractionSection(),
        const SizedBox(height: 28),
        _buildLanguageSection(),
      ],
    );
  }

  Widget _buildAppearanceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsSectionHeader(
          icon: Icons.palette_outlined,
          title: AppStrings.get('appearance', lang),
          theme: theme,
        ),
        const SizedBox(height: 12),
        SettingsGlassCard(
          theme: theme,
          isDark: isDark,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  AppStrings.get('theme_mode', lang),
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              SlidingThemeSelector(
                currentMode: currentThemeMode,
                onChanged: onThemeChanged,
                theme: theme,
                isDark: isDark,
                lang: lang,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInteractionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsSectionHeader(
          icon: Icons.touch_app_outlined,
          title: AppStrings.get('interaction', lang),
          theme: theme,
        ),
        const SizedBox(height: 12),
        SettingsGlassCard(
          theme: theme,
          isDark: isDark,
          child: SettingsSwitchTile(
            icon: Icons.touch_app_rounded,
            title: AppStrings.get('tap_confirm', lang),
            subtitle: AppStrings.get('tap_confirm_desc', lang),
            value: settingsProvider.tapToConfirm,
            onChanged: settingsProvider.setTapToConfirm,
          ),
        ),
      ],
    );
  }

  Widget _buildLanguageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsSectionHeader(
          icon: Icons.translate_rounded,
          title: AppStrings.get('language_section', lang),
          theme: theme,
        ),
        const SizedBox(height: 12),
        SettingsGlassCard(
          theme: theme,
          isDark: isDark,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  AppStrings.get('app_language', lang),
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              SlidingLanguageSelector(
                currentLanguage: settingsProvider.language,
                onChanged: settingsProvider.setLanguage,
                theme: theme,
                isDark: isDark,
              ),
              const SizedBox(height: 16),
              const Divider(height: 1, thickness: 0.5),
              const SizedBox(height: 16),
              SettingsSwitchTile(
                icon: Icons.record_voice_over_rounded,
                title: AppStrings.get('phonetic_toggle', lang),
                subtitle: AppStrings.get('phonetic_desc', lang),
                value: settingsProvider.showPhonetic,
                onChanged: settingsProvider.setShowPhonetic,
              ),
              const SizedBox(height: 14),
              const Divider(height: 1, thickness: 0.5),
              const SizedBox(height: 14),
              SettingsSwitchTile(
                icon: Icons.volume_up_rounded,
                title: AppStrings.get('audio_toggle', lang),
                subtitle: AppStrings.get('audio_desc', lang),
                value: settingsProvider.showAudio,
                onChanged: settingsProvider.setShowAudio,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
