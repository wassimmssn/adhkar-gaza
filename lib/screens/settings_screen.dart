import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../providers/settings_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/glass_widgets.dart';
import 'settings/settings_account_section.dart';
import 'settings/settings_notifications_section.dart';
import 'settings/settings_preferences_section.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final isDark = theme.brightness == Brightness.dark;
    final lang = settingsProvider.language;

    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(
        title: AppStrings.get('settings_title', lang),
        scrollOffset: 50,
        showBackButton: false,
      ),
      bottomNavigationBar: const FloatingGlassDock(activeIndex: 3),
      body: ListView(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: MediaQuery.of(context).padding.top + kToolbarHeight + 16,
          bottom: 100,
        ),
        children: [
          SettingsAccountSection(lang: lang),
          const SizedBox(height: 28),
          SettingsPreferencesSections(
            theme: theme,
            isDark: isDark,
            lang: lang,
            currentThemeMode: themeProvider.themeMode,
            onThemeChanged: themeProvider.setThemeMode,
            settingsProvider: settingsProvider,
          ),
          const SizedBox(height: 28),
          SettingsNotificationsSection(lang: lang),
          const SizedBox(height: 40),
          Center(
            child: Text(
              AppStrings.get('version', lang),
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
