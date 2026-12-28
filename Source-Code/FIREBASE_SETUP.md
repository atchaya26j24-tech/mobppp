# Firebase Authentication Setup (Dropora)

`firebase_core` and `firebase_auth` are already wired into Dropora via
`lib/data/services/firebase_auth_service.dart` and
`lib/core/config/firebase_bootstrap.dart`.

Until a real Firebase project is connected, the app automatically falls back to
`LocalAuthService` and displays **`Local Auth (Offline)`** on the sign-in screen.

## Connect your Firebase project

1. Create a project in the [Firebase Console](https://console.firebase.google.com/).
2. Enable **Authentication → Sign-in method → Email/Password**.
3. For Android, register package name **`com.example.dropora`** and download
   `google-services.json` to:
   ```text
   Source-Code/android/app/google-services.json
   ```
   *(The Google Services Gradle plugin activates automatically when this file exists;
   it is git-ignored so secrets are never committed.)*
4. *(Optional, recommended for Android + Web)* Run FlutterFire CLI from `Source-Code/`:
   ```powershell
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   Then pass `options: DefaultFirebaseOptions.currentPlatform` to
   `bootstrapAuthService(...)` in `lib/main.dart`.
5. Restart the app. The sign-in badge switches from `Local Auth (Offline)` to
   **`Firebase Auth`**.
