import 'package:dropora/data/models/user_role.dart';
import 'package:dropora/data/repositories/auth_repository.dart';
import 'package:dropora/data/services/auth_service.dart';
import 'package:dropora/viewmodels/auth_viewmodel.dart';
import 'package:dropora/viewmodels/profile_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ProfileViewModel & RBAC', () {
    late LocalAuthRepository authRepository;
    late AuthViewModel authViewModel;
    late ProfileViewModel profileViewModel;

    setUp(() {
      authRepository = LocalAuthRepository(LocalAuthService());
      authViewModel = AuthViewModel(authRepository);
      profileViewModel = ProfileViewModel(
        authRepository: authRepository,
        authViewModel: authViewModel,
      );
    });

    tearDown(() {
      profileViewModel.dispose();
    });

    test('guest role is read-only and blocks profile edits', () async {
      expect(profileViewModel.role, UserRole.guest);
      expect(profileViewModel.canCreateItems, isFalse);
      expect(profileViewModel.canDeleteItems, isFalse);
      expect(profileViewModel.canManageRoles, isFalse);
      expect(profileViewModel.canEditProfile, isFalse);

      final saved = await profileViewModel.saveProfile(
        fullName: 'Guest Name',
        phone: '12345',
        bio: 'bio',
      );
      expect(saved, isFalse);
      expect(profileViewModel.errorMessage, isNotNull);
    });

    test('member can edit profile, admin gains delete and manage permissions',
        () async {
      await authViewModel.signUp(
        fullName: 'Atchaya G',
        email: 'atchaya@example.com',
        password: 'password123',
        confirmPassword: 'password123',
      );

      expect(profileViewModel.role, UserRole.member);
      expect(profileViewModel.canCreateItems, isTrue);
      expect(profileViewModel.canEditProfile, isTrue);
      expect(profileViewModel.canDeleteItems, isFalse);

      final saved = await profileViewModel.saveProfile(
        fullName: 'Atchaya Govind',
        phone: '+91 90000 00000',
        bio: 'Mobile app builder',
      );
      expect(saved, isTrue);
      expect(authViewModel.currentUser?.fullName, 'Atchaya Govind');
      expect(authViewModel.currentUser?.bio, 'Mobile app builder');

      profileViewModel.switchRole(UserRole.admin);
      expect(profileViewModel.role, UserRole.admin);
      expect(profileViewModel.canDeleteItems, isTrue);
      expect(profileViewModel.canManageRoles, isTrue);
    });
  });
}
