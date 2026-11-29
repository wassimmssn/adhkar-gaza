import 'dart:js_interop';
import 'package:web/web.dart' as web;

void setupAuthWebListener(void Function(String payloadJson) onAuthPayload) {
  web.window.addEventListener(
    'google-auth-success',
    ((web.CustomEvent event) {
      try {
        onAuthPayload((event.detail as JSString).toDart);
      } catch (_) {}
    }.toJS),
  );

  final pending = web.window.localStorage.getItem('auth_google_pending_login');
  if (pending == null || pending.isEmpty) return;
  web.window.localStorage.removeItem('auth_google_pending_login');
  onAuthPayload(pending);
}

bool launchGooglePopupImpl() {
  web.window.dispatchEvent(web.CustomEvent('launch-official-google-auth'));
  return true;
}

Future<bool> postSyncPayload({
  required String url,
  required String bodyJson,
  String? accessToken,
}) async {
  final headers = web.Headers();
  headers.set('Content-Type', 'application/json');
  if (accessToken != null && accessToken.isNotEmpty) {
    headers.set('Authorization', 'Bearer $accessToken');
  }
  final reqInit = web.RequestInit(method: 'POST', headers: headers, body: bodyJson.toJS);
  final resp = await web.window.fetch(url.toJS, reqInit).toDart;
  return resp.ok;
}

Future<String?> fetchSyncPayload({
  required String url,
  String? accessToken,
}) async {
  final headers = web.Headers();
  if (accessToken != null && accessToken.isNotEmpty) {
    headers.set('Authorization', 'Bearer $accessToken');
  }
  final reqInit = web.RequestInit(method: 'GET', headers: headers);
  final resp = await web.window.fetch(url.toJS, reqInit).toDart;
  if (!resp.ok) return null;
  return (await resp.text().toDart).toDart;
}
