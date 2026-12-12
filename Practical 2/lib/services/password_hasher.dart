import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Passwords are never stored as plain text. We store a SHA-256 hash of
/// "app-salt | email | password". (Course-level protection. A real production
/// system would hash on a server with bcrypt or argon2.)
class PasswordHasher {
  static const String _salt = 'safehaven-2026';

  static String hash(String email, String password) {
    final input = '$_salt|${email.trim().toLowerCase()}|$password';
    return sha256.convert(utf8.encode(input)).toString();
  }
}
