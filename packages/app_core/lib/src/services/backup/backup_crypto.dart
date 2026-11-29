import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

/// Human-friendly backup codes: 16 Crockford base32 characters (80 bits of
/// entropy), shown as `XXXX-XXXX-XXXX-XXXX`. No confusable characters
/// (I, L, O, U) are used, and they are auto-corrected when typed.
abstract final class BackupCode {
  static const alphabet = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';
  static const length = 16;

  static String generate([Random? random]) {
    final r = random ?? Random.secure();
    return String.fromCharCodes([
      for (var i = 0; i < length; i++)
        alphabet.codeUnitAt(r.nextInt(alphabet.length)),
    ]);
  }

  static String format(String code) {
    final buf = StringBuffer();
    for (var i = 0; i < code.length; i++) {
      if (i > 0 && i % 4 == 0) buf.write('-');
      buf.write(code[i]);
    }
    return buf.toString();
  }

  /// Returns the canonical code, or `null` if [input] cannot be one.
  static String? normalize(String input) {
    final cleaned = input
        .toUpperCase()
        .replaceAll(RegExp(r'[^0-9A-Z]'), '')
        .replaceAll('O', '0')
        .replaceAll('I', '1')
        .replaceAll('L', '1');
    if (cleaned.length != length) return null;
    for (final ch in cleaned.split('')) {
      if (!alphabet.contains(ch)) return null;
    }
    return cleaned;
  }
}

/// End-to-end encryption for backups. The server only ever sees
/// `lookupId` (a hash) and ciphertext; the key never leaves the device.
abstract final class BackupCrypto {
  static final _aes = AesGcm.with256bits();
  static final _sha = Sha256();

  static Future<List<int>> _hash(String input) async =>
      (await _sha.hash(utf8.encode(input))).bytes;

  static String _hex(List<int> bytes) =>
      bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

  static Future<String> lookupId(String appId, String code) async =>
      _hex(await _hash('lookup:$appId:$code'));

  static Future<SecretKey> _key(String appId, String code) async =>
      SecretKey(await _hash('key:$appId:$code'));

  static Future<String> encrypt(
    String appId,
    String code,
    String plaintext,
  ) async {
    final box = await _aes.encrypt(
      utf8.encode(plaintext),
      secretKey: await _key(appId, code),
    );
    return base64.encode(box.concatenation());
  }

  /// Throws [SecretBoxAuthenticationError] if the code is wrong or the
  /// payload was tampered with.
  static Future<String> decrypt(
    String appId,
    String code,
    String payload,
  ) async {
    final box = SecretBox.fromConcatenation(
      base64.decode(payload),
      nonceLength: _aes.nonceLength,
      macLength: _aes.macAlgorithm.macLength,
    );
    final clear = await _aes.decrypt(box, secretKey: await _key(appId, code));
    return utf8.decode(clear);
  }
}
