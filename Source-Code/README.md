# Dropora — Source-Code

The Dropora Flutter application (`package:dropora`, `com.example.dropora`, version `1.0.0+1`) lives here. All `flutter` commands run from this folder.

## Common Commands

```powershell
cd Source-Code
flutter pub get
flutter run -d chrome --web-port=8080   # Web development server
flutter run                             # Android device / emulator
flutter analyze                         # Static analysis
flutter test                            # Unit, widget, and integration tests (80 tests)
flutter build web --release             # Production web bundle (Wasm dry-run clean)
flutter build apk --release             # Release Android APK
```

## Optional Runtime Configuration

- **Firebase Auth**: Falls back automatically to offline `LocalAuthService` when unconfigured. See [FIREBASE_SETUP.md](FIREBASE_SETUP.md).
- **Google Maps**: Supply via `--dart-define=GOOGLE_MAPS_API_KEY=YOUR_KEY` or `MAPS_API_KEY=...` inside git-ignored `android/local.properties`. See [GOOGLE_MAPS_SETUP.md](GOOGLE_MAPS_SETUP.md).

## Architecture Overview

- `lib/core/`: Theme (light, dark, high contrast), routing (`AppRoutes`), localization (`en`/`ta`), security (`InputSanitizer`), distance & route optimization, route sheet & PDF generators.
- `lib/data/`: Immutable domain models, services (offline/local + optional Firebase/GPS/PDF), and repository interfaces/implementations.
- `lib/viewmodels/`: `ChangeNotifier` ViewModels powering each feature module.
- `lib/views/`: Material 3 screens and reusable widgets (`ModuleTileCard`, `PrimaryButton`, `MetricStatCard`, `StatusBadge`, `EmptyStateView`, etc.).
- `lib/app.dart`: `StatefulWidget` root managing fallback ViewModel ownership and disposal cleanly across rebuilds.

## Security Notes

- Never commit `android/local.properties`, `android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist`, or signing keystores.
- CSV exports neutralize formula injection (`CWE-1236`) via `InputSanitizer.sanitizeCsvCell`.
- Android manifest disables cloud backup (`android:allowBackup="false"`) and cleartext HTTP (`android:usesCleartextTraffic="false"`).
