import 'package:dropora/core/security/input_sanitizer.dart';
import 'package:dropora/data/models/auth_user.dart';
import 'package:dropora/data/models/user_role.dart';
import 'package:dropora/data/repositories/auth_repository.dart';
import 'package:dropora/data/services/auth_service.dart';
import 'package:material_ui/material_ui.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(
    this._repository, {
    this.authModeLabel = 'Local Auth (Offline)',
  }) : _currentUser = _repository.currentUser;

  final AuthRepository _repository;
  final String authModeLabel;

  AuthUser? _currentUser;
  UserRole? _roleOverride;
  bool _isLoading = false;
  String? _errorMessage;
  String? _infoMessage;

  AuthUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  UserRole get currentRole =>
      _roleOverride ?? _currentUser?.role ?? UserRole.guest;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get infoMessage => _infoMessage;

  void applyUpdatedUser(AuthUser user) {
    _currentUser = user;
    _roleOverride = null;
    notifyListeners();
  }

  void setRolePreview(UserRole role) {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(role: role);
      _roleOverride = null;
    } else {
      _roleOverride = role;
    }
    notifyListeners();
  }

  void clearMessages() {
    if (_errorMessage == null && _infoMessage == null) return;
    _errorMessage = null;
    _infoMessage = null;
    notifyListeners();
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    clearMessages();
    final trimmedEmail = InputSanitizer.sanitizeText(email, maxLength: 254);
    if (!InputSanitizer.isValidEmail(trimmedEmail)) {
      _errorMessage = 'Enter a valid email address.';
      notifyListeners();
      return false;
    }
    if (password.length < 6) {
      _errorMessage = 'Password must be at least 6 characters.';
      notifyListeners();
      return false;
    }

    _setLoading(true);
    try {
      _currentUser = await _repository.signIn(
        email: trimmedEmail,
        password: password,
      );
      return true;
    } on AuthException catch (error) {
      _errorMessage = error.message;
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> signUp({
    required String fullName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    clearMessages();
    if (fullName.trim().length < 2) {
      _errorMessage = 'Enter your full name.';
      notifyListeners();
      return false;
    }
    final trimmedEmail = InputSanitizer.sanitizeText(email, maxLength: 254);
    if (!InputSanitizer.isValidEmail(trimmedEmail)) {
      _errorMessage = 'Enter a valid email address.';
      notifyListeners();
      return false;
    }
    final passwordIssue = InputSanitizer.passwordStrengthIssue(password);
    if (passwordIssue != null) {
      _errorMessage = passwordIssue;
      notifyListeners();
      return false;
    }
    if (password != confirmPassword) {
      _errorMessage = 'Passwords do not match.';
      notifyListeners();
      return false;
    }

    _setLoading(true);
    try {
      _currentUser = await _repository.signUp(
        fullName: fullName,
        email: trimmedEmail,
        password: password,
      );
      return true;
    } on AuthException catch (error) {
      _errorMessage = error.message;
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> sendPasswordReset({required String email}) async {
    clearMessages();
    final trimmedEmail = InputSanitizer.sanitizeText(email, maxLength: 254);
    if (!InputSanitizer.isValidEmail(trimmedEmail)) {
      _errorMessage = 'Enter a valid email address.';
      notifyListeners();
      return false;
    }

    _setLoading(true);
    try {
      await _repository.sendPasswordReset(email: trimmedEmail);
      _infoMessage = 'Password reset instructions sent to $trimmedEmail.';
      return true;
    } on AuthException catch (error) {
      _errorMessage = error.message;
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    clearMessages();
    _setLoading(true);
    try {
      await _repository.signOut();
      _currentUser = null;
      _roleOverride = null;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
