import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import 'password_hasher.dart';

class Sha256PasswordHasher implements PasswordHasher {
  static const int _saltByteLength = 16;
  final Random _random;

  Sha256PasswordHasher([Random? random]) : _random = random ?? Random.secure();

  @override
  String generateSalt() {
    final buffer = StringBuffer();
    for (var i = 0; i < _saltByteLength; i++) {
      buffer.write(_random.nextInt(256).toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }

  @override
  String hash(String password, String salt) {
    final bytes = utf8.encode('$salt:$password');
    return sha256.convert(bytes).toString();
  }
}
