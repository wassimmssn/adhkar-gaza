import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';
import 'auth_bridge_stub.dart' if (dart.library.js_interop) 'auth_bridge_web.dart';
import 'crypto_service.dart';

class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  static const String _userKey = 'auth_user_profile_v1';
  static const String _oauthTokenKey = 'auth_oauth_token_v1';
  static const String _guestAvatarKey = 'guest_avatar_url_v1';
  static const String _lastSyncKey = 'auth_last_sync_v1';
  static const String _syncApiUrl = 'https://adhkar-push.wassimbousmaa.workers.dev/api/user/sync';
  static const String googleClientId =
      '712885191318-46e55srndlla0f7eo7qb761p1kfhhnub.apps.googleusercontent.com';

  UserProfile? _currentUser;
  String? _accessToken;
  String? _guestAvatar;
  DateTime? _lastSyncTime;
  bool _isLoading = false;
  bool _isSyncing = false;
  void Function(UserProfile user)? onUserSignedIn;

  UserProfile? get currentUser => _currentUser;
  String? get guestAvatar => _guestAvatar;
  String? get effectivePhotoUrl => _currentUser?.photoUrl ?? _guestAvatar;
  DateTime? get lastSyncTime => _lastSyncTime;
  bool get isLoggedIn => _currentUser != null;
  bool get isLoading => _isLoading;
  bool get isSyncing => _isSyncing;

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _guestAvatar = prefs.getString(_guestAvatarKey);
      await _loadStoredUser(prefs);
      await _loadStoredToken(prefs);
      final lastSyncStr = prefs.getString(_lastSyncKey);
      if (lastSyncStr != null) _lastSyncTime = DateTime.tryParse(lastSyncStr);
      if (kIsWeb) setupAuthWebListener(_handleRawAuthPayload);
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading saved auth: $e');
    }
  }

  Future<void> _loadStoredUser(SharedPreferences prefs) async {
    final userRaw = prefs.getString(_userKey);
    if (userRaw == null || userRaw.isEmpty) return;
    final userJson = await CryptoService.decrypt(userRaw);
    if (userJson.isEmpty) return;
    _currentUser = UserProfile.fromJson(jsonDecode(userJson));
    if (!CryptoService.isEncrypted(userRaw)) {
      await prefs.setString(_userKey, await CryptoService.encrypt(userJson));
    }
  }

  Future<void> _loadStoredToken(SharedPreferences prefs) async {
    final tokenRaw = prefs.getString(_oauthTokenKey);
    if (tokenRaw == null || tokenRaw.isEmpty) return;
    final decryptedToken = await CryptoService.decrypt(tokenRaw);
    if (decryptedToken.isNotEmpty) _accessToken = decryptedToken;
  }

  /// Updates the user's avatar (both for connected users and guest mode).
  Future<void> updateAvatar(String newAvatarUrl) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (isLoggedIn && _currentUser != null) {
        _currentUser = UserProfile(
          id: _currentUser!.id,
          email: _currentUser!.email,
          displayName: _currentUser!.displayName,
          photoUrl: newAvatarUrl,
          createdAt: _currentUser!.createdAt,
        );
        await prefs.setString(_userKey, await CryptoService.encrypt(jsonEncode(_currentUser!.toJson())));
      } else {
        _guestAvatar = newAvatarUrl;
        await prefs.setString(_guestAvatarKey, newAvatarUrl);
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error updating avatar: $e');
    }
  }

  void _handleRawAuthPayload(String rawJson) {
    try {
      final Map<String, dynamic> data = jsonDecode(rawJson);
      if (data['type'] != 'GOOGLE_SIGN_IN_SUCCESS') return;
      final email = data['email'] as String? ?? '';
      if (email.isEmpty) return;
      final name = data['displayName'] as String? ?? '';
      signInWithGoogle(
        email: email,
        displayName: name.isNotEmpty ? name : email.split('@').first,
        photoUrl: data['photoUrl'] as String?,
        accessToken: data['accessToken'] as String?,
      ).then((ok) {
        if (ok && _currentUser != null) onUserSignedIn?.call(_currentUser!);
      });
    } catch (_) {}
  }

  /// Launches official Google Identity Services OAuth popup.
  bool openGoogleSignInPopup({String lang = 'fr'}) {
    if (!kIsWeb) return false;
    try {
      return launchGooglePopupImpl();
    } catch (e) {
      debugPrint('GIS trigger error: $e');
      return false;
    }
  }

  /// Signs in with a Google user profile and persists encrypted session state.
  Future<bool> signInWithGoogle({
    required String email,
    required String displayName,
    String? photoUrl,
    String? accessToken,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final cleanPhoto = (photoUrl != null && photoUrl.isNotEmpty)
          ? photoUrl
          : 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(displayName)}&background=0a6482&color=fff&size=128&bold=true';
      _currentUser = UserProfile(
        id: 'google_${email.toLowerCase().hashCode.abs()}',
        email: email.trim().toLowerCase(),
        displayName: displayName.trim(),
        photoUrl: cleanPhoto,
        createdAt: DateTime.now(),
      );
      if (accessToken != null && accessToken.isNotEmpty) _accessToken = accessToken;
      _lastSyncTime = DateTime.now();
      await _persistAuthState();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Sign in error: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> _persistAuthState() async {
    final prefs = await SharedPreferences.getInstance();
    if (_currentUser != null) {
      await prefs.setString(_userKey, await CryptoService.encrypt(jsonEncode(_currentUser!.toJson())));
    }
    if (_accessToken != null && _accessToken!.isNotEmpty) {
      await prefs.setString(_oauthTokenKey, await CryptoService.encrypt(_accessToken!));
    }
    if (_lastSyncTime != null) {
      await prefs.setString(_lastSyncKey, _lastSyncTime!.toIso8601String());
    }
  }

  /// Signs out and clears stored user profile and token.
  Future<void> signOut() async {
    _currentUser = null;
    _accessToken = null;
    _lastSyncTime = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    await prefs.remove(_oauthTokenKey);
    await prefs.remove(_lastSyncKey);
    notifyListeners();
  }

  /// Backs up preferences and streaks to encrypted Cloudflare Worker KV.
  Future<bool> syncToCloud({
    required Map<String, dynamic> settingsData,
    required Map<String, dynamic> streakData,
  }) async {
    if (!isLoggedIn || _currentUser == null) return false;
    _isSyncing = true;
    notifyListeners();
    try {
      final payload = {
        'email': _currentUser!.email,
        'profile': _currentUser!.toJson(),
        'settings': settingsData,
        'streakData': streakData,
      };
      if (kIsWeb) {
        final ok = await postSyncPayload(
          url: _syncApiUrl,
          bodyJson: jsonEncode(payload),
          accessToken: _accessToken,
        );
        if (!ok) {
          _isSyncing = false;
          notifyListeners();
          return false;
        }
      }
      _lastSyncTime = DateTime.now();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_lastSyncKey, _lastSyncTime!.toIso8601String());
      _isSyncing = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Cloud sync error (fallback to local state): $e');
      _isSyncing = false;
      notifyListeners();
      return false;
    }
  }

  /// Restores encrypted user preferences and streak from cloud KV.
  Future<Map<String, dynamic>?> fetchFromCloud() async {
    if (!isLoggedIn || _currentUser == null || !kIsWeb) return null;
    try {
      final url = '$_syncApiUrl?email=${Uri.encodeComponent(_currentUser!.email)}';
      final jsonText = await fetchSyncPayload(url: url, accessToken: _accessToken);
      if (jsonText == null) return null;
      final Map<String, dynamic> res = jsonDecode(jsonText);
      if (res['exists'] == true && res['data'] != null) {
        return Map<String, dynamic>.from(res['data']);
      }
    } catch (e) {
      debugPrint('Fetch from cloud error: $e');
    }
    return null;
  }
}
