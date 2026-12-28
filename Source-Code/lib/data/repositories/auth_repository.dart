import 'package:dropora/data/models/auth_user.dart';
import 'package:dropora/data/models/user_role.dart';
import 'package:dropora/data/services/auth_service.dart';

abstract interface class AuthRepository {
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

class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository(this._authService);

  final AuthService _authService;

  @override
  AuthUser? get currentUser => _authService.currentUser;

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) {
    return _authService.signIn(email: email, password: password);
  }

  @override
  Future<AuthUser> signUp({
    required String fullName,
    required String email,
    required String password,
    UserRole role = UserRole.member,
  }) {
    return _authService.signUp(
      fullName: fullName,
      email: email,
      password: password,
      role: role,
    );
  }

  @override
  Future<AuthUser> updateProfile({
    required String fullName,
    String? bio,
    String? phone,
    UserRole? role,
  }) {
    return _authService.updateProfile(
      fullName: fullName,
      bio: bio,
      phone: phone,
      role: role,
    );
  }

  @override
  Future<void> sendPasswordReset({required String email}) {
    return _authService.sendPasswordReset(email: email);
  }

  @override
  Future<void> signOut() => _authService.signOut();
}
