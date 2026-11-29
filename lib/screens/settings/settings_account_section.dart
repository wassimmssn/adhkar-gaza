import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_strings.dart';
import '../../providers/settings_provider.dart';
import '../../providers/streak_provider.dart';
import '../../services/auth_service.dart';
import '../../widgets/auth_dialog.dart';
import '../../widgets/avatar_picker_dialog.dart';
import '../../widgets/user_avatar.dart';
import 'settings_shared_widgets.dart';

class SettingsAccountSection extends StatelessWidget {
  final String lang;

  const SettingsAccountSection({super.key, required this.lang});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return SettingsSectionBlock(
      icon: Icons.account_circle_outlined,
      title: AppStrings.get('account_section', lang),
      theme: theme,
      child: Consumer<AuthService>(
        builder: (context, authService, _) => _buildAccountCard(context, theme, isDark, authService),
      ),
    );
  }

  Widget _buildAccountCard(
      BuildContext context, ThemeData theme, bool isDark, AuthService authService) {
    return SettingsGlassCard(
      theme: theme,
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildIdentityRow(context, theme, isDark, authService),
          const SizedBox(height: 16),
          const Divider(height: 1, thickness: 0.5),
          const SizedBox(height: 14),
          authService.isLoggedIn
              ? _buildConnectedActions(context, authService)
              : _buildSignInButton(context, theme),
        ],
      ),
    );
  }

  Widget _buildIdentityRow(
      BuildContext context, ThemeData theme, bool isDark, AuthService authService) {
    final user = authService.currentUser;
    final isLoggedIn = authService.isLoggedIn;
    return Row(
      children: [
        UserAvatar(
          size: 50,
          photoUrl: authService.effectivePhotoUrl,
          displayName: user?.displayName ?? (lang == 'ar' ? 'زائر' : 'Invité'),
          isLoggedIn: isLoggedIn,
          showEditBadge: true,
          onTap: () => showAvatarPickerDialog(context),
        ),
        const SizedBox(width: 14),
        Expanded(child: _buildIdentityTexts(context, theme, isDark, isLoggedIn, user)),
      ],
    );
  }

  Widget _buildIdentityTexts(
      BuildContext context, ThemeData theme, bool isDark, bool isLoggedIn, dynamic user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isLoggedIn ? user.displayName : AppStrings.get('account_guest_title', lang),
          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 2),
        Text(
          isLoggedIn ? user.email : AppStrings.get('account_guest_desc', lang),
          style: theme.textTheme.bodySmall?.copyWith(
            color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: () => showAvatarPickerDialog(context),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.palette_outlined, size: 13, color: theme.colorScheme.primary),
              const SizedBox(width: 4),
              Text(
                AppStrings.get('avatar_edit_button', lang),
                style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, fontWeight: FontWeight.w700, color: theme.colorScheme.primary),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSignInButton(BuildContext context, ThemeData theme) {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: theme.colorScheme.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        icon: const GoogleLogoWidget(size: 18),
        label: Text(
          AppStrings.get('btn_google_signin', lang),
          style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700, fontSize: 14),
        ),
        onPressed: () => showGoogleSignInDialog(context),
      ),
    );
  }

  Widget _buildConnectedActions(BuildContext context, AuthService authService) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TextButton.icon(
          onPressed: () => _syncNow(context, authService),
          icon: const Icon(Icons.cloud_upload_rounded, size: 18),
          label: Text(AppStrings.get('btn_sync_now', lang), style: const TextStyle(fontFamily: 'Cairo', fontSize: 13)),
        ),
        IconButton(
          icon: const Icon(Icons.manage_accounts_rounded),
          tooltip: AppStrings.get('profile_title', lang),
          onPressed: () => showUserProfileSheet(context),
        ),
      ],
    );
  }

  Future<void> _syncNow(BuildContext context, AuthService authService) async {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    final streak = Provider.of<StreakProvider>(context, listen: false);
    await authService.syncToCloud(settingsData: settings.toJson(), streakData: streak.toJson());
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppStrings.get('sync_success_toast', lang)), duration: const Duration(seconds: 2)),
    );
  }
}
