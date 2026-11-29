@JS()
library;

import 'dart:js_interop';
import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

extension type _BeforeInstallPromptEvent._(JSObject _) implements web.Event {
  external JSPromise prompt();
}

class PwaInstallWebBridge {
  _BeforeInstallPromptEvent? _deferredPrompt;
  bool _isIos = false;
  bool _isStandalone = false;

  bool get isIos => _isIos;
  bool get isStandalone => _isStandalone;
  bool get canNativeInstall => _deferredPrompt != null;

  void init({
    required void Function() onCanInstallChanged,
    required void Function(bool isStandalone) onStandaloneChanged,
  }) {
    web.window.addEventListener(
      'beforeinstallprompt',
      ((web.Event e) {
        try {
          e.preventDefault();
        } catch (_) {}
        _deferredPrompt = e as _BeforeInstallPromptEvent;
        onCanInstallChanged();
      }).toJS,
    );
    web.window.addEventListener(
      'appinstalled',
      ((web.Event _) {
        _isStandalone = true;
        _deferredPrompt = null;
        onStandaloneChanged(true);
      }).toJS,
    );

    final ua = web.window.navigator.userAgent.toLowerCase();
    _isIos = ua.contains('iphone') || ua.contains('ipad') || ua.contains('ipod');
    final mq = web.window.matchMedia('(display-mode: standalone)');
    _isStandalone = mq.matches;
    mq.addEventListener(
      'change',
      ((web.Event e) {
        _isStandalone = (e as web.MediaQueryListEvent).matches;
        onStandaloneChanged(_isStandalone);
      }).toJS,
    );
  }

  Future<bool> promptInstall() async {
    if (_deferredPrompt == null) return false;
    try {
      await _deferredPrompt!.prompt().toDart;
      _deferredPrompt = null;
      return true;
    } catch (e) {
      debugPrint('PWA Install Prompt Error: $e');
      return false;
    }
  }
}
