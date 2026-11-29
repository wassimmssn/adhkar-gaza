import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../providers/settings_provider.dart';
import '../providers/streak_provider.dart';
import '../services/auth_service.dart';
import 'auth/avatar_picker_tabs.dart';
import 'user_avatar.dart';

Future<void> showAvatarPickerDialog(BuildContext context) async {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final lang = Provider.of<SettingsProvider>(context, listen: false).language;

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _AvatarPickerSheet(isDark: isDark, isAr: lang == 'ar', lang: lang),
  );
}

class _AvatarPickerSheet extends StatefulWidget {
  final bool isDark;
  final bool isAr;
  final String lang;

  const _AvatarPickerSheet({required this.isDark, required this.isAr, required this.lang});

  @override
  State<_AvatarPickerSheet> createState() => _AvatarPickerSheetState();
}

class _AvatarPickerSheetState extends State<_AvatarPickerSheet>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(length: 3, vsync: this);
  final TextEditingController _urlController = TextEditingController();

  @override
  void dispose() {
    _tabController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _applyAvatar(String avatarId) async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
    final streakProvider = Provider.of<StreakProvider>(context, listen: false);
    await authService.updateAvatar(avatarId);

    if (authService.isLoggedIn) {
      await authService.syncToCloud(
        settingsData: settingsProvider.toJson(),
        streakData: streakProvider.toJson(),
      );
    }
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppStrings.get('avatar_updated_toast', widget.lang)),
        backgroundColor: const Color(0xFF0F9D58),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final authService = Provider.of<AuthService>(context);
    final displayName = authService.currentUser?.displayName ?? (widget.isAr ? 'زائر' : 'Invité');

    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.82),
      margin: const EdgeInsets.all(12),
      decoration: _sheetDecoration(primaryColor),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHandle(),
          _buildHeader(theme, authService, displayName),
          const SizedBox(height: 16),
          _buildTabBar(primaryColor),
          _buildTabViews(authService, displayName),
        ],
      ),
    );
  }

  BoxDecoration _sheetDecoration(Color primaryColor) {
    return BoxDecoration(
      color: widget.isDark ? const Color(0xFF131B2E) : Colors.white,
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: primaryColor.withValues(alpha: widget.isDark ? 0.35 : 0.2), width: 1.5),
      boxShadow: [
        BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 32, offset: const Offset(0, -4)),
      ],
    );
  }

  Widget _buildHandle() {
    return Column(
      children: [
        const SizedBox(height: 12),
        Container(
          width: 44,
          height: 5,
          decoration: BoxDecoration(
            color: widget.isDark ? Colors.white24 : const Color(0xFFCBD5E1),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(height: 14),
      ],
    );
  }

  Widget _buildHeader(ThemeData theme, AuthService authService, String displayName) {
    final font = widget.isAr ? 'Cairo' : 'Roboto';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          UserAvatar(
            size: 54,
            photoUrl: authService.effectivePhotoUrl,
            displayName: displayName,
            isLoggedIn: authService.isLoggedIn,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.get('avatar_picker_title', widget.lang),
                  style: theme.textTheme.titleMedium?.copyWith(fontFamily: font, fontWeight: FontWeight.w800, fontSize: 17),
                ),
                const SizedBox(height: 2),
                Text(
                  AppStrings.get('avatar_picker_subtitle', widget.lang),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontFamily: font,
                    fontSize: 11.5,
                    color: widget.isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar(Color primaryColor) {
    return TabBar(
      controller: _tabController,
      labelColor: primaryColor,
      unselectedLabelColor: widget.isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
      indicatorColor: primaryColor,
      indicatorWeight: 3,
      labelStyle: TextStyle(fontFamily: widget.isAr ? 'Cairo' : 'Roboto', fontWeight: FontWeight.w700, fontSize: 13),
      tabs: [
        Tab(text: AppStrings.get('avatar_tab_gallery', widget.lang)),
        Tab(text: AppStrings.get('avatar_tab_initials', widget.lang)),
        Tab(text: AppStrings.get('avatar_tab_url', widget.lang)),
      ],
    );
  }

  Widget _buildTabViews(AuthService authService, String displayName) {
    return Expanded(
      child: TabBarView(
        controller: _tabController,
        children: [
          AvatarGalleryTab(isAr: widget.isAr, onSelect: _applyAvatar),
          AvatarInitialsTab(
            isAr: widget.isAr,
            isDark: widget.isDark,
            displayName: displayName,
            onSelect: _applyAvatar,
          ),
          AvatarUrlTab(
            isAr: widget.isAr,
            lang: widget.lang,
            urlController: _urlController,
            authService: authService,
            onSelect: _applyAvatar,
          ),
        ],
      ),
    );
  }
}
