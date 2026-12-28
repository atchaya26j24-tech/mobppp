import 'package:dropora/data/models/auth_user.dart';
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
  }) {
    return _authService.signUp(
      fullName: fullName,
      email: email,
      password: password,
    );
  }

  @override
  Future<void> sendPasswordReset({required String email}) {
    return _authService.sendPasswordReset(email: email);
  }

  @override
  Future<void> signOut() => _authService.signOut();
}
