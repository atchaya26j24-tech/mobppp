# Dropora (`v1.0.0+1`)

Offline-first emergency relief coordination and delivery workspace built with **Flutter** (`material_ui`) using **MVVM architecture** for Android and Web.

## Features

- **Onboarding & Authentication**: Splash screen, interactive onboarding, login, registration, password reset, guest preview, and optional Firebase Authentication (`LocalAuthService` fallback when unconfigured).
- **Role-Based Access Control (RBAC)**: Guest (read-only), Member (create/manage operational records), and Admin (full delete/management privileges) enforced across screens and profiles.
- **Relief Operations**:
  - Relief request management with categories, urgency, status tracking, and beneficiary counts.
  - Relief resources & inventory tracking with stock-level alerts (`Out of stock`, `Low stock`, `In stock`).
  - Volunteer management with assignments and mission counts.
- **Maps, GPS & Route Optimization**:
  - Google Maps integration with safe offline fallback when no API key is configured.
  - Location permissions & GPS services via `geolocator`.
  - Multi-stop route planning with Haversine distances, bearings, and **Smart 2-Opt**, **Nearest Neighbor**, and **Priority-First** ordering.
  - Relief delivery route sheet generation with RFC-4180 CSV export, plain-text manifests, and printable/shareable **PDF** export (`pdf` + `printing`).
- **Delivery Tracking & Safety**:
  - End-to-end delivery stage tracking (`Dispatched` → `In Transit` / `Delayed` → `Arrived` → `Delivered`) with event timelines.
  - Emergency contacts, disaster safety guidelines, and readiness checklists.
- **Reports & Offline Sync**:
  - Delivery history, category breakdowns, on-time rate metrics, search/filter with synchronized reset, plain-text summary, and CSV export.
  - Offline sync queue persisted with `SharedPreferences` (retry, sync state tracking, and safe recovery from corrupted cache data).
- **Localization & Accessibility**:
  - Bilingual **English (`en`)** and **Tamil (`ta` — தமிழ்)** interface via `AppLocalizationsScope`.
  - Text scaling (`100%` / `115%` / `130%`), high-contrast light/dark themes, reduced motion toggle, and semantic labels.
- **Security Hardening**:
  - `InputSanitizer` (control-character stripping, max length, email validation, password-strength checks, CWE-1236 CSV formula neutralization, PII masking, constant-time equality).
  - Per-account random-salted SHA-256 hashing and 5-attempt brute-force lockout in `LocalAuthService`.
  - `android:allowBackup="false"` and `android:usesCleartextTraffic="false"` in `AndroidManifest.xml`.

## Project Structure

```text
Common-Template/
├── Source-Code/
│   ├── android/                 # Kotlin DSL Gradle config (minSdk from Flutter, target/compile SDK, Java 17)
│   ├── lib/
│   │   ├── core/                # config, constants, localization, routes, security, theme, utils
│   │   ├── data/                # models, services, repositories
│   │   ├── viewmodels/          # ChangeNotifier ViewModels (15 modules)
│   │   ├── views/               # screens and reusable Material 3 widgets
│   │   ├── app.dart             # Stateful DroporaApp root (owned ViewModel lifecycle)
│   │   └── main.dart            # App bootstrap and dependency wiring
│   ├── test/                    # Unit, widget, and end-to-end integration tests (80 tests)
│   ├── FIREBASE_SETUP.md        # Optional Firebase configuration guide
│   └── GOOGLE_MAPS_SETUP.md     # Optional Google Maps API key guide
├── apk/
│   ├── dropora-1.0.0.apk        # Release APK (53.5 MB, debug-signed for distribution/testing)
│   ├── SHA256SUMS.txt           # Integrity checksum for the packaged APK
│   └── README.md                # APK install and rebuild instructions
├── assets/                      # Static media / screenshots
├── RELEASE_NOTES.md             # Release notes and pre-store checklist for v1.0.0
└── CHANGELOG.md                 # Commit-by-commit progression changelog
```

## Quick Start

Run all Flutter commands from `Source-Code/`:

```powershell
cd Source-Code
flutter pub get
flutter run -d chrome --web-port=8080   # Run on Web
flutter run                             # Run on connected Android device/emulator
```

Optional runtime Google Maps key (never commit keys):

```powershell
flutter run --dart-define=GOOGLE_MAPS_API_KEY=YOUR_KEY
```

See [FIREBASE_SETUP.md](Source-Code/FIREBASE_SETUP.md) and [GOOGLE_MAPS_SETUP.md](Source-Code/GOOGLE_MAPS_SETUP.md) for optional cloud service setup.

## Verification & Release Builds

```powershell
cd Source-Code
flutter analyze
flutter test
flutter build web --release
flutter build apk --release
```

Latest verified results for **v1.0.0+1**:
- `flutter analyze`: `No issues found!`
- `flutter test`: `80/80` passed (unit, widget, and end-to-end integration tests)
- `flutter build web --release`: Succeeded (`Wasm` dry run passed, output in `Source-Code/build/web`)
- `flutter build apk --release`: Succeeded (`apk/dropora-1.0.0.apk`, `56,116,794` bytes / `53.5 MB`)

## Release Artifact

- **File**: `apk/dropora-1.0.0.apk`
- **Version**: `1.0.0+1` (`com.example.dropora`)
- **SHA-256**: `5E09C9647F2D711033B33AC69365DE8C84117E3BE70BF2402479B981B7B647FA`
- **Install**: `adb install -r apk/dropora-1.0.0.apk`

> **Note:** Release APKs are currently signed with Flutter's debug signing config for testing and verification. Configure a production keystore and rename `applicationId` before publishing to Google Play. See [RELEASE_NOTES.md](RELEASE_NOTES.md) for the full release checklist.
