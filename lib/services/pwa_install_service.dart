import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'pwa_install_bridge_stub.dart' if (dart.library.js_interop) 'pwa_install_bridge_web.dart';

class PwaInstallService extends ChangeNotifier {
  static const _dismissKey = 'install_prompt_dismissed';
  final PwaInstallWebBridge _bridge = PwaInstallWebBridge();

  bool _isStandalone = false;
  bool _isDismissed = false;

  bool get isIos => _bridge.isIos;
  bool get isStandalone => _isStandalone;
  bool get isDismissed => _isDismissed;
  bool get canNativeInstall => _bridge.canNativeInstall;
  bool get shouldShowPrompt => !_isStandalone && !_isDismissed;

  PwaInstallService() {
    _bridge.init(
      onCanInstallChanged: notifyListeners,
      onStandaloneChanged: (standalone) {
        _isStandalone = standalone;
        notifyListeners();
      },
    );
    _isStandalone = _bridge.isStandalone;
    _loadDismissed();
  }

  Future<void> _loadDismissed() async {
    final prefs = await SharedPreferences.getInstance();
    _isDismissed = prefs.getBool(_dismissKey) ?? false;
    notifyListeners();
  }

  Future<bool> promptInstall() async {
    final ok = await _bridge.promptInstall();
    if (ok) notifyListeners();
    return ok;
  }

  Future<void> dismissPrompt() async {
    _isDismissed = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_dismissKey, true);
  }
}
