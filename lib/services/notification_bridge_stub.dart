/// Stub notification & geolocation bridge for non-web / Dart VM test environments.
String getNotificationPermissionImpl() => 'unsupported';

Future<String> requestNotificationPermissionImpl() async => 'unsupported';

Future<String> subscribeToPushImpl(String prefsJson) async => '{"success":false}';

Future<void> unsubscribeFromPushImpl() async {}

Future<String> sendTestPushViaWorkerImpl() async => '{"success":false}';

Future<String> getPushSubscriptionStatusImpl() async => 'not_subscribed';

void showImmediateNotificationImpl(String title, String body, String category) {}

Future<String?> fetchIpLocationJsonImpl() async => null;
