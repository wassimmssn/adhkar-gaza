/// Non-web stub for PWA installation bridge.
class PwaInstallWebBridge {
  bool get isIos => false;
  bool get isStandalone => false;
  bool get canNativeInstall => false;

  void init({
    required void Function() onCanInstallChanged,
    required void Function(bool isStandalone) onStandaloneChanged,
  }) {}

  Future<bool> promptInstall() async => false;
}
