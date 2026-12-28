# Dropora v1.0.0 Release Notes

- **Version**: `1.0.0+1`
- **Package ID**: `com.example.dropora`
- **Release Date**: `2026-12-28`
- **Platforms**: Android (API level configured by Flutter SDK, Java 17), Web (CanvasKit / Wasm dry-run clean)

## Release Artifact

| Artifact | Path | Size | SHA-256 |
| --- | --- | --- | --- |
| Android Release APK | `apk/dropora-1.0.0.apk` | `56,116,794` bytes (`53.5 MB`) | `5E09C9647F2D711033B33AC69365DE8C84117E3BE70BF2402479B981B7B647FA` |
| Web Release Bundle | `Source-Code/build/web` | Generated locally (git-ignored) | — |

Verify the APK checksum on Windows PowerShell:

```powershell
Get-FileHash apk\dropora-1.0.0.apk -Algorithm SHA256
# Expected: 5E09C9647F2D711033B33AC69365DE8C84117E3BE70BF2402479B981B7B647FA
```

Install on an Android device via `adb`:

```powershell
adb install -r apk\dropora-1.0.0.apk
```

## What's Included in v1.0.0

- **Core App & Architecture**: MVVM structure, Material 3 theme (light, dark, high-contrast light/dark), reusable component library, Dropora branding, splash & onboarding flow.
- **Auth & Access Control**: Login, registration, password reset, guest mode, optional Firebase Authentication with automatic offline fallback, profile editor, and Guest/Member/Admin RBAC.
- **Relief Coordination Modules**: Home dashboard, relief requests, inventory tracking, volunteer management, delivery tracking timelines, and emergency guidelines.
- **Maps, Routing & Exports**: Google Maps integration with offline fallback, GPS permissions/services, multi-stop route planner (Smart 2-Opt, Nearest Neighbor, Priority-First), delivery route sheet generation, plain-text/CSV export, and PDF export/share/print.
- **Analytics & Offline Reliability**: Reports & delivery history dashboard, `SharedPreferences`-backed offline sync queue with retry & cache recovery.
- **Localization & Accessibility**: English (`en`) and Tamil (`ta` — தமிழ்) translation scope, text scaling (`100%`/`115%`/`130%`), high-contrast themes, reduced motion toggle, and semantic controls.
- **Security Hardening**: `InputSanitizer` validation and CWE-1236 CSV formula neutralization, salted SHA-256 hashing with constant-time comparison and 5-attempt lockout in `LocalAuthService`, `allowBackup="false"`, and `usesCleartextTraffic="false"`.

## Bug Fixes in Release Preparation (v1.0.0)

- Converted `DroporaApp` to a `StatefulWidget` so fallback ViewModels are created once and disposed cleanly, eliminating `ChangeNotifier` leaks and state resets on parent rebuilds.
- Wired a `TextEditingController` into `ReportsScreen` so **Clear filters** visibly clears the search field along with the ViewModel query.
- Connected 5 remaining hardcoded Quick access tile titles in `HomeScreen` to `AppLocalizations` so Tamil localization applies to all 6 tiles.

## Verification Summary

- `flutter analyze`: `No issues found!`
- `flutter test`: `80/80` passed (unit, widget, and end-to-end integration tests)
- `flutter build web --release`: Succeeded (`Wasm` dry run succeeded; `CupertinoIcons` reduced 99.7%, `MaterialIcons` reduced 99.1%)
- `flutter build apk --release`: Succeeded (`app-release.apk`, 53.5 MB; `CupertinoIcons` reduced 99.7%, `MaterialIcons` reduced 99.1%)

## Pre-Store Release Checklist

Before publishing to Google Play or production web hosting:

- [ ] Replace the default debug signing config in `Source-Code/android/app/build.gradle.kts` with a private production upload keystore (`key.properties`, kept git-ignored).
- [ ] Update `applicationId` / `namespace` from `com.example.dropora` to your final organization domain ID.
- [ ] Add production `google-services.json` (git-ignored) if enabling Firebase Auth in production.
- [ ] Provide a restricted production Google Maps API key via `MAPS_API_KEY` (`android/local.properties`) or `--dart-define=GOOGLE_MAPS_API_KEY=...`.
- [ ] Build an Android App Bundle (`flutter build appbundle --release`) for Google Play upload.
- [ ] Add store listing assets (app icon variants, feature graphic, and screenshots under `assets/screenshots/`).
- [ ] Review privacy policy & data safety declarations for location permissions and optional authentication.

## Known Notes

- The packaged APK `apk/dropora-1.0.0.apk` is signed with the Flutter debug key for internal QA/testing only.
- GitHub emits a non-blocking warning for files over 50 MB (`dropora-1.0.0.apk` is 53.5 MB, well below the 100 MB hard limit). For future releases, consider GitHub Releases attachments or Git LFS for APKs.
- `geolocator_android` emits a standard upstream deprecation compiler note during Gradle builds; it does not affect compilation or runtime behavior.
