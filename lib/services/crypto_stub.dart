/// Stub encryption bridge for non-web / VM test environments.
Future<String> encryptImpl(String plaintext) async => plaintext;

Future<String> decryptImpl(String payload) async => payload;
