import 'package:flutter/material.dart';
import '../../l10n/app_strings.dart';
import '../../services/notification_service.dart';

class SettingsNotifMorningBlock extends StatelessWidget {
  final String lang;
  final ThemeData theme;
  final NotificationService notifService;

  const SettingsNotifMorningBlock({
    super.key,
    required this.lang,
    required this.theme,
    required this.notifService,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SettingsNotifSwitchRow(
          theme: theme,
          title: AppStrings.get('morning_reminder', lang),
          subtitle: AppStrings.get('morning_reminder_desc', lang),
          value: notifService.morningEnabled,
          onChanged: notifService.setMorningEnabled,
        ),
        if (notifService.morningEnabled)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: _buildDropdown(),
          ),
      ],
    );
  }

  Widget _buildDropdown() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(AppStrings.get('fajr_reminder_time', lang),
            style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500)),
        DropdownButton<int>(
          value: notifService.morningOffset,
          dropdownColor: theme.colorScheme.surface,
          style: theme.textTheme.bodyMedium?.copyWith(
              fontFamily: 'Cairo', fontWeight: FontWeight.bold, color: theme.colorScheme.primary),
          underline: const SizedBox(),
          items: [
            DropdownMenuItem(value: 0, child: Text(AppStrings.get('at_fajr', lang))),
            DropdownMenuItem(value: 15, child: Text(AppStrings.get('after_fajr_15', lang))),
            DropdownMenuItem(value: 30, child: Text(AppStrings.get('after_fajr_30', lang))),
          ],
          onChanged: (val) {
            if (val != null) notifService.setMorningOffset(val);
          },
        ),
      ],
    );
  }
}

class SettingsNotifEveningBlock extends StatelessWidget {
  final String lang;
  final ThemeData theme;
  final NotificationService notifService;

  const SettingsNotifEveningBlock({
    super.key,
    required this.lang,
    required this.theme,
    required this.notifService,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SettingsNotifSwitchRow(
          theme: theme,
          title: AppStrings.get('evening_reminder', lang),
          subtitle: AppStrings.get('evening_reminder_desc', lang),
          value: notifService.eveningEnabled,
          onChanged: notifService.setEveningEnabled,
        ),
        if (notifService.eveningEnabled)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: _buildDropdown(),
          ),
      ],
    );
  }

  Widget _buildDropdown() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(AppStrings.get('evening_reminder_time', lang),
            style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500)),
        DropdownButton<String>(
          value: notifService.eveningType,
          dropdownColor: theme.colorScheme.surface,
          style: theme.textTheme.bodyMedium?.copyWith(
              fontFamily: 'Cairo', fontWeight: FontWeight.bold, color: theme.colorScheme.primary),
          underline: const SizedBox(),
          items: [
            DropdownMenuItem(value: 'asr_0', child: Text(AppStrings.get('at_asr', lang))),
            DropdownMenuItem(value: 'asr_15', child: Text(AppStrings.get('after_asr_15', lang))),
            DropdownMenuItem(value: 'asr_30', child: Text(AppStrings.get('after_asr_30', lang))),
            DropdownMenuItem(value: 'maghrib_before_30', child: Text(AppStrings.get('before_maghrib_30', lang))),
            DropdownMenuItem(value: 'maghrib_after_15', child: Text(AppStrings.get('after_maghrib_15', lang))),
          ],
          onChanged: (val) {
            if (val != null) notifService.setEveningType(val);
          },
        ),
      ],
    );
  }
}

class SettingsNotifLocationRow extends StatelessWidget {
  final String lang;
  final ThemeData theme;
  final NotificationService notifService;

  const SettingsNotifLocationRow({
    super.key,
    required this.lang,
    required this.theme,
    required this.notifService,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppStrings.get('location_title', lang),
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(
                AppStrings.get('current_city', lang, {'city': notifService.city}),
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        if (notifService.isLoadingLocation)
          const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
        else
          IconButton(
            icon: Icon(Icons.my_location_rounded, color: theme.colorScheme.primary),
            tooltip: AppStrings.get('detect_location', lang),
            onPressed: () => notifService.detectIpLocation(),
          ),
      ],
    );
  }
}

class SettingsNotifSyncBanner extends StatelessWidget {
  final String lang;
  final ThemeData theme;
  final bool isDark;
  final NotificationService notifService;

  const SettingsNotifSyncBanner({
    super.key,
    required this.lang,
    required this.theme,
    required this.isDark,
    required this.notifService,
  });

  @override
  Widget build(BuildContext context) {
    if (notifService.isSyncing) {
      return Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)),
            const SizedBox(width: 8),
            Text(AppStrings.get('syncing', lang),
                style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.primary, fontWeight: FontWeight.w600, fontSize: 11)),
          ],
        ),
      );
    }
    final anyEnabled = notifService.morningEnabled || notifService.eveningEnabled;
    if (!anyEnabled) return const SizedBox.shrink();
    if (notifService.isSubscribed) {
      return _statusBox(theme.colorScheme.primary, Icons.cloud_done_rounded, AppStrings.get('notif_active_bg', lang));
    }
    if (notifService.lastSyncError != null) {
      return _statusBox(Colors.red, Icons.error_outline_rounded,
          AppStrings.get('sync_error', lang, {'error': notifService.lastSyncError ?? ''}));
    }
    return const SizedBox.shrink();
  }

  Widget _statusBox(Color color, IconData icon, String message) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: isDark ? 0.12 : 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(message,
                  style: TextStyle(fontFamily: 'Cairo', color: color, fontWeight: FontWeight.w600, fontSize: 11, height: 1.5)),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsNotifSwitchRow extends StatelessWidget {
  final ThemeData theme;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsNotifSwitchRow({
    required this.theme,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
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
        Switch.adaptive(value: value, onChanged: onChanged),
      ],
    );
  }
}
