import 'package:web/web.dart' as web;

String? readInitialCategoryParam() {
  try {
    final uri = Uri.parse(web.window.location.href);
    return uri.queryParameters['category'];
  } catch (_) {
    return null;
  }
}

void clearInitialUrlParams() {
  try {
    web.window.history.replaceState(null, '', '/');
  } catch (_) {}
}
