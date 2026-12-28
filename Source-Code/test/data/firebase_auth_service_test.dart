import 'package:dropora/core/config/firebase_bootstrap.dart';
import 'package:dropora/data/services/auth_service.dart';
import 'package:dropora/data/services/firebase_auth_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FirebaseAuthService.mapErrorCode', () {
    test('maps known Firebase Auth error codes to clear user messages', () {
      expect(
        FirebaseAuthService.mapErrorCode('invalid-email'),
        'Enter a valid email address.',
      );
      expect(
        FirebaseAuthService.mapErrorCode('user-not-found'),
        'Invalid email or password.',
      );
      expect(
        FirebaseAuthService.mapErrorCode('wrong-password'),
        'Invalid email or password.',
      );
      expect(
        FirebaseAuthService.mapErrorCode('invalid-credential'),
        'Invalid email or password.',
      );
      expect(
        FirebaseAuthService.mapErrorCode('email-already-in-use'),
        'An account with this email already exists.',
      );
      expect(
        FirebaseAuthService.mapErrorCode('weak-password'),
        contains('stronger password'),
      );
      expect(
        FirebaseAuthService.mapErrorCode('network-request-failed'),
        contains('Network error'),
      );
      expect(
        FirebaseAuthService.mapErrorCode(
          'unknown-code',
          fallback: 'Custom error',
        ),
        'Custom error',
      );
    });
  });

  group('bootstrapAuthService', () {
    test('falls back safely to LocalAuthService when Firebase is unconfigured',
        () async {
      final result = await bootstrapAuthService();

      expect(result.isFirebaseEnabled, isFalse);
      expect(result.service, isA<LocalAuthService>());
      expect(result.statusMessage, contains('Offline'));
    });
  });
}
