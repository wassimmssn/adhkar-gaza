import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_strings.dart';
import '../../models/user_profile.dart';
import '../../providers/settings_provider.dart';
import '../../providers/streak_provider.dart';
import '../../services/auth_service.dart';
import '../avatar_picker_dialog.dart';
import '../glass/share_glass_sheet.dart';
import '../user_avatar.dart';
import 'google_logo_widget.dart';

class UserProfileSheet extends StatelessWidget {
  final BuildContext parentContext;
  final UserProfile user;

  const UserProfileSheet({super.key, required this.parentContext, required this.user});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;
    final lang = Provider.of<SettingsProvider>(context, listen: false).language;
    final authService = Provider.of<AuthService>(context, listen: false);

    return GlassSheetFrame(
      children: [
        _buildAvatarStack(context, isDark, authService),
        const SizedBox(height: 10),
        _buildEditPill(context, isDark, primaryColor, lang),
        const SizedBox(height: 12),
        _buildUserIdentity(theme, isDark),
        const SizedBox(height: 18),
        const Divider(height: 1, thickness: 0.5),
        const SizedBox(height: 16),
        _buildSyncRow(context, theme, authService, lang),
        const SizedBox(height: 16),
        _buildSignOutButton(context, authService, lang),
      ],
    );
  }

  Widget _buildAvatarStack(BuildContext context, bool isDark, AuthService authService) {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        UserAvatar(
          size: 76,
          photoUrl: authService.effectivePhotoUrl,
          displayName: user.displayName,
          isLoggedIn: true,
          showEditBadge: false,
          onTap: () => _openAvatarPicker(context),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 4, offset: const Offset(0, 1))],
            ),
            child: const GoogleLogoWidget(size: 18),
          ),
        ),
      ],
    );
  }

  Widget _buildEditPill(BuildContext context, bool isDark, Color primaryColor, String lang) {
    return InkWell(
      onTap: () => _openAvatarPicker(context),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        decoration: BoxDecoration(
          color: primaryColor.withValues(alpha: isDark ? 0.2 : 0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.palette_outlined, size: 14, color: primaryColor),
            const SizedBox(width: 6),
            Text(
              AppStrings.get('avatar_edit_button', lang),
              style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700, color: primaryColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserIdentity(ThemeData theme, bool isDark) {
    return Column(
      children: [
        Text(user.displayName, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, fontSize: 18)),
        const SizedBox(height: 2),
        Text(
          user.email,
          style: theme.textTheme.bodySmall?.copyWith(color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
        ),
      ],
    );
  }

  Widget _buildSyncRow(BuildContext context, ThemeData theme, AuthService authService, String lang) {
    final timeLabel = authService.lastSyncTime != null ? AppStrings.get('sync_just_now', lang) : 'OK';
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            const Icon(Icons.cloud_done_rounded, color: Color(0xFF10B981), size: 20),
            const SizedBox(width: 8),
            Text(
              AppStrings.get('sync_status_synced', lang, {'time': timeLabel}),
              style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600, color: const Color(0xFF10B981)),
            ),
          ],
        ),
        TextButton.icon(
          onPressed: () => _handleManualSync(authService, lang),
          icon: const Icon(Icons.sync_rounded, size: 16),
          label: Text(AppStrings.get('btn_sync_now', lang), style: const TextStyle(fontFamily: 'Cairo', fontSize: 12)),
        ),
      ],
    );
  }

  Widget _buildSignOutButton(BuildContext context, AuthService authService, String lang) {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFFEF4444),
          side: const BorderSide(color: Color(0xFFEF4444), width: 1),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        icon: const Icon(Icons.logout_rounded, size: 18),
        label: Text(AppStrings.get('btn_signout', lang), style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
        onPressed: () => _handleSignOut(context, authService, lang),
      ),
    );
  }

  void _openAvatarPicker(BuildContext sheetCtx) {
    Navigator.of(sheetCtx).pop();
    showAvatarPickerDialog(parentContext);
  }

  Future<void> _handleManualSync(AuthService authService, String lang) async {
    final settings = Provider.of<SettingsProvider>(parentContext, listen: false);
    final streak = Provider.of<StreakProvider>(parentContext, listen: false);
    await authService.syncToCloud(settingsData: settings.toJson(), streakData: streak.toJson());
    if (!parentContext.mounted) return;
    ScaffoldMessenger.of(parentContext).showSnackBar(
      SnackBar(content: Text(AppStrings.get('sync_success_toast', lang)), duration: const Duration(seconds: 2)),
    );
  }

  Future<void> _handleSignOut(BuildContext sheetCtx, AuthService authService, String lang) async {
    Navigator.of(sheetCtx).pop();
    await authService.signOut();
    if (!parentContext.mounted) return;
    ScaffoldMessenger.of(parentContext).showSnackBar(
      SnackBar(content: Text(AppStrings.get('signout_confirm_toast', lang)), duration: const Duration(seconds: 2)),
    );
  }
}
