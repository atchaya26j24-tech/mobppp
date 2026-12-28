import 'package:dropora/data/services/auth_service.dart';
import 'package:dropora/data/services/firebase_auth_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Result of bootstrapping authentication at app startup.
class AuthBootstrapResult {
  const AuthBootstrapResult({
    required this.service,
    required this.isFirebaseEnabled,
    this.statusMessage,
  });

  final AuthService service;
  final bool isFirebaseEnabled;
  final String? statusMessage;
}

/// Initializes Firebase when platform configuration is present, and falls back
/// safely to [LocalAuthService] for offline development when unconfigured.
Future<AuthBootstrapResult> bootstrapAuthService({
  FirebaseOptions? options,
}) async {
  try {
    if (Firebase.apps.isEmpty) {
      if (options != null) {
        await Firebase.initializeApp(options: options);
      } else {
        await Firebase.initializeApp();
      }
    }
    return AuthBootstrapResult(
      service: FirebaseAuthService(),
      isFirebaseEnabled: true,
      statusMessage: 'Firebase Auth connected',
    );
  } catch (error) {
    debugPrint(
      'Firebase not configured; falling back to LocalAuthService: $error',
    );
    return AuthBootstrapResult(
      service: LocalAuthService(),
      isFirebaseEnabled: false,
      statusMessage: 'Offline local auth (add Firebase config to enable cloud)',
    );
  }
}
