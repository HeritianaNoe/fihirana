import 'app_constants.dart';

/// Kilasy famahana (decrypt) ny lahatsoratra voahodina ao anaty
/// `hira.db`. Ity no fomba (algorithm) TENA NAMPIASAINA hanafenana
/// ny angona — noraisina avy amin'ny app niaviana (Java/Kotlin,
/// nadika ho Dart), ka tsy tokony hovaina raha tsy misy antony
/// manokana.
///
/// Fampiasana:
/// ```dart
/// final votoatiny = Caesar.decrypt(rawText, AppConstants.caesarKey);
/// ```
class Caesar {
  Caesar._();

  static const int _shift = 11;

  static String encrypt(String str, String keyword) {
    final cipherText = StringBuffer();
    final key = _generateKey(str, keyword);

    for (int i = 0; i < str.length; i++) {
      // codeUnitAt(i) no maka ny sandan'ny character amin'ny ASCII/UTF-16
      int x = (str.codeUnitAt(i) + key.codeUnitAt(i)) % 65536;
      x += _shift;

      // String.fromCharCode() no mamadika ny isa ho character indray
      // (miaro raha x > 0x10FFFF, fa tsy tokony hitranga)
      if (x > 0x10FFFF) x = x % 0x110000;
      cipherText.write(String.fromCharCode(x));
    }
    return cipherText.toString();
  }

  static String decrypt(String cipherText, String keyword) {
    final origText = StringBuffer();
    final key = _generateKey(cipherText, keyword);

    for (int i = 0; i < cipherText.length; i++) {
      int x = (cipherText.codeUnitAt(i) - key.codeUnitAt(i) + 65536) % 65536;
      x -= _shift;
      // Miaro amin'ny sanda negative (RangeError amin'ny fromCharCode)
      if (x < 0) {
        x += 65536;
      }

      origText.write(String.fromCharCode(x));
    }
    return origText.toString();
  }

  static String _generateKey(String str, String key) {
    int x = str.length;

    // Satria tsy azo ovaina mivantana ny halavan'ny 'key' raha String izy,
    // mampiasa StringBuffer eto mba hanamorana ny fampitomboana azy.
    final currentKey = StringBuffer(key);

    for (int i = 0; i < str.length; i++) {
      if (x == i) {
        i = 0;
      }

      if (currentKey.length == str.length) {
        break;
      }

      currentKey.write(currentKey.toString()[i]);
    }
    return currentKey.toString();
  }
}
