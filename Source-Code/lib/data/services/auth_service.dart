import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:dropora/core/security/input_sanitizer.dart';
import 'package:dropora/data/models/auth_user.dart';
import 'package:dropora/data/models/user_role.dart';

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Offline-first authentication service contract.
abstract interface class AuthService {
  AuthUser? get currentUser;

  Future<AuthUser> signIn({
    required String email,
    required String password,
  });

  Future<AuthUser> signUp({
    required String fullName,
    required String email,
    required String password,
    UserRole role = UserRole.member,
  });

  Future<AuthUser> updateProfile({
    required String fullName,
    String? bio,
    String? phone,
    UserRole? role,
  });

  Future<void> sendPasswordReset({required String email});

  Future<void> signOut();
}

/// Hardened local authentication service using per-account salted SHA-256
/// hashes, constant-time comparison, input sanitization, and brute-force
/// attempt lockout for offline development and testing.
class LocalAuthService implements AuthService {
  static const int maxFailedAttempts = 5;

  final Map<String, ({AuthUser user, String salt, String passwordHash})>
      _accounts = {};
  final Map<String, int> _failedAttempts = {};
  final Random _random = Random.secure();
  AuthUser? _currentUser;

  String _generateSalt() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  String _hashPassword(String password, String salt) {
    final digest = sha256.convert(utf8.encode('$salt::$password'));
    return digest.toString();
  }

  @override
  AuthUser? get currentUser => _currentUser;

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    final key = InputSanitizer.sanitizeText(email, maxLength: 254).toLowerCase();
    final attempts = _failedAttempts[key] ?? 0;
    if (attempts >= maxFailedAttempts) {
      throw const AuthException(
        'Too many failed sign-in attempts. Please reset your password or try later.',
      );
    }

    final record = _accounts[key];
    if (record == null) {
      _failedAttempts[key] = attempts + 1;
      throw const AuthException('Invalid email or password.');
    }

    final candidateHash = _hashPassword(password, record.salt);
    if (!InputSanitizer.constantTimeEquals(candidateHash, record.passwordHash)) {
      _failedAttempts[key] = attempts + 1;
      throw const AuthException('Invalid email or password.');
    }

    _failedAttempts.remove(key);
    _currentUser = record.user;
    return record.user;
  }

  @override
  Future<AuthUser> signUp({
    required String fullName,
    required String email,
    required String password,
    UserRole role = UserRole.member,
  }) async {
    final key = InputSanitizer.sanitizeText(email, maxLength: 254).toLowerCase();
    if (_accounts.containsKey(key)) {
      throw const AuthException('An account with this email already exists.');
    }
    final cleanName = InputSanitizer.sanitizeText(fullName, maxLength: 80);
    final salt = _generateSalt();
    final passwordHash = _hashPassword(password, salt);

    final user = AuthUser(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      fullName: cleanName,
      email: key,
      role: role,
    );
    _accounts[key] = (user: user, salt: salt, passwordHash: passwordHash);
    _failedAttempts.remove(key);
    _currentUser = user;
    return user;
  }

  @override
  Future<AuthUser> updateProfile({
    required String fullName,
    String? bio,
    String? phone,
    UserRole? role,
  }) async {
    final active = _currentUser;
    if (active == null) {
      throw const AuthException('Sign in required to update your profile.');
    }
    final updated = active.copyWith(
      fullName: InputSanitizer.sanitizeText(fullName, maxLength: 80),
      bio: bio != null
          ? InputSanitizer.sanitizeText(bio, maxLength: 240)
          : active.bio,
      phone: phone != null
          ? InputSanitizer.sanitizeText(phone, maxLength: 32)
          : active.phone,
      role: role ?? active.role,
    );
    _currentUser = updated;
    final key = updated.email.toLowerCase();
    final existing = _accounts[key];
    if (existing != null) {
      _accounts[key] = (
        user: updated,
        salt: existing.salt,
        passwordHash: existing.passwordHash,
      );
    }
    return updated;
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    final key = InputSanitizer.sanitizeText(email, maxLength: 254).toLowerCase();
    if (!InputSanitizer.isValidEmail(key)) {
      throw const AuthException('Please enter a valid email address.');
    }
    _failedAttempts.remove(key);
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
  }
}
