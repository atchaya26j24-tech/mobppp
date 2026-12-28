import 'package:dropora/data/models/auth_user.dart';
import 'package:dropora/data/models/user_role.dart';
import 'package:dropora/data/repositories/auth_repository.dart';
import 'package:dropora/data/services/auth_service.dart';
import 'package:dropora/viewmodels/auth_viewmodel.dart';
import 'package:material_ui/material_ui.dart';

class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel({
    required this.authRepository,
    required this.authViewModel,
  }) {
    authViewModel.addListener(_onAuthChanged);
  }

  final AuthRepository authRepository;
  final AuthViewModel authViewModel;

  bool _isSaving = false;
  String? _errorMessage;
  String? _statusMessage;

  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  String? get statusMessage => _statusMessage;

  AuthUser? get user => authViewModel.currentUser;
  UserRole get role => authViewModel.currentRole;
  bool get isAuthenticated => authViewModel.isAuthenticated;

  bool get canCreateItems => role.canCreateItems;
  bool get canDeleteItems => role.canDeleteItems;
  bool get canManageRoles => role.canManageRoles;
  bool get canEditProfile => isAuthenticated && role.canEditProfile;

  void _onAuthChanged() => notifyListeners();

  void clearMessages() {
    if (_errorMessage == null && _statusMessage == null) return;
    _errorMessage = null;
    _statusMessage = null;
    notifyListeners();
  }

  void switchRole(UserRole nextRole) {
    clearMessages();
    authViewModel.setRolePreview(nextRole);
    _statusMessage = 'Active role updated to ${nextRole.label}.';
    notifyListeners();
  }

  Future<bool> saveProfile({
    required String fullName,
    required String phone,
    required String bio,
  }) async {
    clearMessages();
    if (!canEditProfile) {
      _errorMessage = 'Sign in as a Member or Admin to edit your profile.';
      notifyListeners();
      return false;
    }
    if (fullName.trim().length < 2) {
      _errorMessage = 'Full name must be at least 2 characters.';
      notifyListeners();
      return false;
    }

    _isSaving = true;
    notifyListeners();

    try {
      final updated = await authRepository.updateProfile(
        fullName: fullName,
        phone: phone,
        bio: bio,
        role: role,
      );
      authViewModel.applyUpdatedUser(updated);
      _statusMessage = 'Profile updated.';
      return true;
    } on AuthException catch (error) {
      _errorMessage = error.message;
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    authViewModel.removeListener(_onAuthChanged);
    super.dispose();
  }
}
