import 'dart:js_interop';

@JS('adhkarCryptoEncrypt')
external JSPromise<JSString> _jsCryptoEncrypt(JSString plaintext);

@JS('adhkarCryptoDecrypt')
external JSPromise<JSString> _jsCryptoDecrypt(JSString payload);

/// Web Crypto AES-256-GCM bridge.
Future<String> encryptImpl(String plaintext) async {
  final result = await _jsCryptoEncrypt(plaintext.toJS).toDart;
  return result.toDart;
}

Future<String> decryptImpl(String payload) async {
  final result = await _jsCryptoDecrypt(payload.toJS).toDart;
  return result.toDart;
}
