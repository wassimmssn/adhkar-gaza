import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_strings.dart';
import '../../services/notification_service.dart';
import 'settings_notif_blocks.dart';
import 'settings_shared_widgets.dart';

class SettingsNotificationsSection extends StatelessWidget {
  final String lang;

  const SettingsNotificationsSection({super.key, required this.lang});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return SettingsSectionBlock(
      icon: Icons.notifications_active_outlined,
      title: AppStrings.get('notifications', lang),
      theme: theme,
      child: SettingsGlassCard(
        theme: theme,
        isDark: isDark,
        child: Consumer<NotificationService>(
          builder: (context, notifService, _) => _buildContent(context, theme, isDark, notifService),
        ),
      ),
    );
  }

  Widget _buildContent(
      BuildContext context, ThemeData theme, bool isDark, NotificationService notifService) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildPermissionRow(context, theme, isDark, notifService),
        if (notifService.hasPermission) ...[
          const SizedBox(height: 16),
          const Divider(height: 1, thickness: 0.5),
          const SizedBox(height: 16),
          SettingsNotifMorningBlock(lang: lang, theme: theme, notifService: notifService),
          const SizedBox(height: 16),
          const Divider(height: 1, thickness: 0.5),
          const SizedBox(height: 16),
          SettingsNotifEveningBlock(lang: lang, theme: theme, notifService: notifService),
          const SizedBox(height: 16),
          const Divider(height: 1, thickness: 0.5),
          const SizedBox(height: 16),
          SettingsNotifLocationRow(lang: lang, theme: theme, notifService: notifService),
          SettingsNotifSyncBanner(lang: lang, theme: theme, isDark: isDark, notifService: notifService),
        ],
      ],
    );
  }

  Widget _buildPermissionRow(
      BuildContext context, ThemeData theme, bool isDark, NotificationService notifService) {
    final hasPermission = notifService.hasPermission;
    return Row(
      children: [
        _NotifStatusBadge(hasPermission: hasPermission, primary: theme.colorScheme.primary, isDark: isDark),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppStrings.get('notif_daily', lang), style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(
                hasPermission ? AppStrings.get('notif_active_desc', lang) : AppStrings.get('notif_inactive_desc', lang),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        hasPermission
            ? _buildTestAction(context, theme, notifService)
            : _buildActivateButton(theme, notifService),
      ],
    );
  }

  Widget _buildActivateButton(ThemeData theme, NotificationService notifService) {
    return ElevatedButton(
      onPressed: () async {
        if (await notifService.requestPermission()) await notifService.syncWithWorker();
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      ),
      child: Text(
        AppStrings.get('activate', lang),
        style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold, fontSize: 13),
      ),
    );
  }

  Widget _buildTestAction(
      BuildContext context, ThemeData theme, NotificationService notifService) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextButton.icon(
          onPressed: () => _runTestNotification(context, notifService),
          icon: Icon(Icons.play_arrow_rounded, size: 16, color: theme.colorScheme.primary),
          label: Text(
            AppStrings.get('test_notification', lang),
            style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold, fontSize: 12, color: theme.colorScheme.primary),
          ),
        ),
        const SizedBox(width: 8),
        Icon(Icons.check_circle_rounded, color: theme.colorScheme.primary, size: 24),
      ],
    );
  }

  Future<void> _runTestNotification(BuildContext context, NotificationService notifService) async {
    final success = await notifService.sendTestNotification();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? AppStrings.get('notif_test_success', lang)
              : AppStrings.get('notif_test_fail', lang, {'error': notifService.lastTestError ?? ''}),
          textDirection: TextDirection.rtl,
          style: const TextStyle(fontFamily: 'Cairo'),
        ),
        duration: const Duration(seconds: 5),
      ),
    );
  }
}

class _NotifStatusBadge extends StatelessWidget {
  final bool hasPermission;
  final Color primary;
  final bool isDark;

  const _NotifStatusBadge({required this.hasPermission, required this.primary, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: primary.withValues(alpha: isDark ? 0.15 : 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(
        hasPermission ? Icons.notifications_active_rounded : Icons.notifications_off_rounded,
        color: primary,
        size: 22,
      ),
    );
  }
}
