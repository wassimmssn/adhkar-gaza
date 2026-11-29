/// Non-web / Dart VM stub for Google OAuth JS bridge and Cloudflare KV HTTP sync.
void setupAuthWebListener(void Function(String payloadJson) onAuthPayload) {}

bool launchGooglePopupImpl() => false;

Future<bool> postSyncPayload({
  required String url,
  required String bodyJson,
  String? accessToken,
}) async {
  return true;
}

Future<String?> fetchSyncPayload({
  required String url,
  String? accessToken,
}) async {
  return null;
}
