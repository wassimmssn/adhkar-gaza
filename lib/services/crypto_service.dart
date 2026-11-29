import 'package:flutter/foundation.dart';
import 'crypto_stub.dart' if (dart.library.js_interop) 'crypto_web.dart';

/// Client-side AES-256-GCM encryption service backed by Web Crypto API.
class CryptoService {
  static const String prefix = 'enc:v1:';

  /// Returns true if [value] is already encrypted with this service's format.
  static bool isEncrypted(String? value) {
    return value != null && value.startsWith(prefix);
  }

  /// Encrypts [plaintext] using AES-256-GCM and returns `enc:v1:<iv>:<ciphertext>`.
  static Future<String> encrypt(String plaintext) async {
    if (!kIsWeb || plaintext.isEmpty) return plaintext;
    try {
      return await encryptImpl(plaintext);
    } catch (e) {
      debugPrint('CryptoService encrypt error: $e');
      return plaintext;
    }
  }

  /// Decrypts an `enc:v1:...` payload back to plaintext.
  static Future<String> decrypt(String storedValue) async {
    if (!kIsWeb || !isEncrypted(storedValue)) return storedValue;
    try {
      return await decryptImpl(storedValue);
    } catch (e) {
      debugPrint('CryptoService decrypt error: $e');
      return '';
    }
  }
}
