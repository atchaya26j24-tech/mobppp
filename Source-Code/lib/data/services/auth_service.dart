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

/// Local in-memory implementation for offline development and testing.
class LocalAuthService implements AuthService {
  final Map<String, ({AuthUser user, String password})> _accounts = {};
  AuthUser? _currentUser;

  @override
  AuthUser? get currentUser => _currentUser;

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    final key = email.trim().toLowerCase();
    final record = _accounts[key];
    if (record == null || record.password != password) {
      throw const AuthException('Invalid email or password.');
    }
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
    final key = email.trim().toLowerCase();
    if (_accounts.containsKey(key)) {
      throw const AuthException('An account with this email already exists.');
    }
    final user = AuthUser(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      fullName: fullName.trim(),
      email: key,
      role: role,
    );
    _accounts[key] = (user: user, password: password);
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
      fullName: fullName.trim(),
      bio: bio?.trim() ?? active.bio,
      phone: phone?.trim() ?? active.phone,
      role: role ?? active.role,
    );
    _currentUser = updated;
    final key = updated.email.toLowerCase();
    final existing = _accounts[key];
    if (existing != null) {
      _accounts[key] = (user: updated, password: existing.password);
    }
    return updated;
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    final key = email.trim().toLowerCase();
    if (key.isEmpty || !key.contains('@')) {
      throw const AuthException('Please enter a valid email address.');
    }
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
  }
}
