import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'notification_bridge_stub.dart' if (dart.library.js_interop) 'notification_bridge_web.dart';

class NotificationService extends ChangeNotifier {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  static const _morningEnabledKey = 'notif_morning_enabled';
  static const _morningOffsetKey = 'notif_morning_offset';
  static const _eveningEnabledKey = 'notif_evening_enabled';
  static const _eveningTypeKey = 'notif_evening_type';
  static const _latitudeKey = 'notif_latitude';
  static const _longitudeKey = 'notif_longitude';
  static const _cityKey = 'notif_city';
  static const _timezoneKey = 'notif_timezone';

  bool _morningEnabled = false;
  int _morningOffset = 15;
  bool _eveningEnabled = false;
  String _eveningType = 'asr_15';
  double _latitude = 31.5;
  double _longitude = 34.4667;
  String _city = 'غزة';
  String _timezone = 'Asia/Gaza';
  bool _permissionGranted = false;
  bool _isSubscribed = false;
  bool _isLoadingLocation = false;
  bool _isSyncing = false;

  String? lastSyncError;
  String? lastTestError;

  bool get morningEnabled => _morningEnabled;
  int get morningOffset => _morningOffset;
  bool get eveningEnabled => _eveningEnabled;
  String get eveningType => _eveningType;
  double get latitude => _latitude;
  double get longitude => _longitude;
  String get city => _city;
  String get timezone => _timezone;
  bool get hasPermission => _permissionGranted;
  bool get isSubscribed => _isSubscribed;
  bool get isSyncing => _isSyncing;
  bool get isLoadingLocation => _isLoadingLocation;

  Future<void> init() async {
    await _checkPermission();
    await _loadSettings();
    await _checkSubscriptionStatus();
    if (_city == 'غزة' && _latitude == 31.5) detectIpLocation();
    if (_isSubscribed && (_morningEnabled || _eveningEnabled)) syncWithWorker();
  }

  Future<void> _checkPermission() async {
    try {
      _permissionGranted = getNotificationPermissionImpl() == 'granted';
    } catch (_) {
      _permissionGranted = false;
    }
    notifyListeners();
  }

  Future<void> _checkSubscriptionStatus() async {
    try {
      _isSubscribed = (await getPushSubscriptionStatusImpl()) == 'subscribed';
    } catch (_) {
      _isSubscribed = false;
    }
    notifyListeners();
  }

  Future<bool> requestPermission() async {
    try {
      _permissionGranted = (await requestNotificationPermissionImpl()) == 'granted';
      notifyListeners();
      return _permissionGranted;
    } catch (e) {
      debugPrint('Notification Permission Request Error: $e');
      return false;
    }
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _morningEnabled = prefs.getBool(_morningEnabledKey) ?? false;
    _morningOffset = prefs.getInt(_morningOffsetKey) ?? 15;
    _eveningEnabled = prefs.getBool(_eveningEnabledKey) ?? false;
    _eveningType = prefs.getString(_eveningTypeKey) ?? 'asr_15';
    _latitude = prefs.getDouble(_latitudeKey) ?? 31.5;
    _longitude = prefs.getDouble(_longitudeKey) ?? 34.4667;
    _city = prefs.getString(_cityKey) ?? 'غزة';
    _timezone = prefs.getString(_timezoneKey) ?? 'Asia/Gaza';
    notifyListeners();
  }

  String _buildPreferencesJson() => jsonEncode({
        'morningEnabled': _morningEnabled,
        'morningOffset': _morningOffset,
        'eveningEnabled': _eveningEnabled,
        'eveningType': _eveningType,
        'latitude': _latitude,
        'longitude': _longitude,
        'city': _city,
        'timezone': _timezone,
      });

  Future<void> syncWithWorker() async {
    if (!_permissionGranted) return;
    if (!_morningEnabled && !_eveningEnabled) {
      await _unsubscribeFromPush();
      return;
    }
    _isSyncing = true;
    notifyListeners();
    try {
      final decoded = jsonDecode(await subscribeToPushImpl(_buildPreferencesJson()));
      _isSubscribed = decoded['success'] == true;
      lastSyncError = _isSubscribed ? null : decoded['error']?.toString();
    } catch (e) {
      _isSubscribed = false;
      lastSyncError = e.toString();
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  Future<void> _unsubscribeFromPush() async {
    try {
      await unsubscribeFromPushImpl();
      _isSubscribed = false;
    } catch (e) {
      debugPrint('Unsubscribe error: $e');
    }
    notifyListeners();
  }

  Future<void> setMorningEnabled(bool enabled) async {
    _morningEnabled = enabled;
    notifyListeners();
    SharedPreferences.getInstance().then((p) => p.setBool(_morningEnabledKey, enabled));
    await syncWithWorker();
  }

  Future<void> setMorningOffset(int offset) async {
    _morningOffset = offset;
    notifyListeners();
    SharedPreferences.getInstance().then((p) => p.setInt(_morningOffsetKey, offset));
    await syncWithWorker();
  }

  Future<void> setEveningEnabled(bool enabled) async {
    _eveningEnabled = enabled;
    notifyListeners();
    SharedPreferences.getInstance().then((p) => p.setBool(_eveningEnabledKey, enabled));
    await syncWithWorker();
  }

  Future<void> setEveningType(String type) async {
    _eveningType = type;
    notifyListeners();
    SharedPreferences.getInstance().then((p) => p.setString(_eveningTypeKey, type));
    await syncWithWorker();
  }

  Future<void> _applyLocationMap(Map data) async {
    _city = data['city'] ?? _city;
    _latitude = (data['latitude'] as num?)?.toDouble() ?? _latitude;
    _longitude = (data['longitude'] as num?)?.toDouble() ?? _longitude;
    _timezone =
        (data['timezone'] is Map ? data['timezone']['id'] : data['timezone']) ?? _timezone;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cityKey, _city);
    await prefs.setDouble(_latitudeKey, _latitude);
    await prefs.setDouble(_longitudeKey, _longitude);
    await prefs.setString(_timezoneKey, _timezone);
  }

  Future<void> detectIpLocation() async {
    _isLoadingLocation = true;
    notifyListeners();
    try {
      final raw = await fetchIpLocationJsonImpl();
      if (raw != null) {
        final data = jsonDecode(raw);
        if (data is Map) await _applyLocationMap(data);
      }
    } catch (e) {
      debugPrint('Location IP fetch failed: $e');
    } finally {
      _isLoadingLocation = false;
      notifyListeners();
      if (_isSubscribed) await syncWithWorker();
    }
  }

  Future<bool> sendTestNotification() async {
    lastTestError = null;
    if (!_permissionGranted) {
      lastTestError = 'Permission not granted';
      return false;
    }
    if (_isSubscribed && await _tryWorkerTestPush()) return true;
    return _tryLocalFallbackNotification();
  }

  Future<bool> _tryWorkerTestPush() async {
    try {
      final decoded = jsonDecode(await sendTestPushViaWorkerImpl());
      if (decoded['success'] == true) return true;
      lastTestError = decoded['error']?.toString() ?? 'Unknown push error';
    } catch (e) {
      lastTestError = e.toString();
    }
    return false;
  }

  bool _tryLocalFallbackNotification() {
    try {
      showImmediateNotificationImpl(
        'تنبيه تجريبي 🕌',
        'هذا تنبيه تجريبي من تطبيق أذكار غزة للتأكد من عمل التنبيهات.',
        'test',
      );
      return true;
    } catch (e) {
      lastTestError = '${lastTestError ?? ''} | Local: $e';
      return false;
    }
  }
}
