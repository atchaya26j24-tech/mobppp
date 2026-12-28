import 'package:dropora/data/repositories/auth_repository.dart';
import 'package:dropora/data/services/auth_service.dart';
import 'package:dropora/viewmodels/auth_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthViewModel', () {
    late AuthViewModel viewModel;

    setUp(() {
      viewModel = AuthViewModel(LocalAuthRepository(LocalAuthService()));
    });

    test('validates inputs and supports sign up, sign out, and sign in', () async {
      final invalid = await viewModel.signIn(
        email: 'bad-email',
        password: '123',
      );
      expect(invalid, isFalse);
      expect(viewModel.errorMessage, isNotNull);

      final created = await viewModel.signUp(
        fullName: 'Alex Rivera',
        email: 'alex@example.com',
        password: 'password123',
        confirmPassword: 'password123',
      );
      expect(created, isTrue);
      expect(viewModel.isAuthenticated, isTrue);

      await viewModel.signOut();
      expect(viewModel.isAuthenticated, isFalse);

      final wrongPassword = await viewModel.signIn(
        email: 'alex@example.com',
        password: 'wrongpassword',
      );
      expect(wrongPassword, isFalse);
      expect(viewModel.errorMessage, 'Invalid email or password.');

      final signedIn = await viewModel.signIn(
        email: 'alex@example.com',
        password: 'password123',
      );
      expect(signedIn, isTrue);
      expect(viewModel.currentUser?.fullName, 'Alex Rivera');
    });

    test('handles duplicate signup and password reset feedback', () async {
      await viewModel.signUp(
        fullName: 'Sam Lee',
        email: 'sam@example.com',
        password: 'password123',
        confirmPassword: 'password123',
      );

      final duplicate = await viewModel.signUp(
        fullName: 'Sam Lee',
        email: 'sam@example.com',
        password: 'password123',
        confirmPassword: 'password123',
      );
      expect(duplicate, isFalse);
      expect(viewModel.errorMessage, contains('already exists'));

      final reset = await viewModel.sendPasswordReset(
        email: 'sam@example.com',
      );
      expect(reset, isTrue);
      expect(viewModel.infoMessage, contains('sam@example.com'));
    });

    test('locks account after repeated failed sign-in attempts', () async {
      await viewModel.signUp(
        fullName: 'Guard User',
        email: 'guard@example.com',
        password: 'password123',
        confirmPassword: 'password123',
      );
      await viewModel.signOut();

      for (var i = 0; i < LocalAuthService.maxFailedAttempts; i++) {
        final ok = await viewModel.signIn(
          email: 'guard@example.com',
          password: 'wrongpassword',
        );
        expect(ok, isFalse);
      }

      final locked = await viewModel.signIn(
        email: 'guard@example.com',
        password: 'password123',
      );
      expect(locked, isFalse);
      expect(viewModel.errorMessage, contains('Too many failed sign-in'));

      // Reset clears lockout state.
      await viewModel.sendPasswordReset(email: 'guard@example.com');
      final unlocked = await viewModel.signIn(
        email: 'guard@example.com',
        password: 'password123',
      );
      expect(unlocked, isTrue);
    });
  });
}
