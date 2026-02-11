import 'package:encrypt/encrypt.dart';

class EncryptionService {
  static final _key = Key.fromUtf8('16characterslong');
  static final _iv = IV.fromLength(16);

  static String encryptText(String text) {
    final encrypter = Encrypter(AES(_key));
    return encrypter.encrypt(text, iv: _iv).base64;
  }

  static String decryptText(String text) {
    final encrypter = Encrypter(AES(_key));
    return encrypter.decrypt64(text, iv: _iv);
  }
}
