import 'package:dropora/data/models/auth_user.dart';
import 'package:dropora/data/models/user_role.dart';
import 'package:dropora/data/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;

/// Real Firebase Authentication implementation of [AuthService].
class FirebaseAuthService implements AuthService {
  FirebaseAuthService({fb.FirebaseAuth? firebaseAuth})
      : _firebaseAuth = firebaseAuth ?? fb.FirebaseAuth.instance;

  final fb.FirebaseAuth _firebaseAuth;

  @override
  AuthUser? get currentUser {
    final user = _firebaseAuth.currentUser;
    if (user == null) return null;
    return mapFirebaseUser(user);
  }

  /// Exposes auth state changes for callers that want live session updates.
  Stream<AuthUser?> get authStateChanges =>
      _firebaseAuth.authStateChanges().map(
            (user) => user == null ? null : mapFirebaseUser(user),
          );

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthException('Unable to sign in. Please try again.');
      }
      return mapFirebaseUser(user);
    } on fb.FirebaseAuthException catch (error) {
      throw AuthException(mapErrorCode(error.code, fallback: error.message));
    }
  }

  @override
  Future<AuthUser> signUp({
    required String fullName,
    required String email,
    required String password,
    UserRole role = UserRole.member,
  }) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthException(
          'Unable to create account. Please try again.',
        );
      }
      final trimmedName = fullName.trim();
      if (trimmedName.isNotEmpty) {
        await user.updateDisplayName(trimmedName);
        await user.reload();
      }
      final refreshed = _firebaseAuth.currentUser ?? user;
      return mapFirebaseUser(
        refreshed,
        fallbackName: trimmedName,
        role: role,
      );
    } on fb.FirebaseAuthException catch (error) {
      throw AuthException(mapErrorCode(error.code, fallback: error.message));
    }
  }

  @override
  Future<AuthUser> updateProfile({
    required String fullName,
    String? bio,
    String? phone,
    UserRole? role,
  }) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw const AuthException('Sign in required to update your profile.');
    }
    try {
      final trimmedName = fullName.trim();
      if (trimmedName.isNotEmpty) {
        await user.updateDisplayName(trimmedName);
        await user.reload();
      }
      final refreshed = _firebaseAuth.currentUser ?? user;
      return mapFirebaseUser(
        refreshed,
        fallbackName: trimmedName,
        role: role ?? UserRole.member,
      ).copyWith(
        bio: bio?.trim() ?? '',
        phone: phone?.trim() ?? '',
      );
    } on fb.FirebaseAuthException catch (error) {
      throw AuthException(mapErrorCode(error.code, fallback: error.message));
    }
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
    } on fb.FirebaseAuthException catch (error) {
      throw AuthException(mapErrorCode(error.code, fallback: error.message));
    }
  }

  @override
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

  /// Maps a Firebase [fb.User] into the app's domain [AuthUser] model.
  static AuthUser mapFirebaseUser(
    fb.User user, {
    String? fallbackName,
    UserRole role = UserRole.member,
  }) {
    final email = user.email ?? '';
    final displayName = user.displayName?.trim();
    final resolvedName = (displayName != null && displayName.isNotEmpty)
        ? displayName
        : (fallbackName != null && fallbackName.isNotEmpty)
            ? fallbackName
            : email.split('@').first;
    return AuthUser(
      id: user.uid,
      fullName: resolvedName,
      email: email,
      role: role,
    );
  }

  /// Maps common Firebase Auth error codes to user-friendly messages.
  static String mapErrorCode(String code, {String? fallback}) {
    return switch (code) {
      'invalid-email' => 'Enter a valid email address.',
      'user-disabled' => 'This account has been disabled.',
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' =>
        'Invalid email or password.',
      'email-already-in-use' => 'An account with this email already exists.',
      'weak-password' => 'Choose a stronger password (at least 6 characters).',
      'too-many-requests' => 'Too many attempts. Please wait and try again.',
      'network-request-failed' =>
        'Network error. Check your connection and try again.',
      'operation-not-allowed' =>
        'Email/password sign-in is not enabled in Firebase Console.',
      _ => fallback ?? 'Authentication failed. Please try again.',
    };
  }
}
