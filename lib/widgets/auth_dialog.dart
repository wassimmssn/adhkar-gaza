import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../providers/settings_provider.dart';
import '../providers/streak_provider.dart';
import '../services/auth_service.dart';
import 'auth/google_account_chooser.dart';
import 'auth/google_logo_widget.dart';
import 'auth/user_profile_sheet.dart';

export 'auth/google_logo_widget.dart';

Future<void> showGoogleSignInDialog(BuildContext context) async {
  final authService = Provider.of<AuthService>(context, listen: false);
  final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
  final streakProvider = Provider.of<StreakProvider>(context, listen: false);
  final lang = settingsProvider.language;

  authService.onUserSignedIn = (_) async {
    await _syncOnSignIn(authService, settingsProvider, streakProvider);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppStrings.get('sync_success_toast', lang)),
        backgroundColor: const Color(0xFF0F9D58),
        duration: const Duration(seconds: 3),
      ),
    );
  };

  if (kIsWeb && authService.openGoogleSignInPopup(lang: lang)) {
    _showPopupOpenedToast(context, lang);
    return;
  }

  await showDialog(
    context: context,
    barrierDismissible: true,
    builder: (_) => GoogleAccountChooserDialog(
      isDark: Theme.of(context).brightness == Brightness.dark,
      isAr: lang == 'ar',
      lang: lang,
    ),
  );
}

Future<void> _syncOnSignIn(
  AuthService authService,
  SettingsProvider settingsProvider,
  StreakProvider streakProvider,
) async {
  final cloudData = await authService.fetchFromCloud();
  if (cloudData != null) {
    if (cloudData['settings'] != null) {
      settingsProvider.loadFromJson(Map<String, dynamic>.from(cloudData['settings']));
    }
    if (cloudData['streakData'] != null) {
      await streakProvider.mergeFromJson(Map<String, dynamic>.from(cloudData['streakData']));
    }
  }
  await authService.syncToCloud(
    settingsData: settingsProvider.toJson(),
    streakData: streakProvider.toJson(),
  );
}

void _showPopupOpenedToast(BuildContext context, String lang) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          const GoogleLogoWidget(size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              AppStrings.get('google_popup_opened', lang),
              style: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
            ),
          ),
        ],
      ),
      duration: const Duration(seconds: 3),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

Future<void> showUserProfileSheet(BuildContext context) async {
  final user = Provider.of<AuthService>(context, listen: false).currentUser;
  if (user == null) {
    await showGoogleSignInDialog(context);
    return;
  }
  await showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) => UserProfileSheet(parentContext: context, user: user),
  );
}
