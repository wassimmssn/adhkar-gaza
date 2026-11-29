@JS()
library;

import 'dart:js_interop';
import 'package:web/web.dart' as web;

@JS('requestNotificationPermission')
external JSPromise _jsRequestNotificationPermission();

@JS('getNotificationPermission')
external JSString _jsGetNotificationPermission();

@JS('subscribeToPush')
external JSPromise _jsSubscribeToPush(JSString preferencesJson);

@JS('unsubscribeFromPush')
external JSPromise _jsUnsubscribeFromPush();

@JS('sendTestPushViaWorker')
external JSPromise _jsSendTestPushViaWorker();

@JS('getPushSubscriptionStatus')
external JSPromise _jsGetPushSubscriptionStatus();

@JS('showImmediateNotification')
external void _jsShowImmediateNotification(
  JSString title,
  JSString body,
  JSString category,
);

String getNotificationPermissionImpl() => _jsGetNotificationPermission().toDart;

Future<String> requestNotificationPermissionImpl() async {
  final res = await _jsRequestNotificationPermission().toDart;
  return (res as JSString).toDart;
}

Future<String> subscribeToPushImpl(String prefsJson) async {
  final res = await _jsSubscribeToPush(prefsJson.toJS).toDart;
  return (res as JSString).toDart;
}

Future<void> unsubscribeFromPushImpl() async {
  await _jsUnsubscribeFromPush().toDart;
}

Future<String> sendTestPushViaWorkerImpl() async {
  final res = await _jsSendTestPushViaWorker().toDart;
  return (res as JSString).toDart;
}

Future<String> getPushSubscriptionStatusImpl() async {
  final res = await _jsGetPushSubscriptionStatus().toDart;
  return (res as JSString).toDart;
}

void showImmediateNotificationImpl(String title, String body, String category) {
  _jsShowImmediateNotification(title.toJS, body.toJS, category.toJS);
}

Future<String?> fetchIpLocationJsonImpl() async {
  final resp = await web.window.fetch('https://ipwho.is/'.toJS).toDart;
  if (!resp.ok) return null;
  return (await resp.text().toDart).toDart;
}
