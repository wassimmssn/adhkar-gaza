import 'strings_auth_avatar.dart';
import 'strings_core_home.dart';
import 'strings_settings_notif.dart';
import 'strings_streak_calendar.dart';

class AppStrings {
  static final Map<String, Map<String, String>> _strings = {
    ...kCoreAndHomeStrings,
    ...kSettingsAndNotifStrings,
    ...kStreakCalendarStrings,
    ...kAuthAndAvatarStrings,
  };

  static String get(String key, String lang, [Map<String, String>? params]) {
    final langMap = _strings[key];
    String text = langMap?[lang] ?? langMap?['ar'] ?? key;
    if (params == null) return text;
    params.forEach((paramKey, paramVal) {
      text = text.replaceAll('{$paramKey}', paramVal);
    });
    return text;
  }
}
