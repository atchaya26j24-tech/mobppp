# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [46bd47f] - 2026-12-28 22:12:21 IST

- **Progression**: `f6b12ba` --> `78b2d69` --> `46bd47f`
- **Old Commit Hash**: `f6b12ba`
- **New Commit Hash**: `46bd47f`
- **Timestamp (IST)**: `2026-12-28 22:12:21 IST`
- **Commit Message**: `prompt-25: final APK packaging, documentation and release preparation`

### Progression Summary
Packaged the verified release APK into `apk/dropora-1.0.0.apk` (56,116,794 bytes / 53.5 MB) and generated `apk/SHA256SUMS.txt` (`5E09C9647F2D711033B33AC69365DE8C84117E3BE70BF2402479B981B7B647FA`).
Rewrote root `README.md` with complete Dropora v1.0.0+1 overview, feature inventory, architecture tree, quick-start commands, verification results, and APK installation instructions.
Updated `Source-Code/README.md` and `apk/README.md` with accurate build/checksum/install workflows, and added `RELEASE_NOTES.md` covering v1.0.0 highlights, bug fixes, known notes, and the pre-store release checklist.
Scanned `Source-Code/` to confirm no Firebase configs, API keys, local properties, or signing keystores are tracked.

### Keylogger Report
The newest active session log, setup/keylogger/Windows/logs/2026-12-28__21-11-11.log (last modified at 9:46:23 PM IST), recorded the prompt-22 through prompt-25 requests typed in VS Code alongside non-project system entries (omitted for privacy).
The previous session log, 2026-12-28__15-01-11.log (2,039 bytes, 3:53:08 PM IST), covered earlier prompt-20 and prompt-21 activity.
No source code edits were typed in the log; all APK packaging, checksum generation, documentation updates, and secret scans were performed by the assistant.
All keylogger logs and executables remain unstaged and excluded from Git.

---

## [f6b12ba] - 2026-12-28 22:09:54 IST

- **Progression**: `e741b9b` --> `f27c6b2` --> `f6b12ba`
- **Old Commit Hash**: `e741b9b`
- **New Commit Hash**: `f6b12ba`
- **Timestamp (IST)**: `2026-12-28 22:09:54 IST`
- **Commit Message**: `prompt-24: unit testing, integration testing, bug fixes and final build verification`

### Progression Summary
Added unit tests (`test/unit/core_and_services_test.dart`) covering AppLocalizations (en/ta), AppLocalizationsScope, AppSettings JSON clamping, SyncQueueItem serialization, InventoryItem stock levels, DeliveryShipment progress, CSV formula neutralization in AnalyticsSummary and DeliveryRouteSheet, LocalAuthService isolation/lockout, corrupted cache recovery, and Firebase offline fallback.
Added end-to-end integration tests (`test/integration/dropora_integration_test.dart`) covering onboarding-to-registration-to-sign-out, route planning-to-route-sheet-to-reports, Tamil/accessibility global overrides, and DroporaApp rebuild state preservation.
Fixed 3 real bugs: converted DroporaApp to a StatefulWidget so fallback ViewModels are created once and disposed cleanly (fixing leaks and state resets on rebuild), added a TextEditingController in ReportsScreen so Clear filters clears visible search text, and wired 5 hardcoded Quick access tile titles in HomeScreen to AppLocalizations.
Verified flutter analyze (No issues found!), full test suite (80/80 passed: 79/80 + Flow 3 rerun 4/4), flutter build web --release (Wasm dry run succeeded, built build/web), and flutter build apk --release (built 53.5MB app-release.apk).

### Keylogger Report
The newest active session log, setup/keylogger/Windows/logs/2026-12-28__21-11-11.log (903 bytes, last modified at 9:46:23 PM IST), recorded the prompt-22, prompt-23, and prompt-24 requests typed in VS Code alongside non-project system entries (omitted for privacy).
The previous session log, 2026-12-28__15-01-11.log (2,039 bytes, 3:53:08 PM IST), covered earlier prompt-20 and prompt-21 activity.
No source code edits were typed in the log; all tests, bug fixes, and build verification commands were executed by the assistant.
All keylogger logs and executables remain unstaged and excluded from Git.

---

## [e741b9b] - 2026-12-28 21:37:17 IST

- **Progression**: `a704c8d` --> `7235b76` --> `e741b9b`
- **Old Commit Hash**: `a704c8d`
- **New Commit Hash**: `e741b9b`
- **Timestamp (IST)**: `2026-12-28 21:37:17 IST`
- **Commit Message**: `prompt-23: security improvements and complete UI polishing`

### Progression Summary
Added InputSanitizer (`lib/core/security/input_sanitizer.dart`) for control-character stripping, max-length clamping, strict email validation, password strength checks, CWE-1236 CSV formula neutralization, PII masking, and constant-time equality, wiring CSV sanitization into AnalyticsSummary and DeliveryRouteSheet.
Promoted `crypto` to a direct dependency and hardened LocalAuthService with per-account random-salted SHA-256 password hashes, constant-time comparison, and 5-attempt brute-force lockout (cleared on password reset); disabled cloud backup and cleartext HTTP in AndroidManifest.xml.
Polished HomeScreen by consolidating the 6 quick-access cards into reusable semantic ModuleTileCard widgets under a Quick access header, and added a Security & privacy protections card on ProfileScreen.
Verified with flutter analyze (No issues found!) and flutter test (66/66 tests passed, including new InputSanitizer and lockout tests plus updated offline_sync_screen_test.dart).

### Keylogger Report
The newest file in setup/keylogger/Windows/logs/, 2026-12-28__21-11-11.log, remains 0 bytes with no flushed activity.
The latest non-empty log, 2026-12-28__15-01-11.log (2,039 bytes), was last modified at 3:53:08 PM and reflects earlier prompt-20 and prompt-21 requests.
No new keylogger entries were recorded for the prompt-23 request submitted in chat.
All security utilities, auth hardening, UI polish widgets, and tests were written by the assistant; keylogger logs and executables remain unstaged and excluded from Git.

---

## [a704c8d] - 2026-12-28 21:30:42 IST

- **Progression**: `c2324de` --> `afda6bd` --> `a704c8d`
- **Old Commit Hash**: `c2324de`
- **New Commit Hash**: `a704c8d`
- **Timestamp (IST)**: `2026-12-28 21:30:42 IST`
- **Commit Message**: `prompt-22: English and Tamil localization and accessibility`

### Progression Summary
Added bilingual English (`en`) and Tamil (`ta`) localization in `lib/core/localization/app_localizations.dart` using `AppLocalizationsScope` so `material_ui`'s default delegates remain intact with zero locale warnings.
Added AppSettings (`lib/data/models/app_settings.dart`), persisted SettingsViewModel (`lib/viewmodels/settings_viewmodel.dart`), high-contrast light/dark themes in AppTheme, and AccessibilitySettingsScreen (language switcher, live preview, text scale 100%/115%/130%, high contrast, reduced motion, semantics card, reset).
Wired `/accessibility-settings` in AppRoutes, DroporaApp (applying `textScaler`, `disableAnimations`, and high-contrast themes globally), main.dart, and HomeScreen's quick-access card and bottom navigation labels.
Verified with flutter analyze (No issues found!) and flutter test (61/61 tests passed, including new settings unit and Tamil/accessibility widget tests).

### Keylogger Report
The newest file in setup/keylogger/Windows/logs/, 2026-12-28__21-11-11.log, remains 0 bytes with no flushed activity.
The latest non-empty log, 2026-12-28__15-01-11.log (2,039 bytes), was last modified at 3:53:08 PM and reflects earlier prompt-20 and prompt-21 requests.
No new keylogger entries were recorded for the prompt-22 request submitted in chat.
All Dart localization, theme, settings, UI, and test files were written by the assistant; keylogger logs and executables remain unstaged and excluded from Git.

---

## [c2324de] - 2026-12-28 21:22:53 IST

- **Progression**: `a963251` --> `004b149` --> `c2324de`
- **Old Commit Hash**: `a963251`
- **New Commit Hash**: `c2324de`
- **Timestamp (IST)**: `2026-12-28 21:22:53 IST`
- **Commit Message**: `prompt-21: offline storage and synchronization`

### Progression Summary
Added `shared_preferences` (^2.5.6) to Source-Code/pubspec.yaml and implemented SyncQueueItem (JSON serialization), OfflineCacheStore (`SharedPreferencesCacheStore` for production persistence + `InMemoryCacheStore` for tests), LocalOfflineSyncService, OfflineSyncRepository, and OfflineSyncViewModel.
Built OfflineSyncScreen with an Online/Offline toggle card, last-synced timestamp, Pending/Synced/Failed KPIs, Sync Now, Queue Change, Retry Failed, Clear Synced actions, status filters, and role-gated delete controls.
Wired `/offline-sync` in AppRoutes, DroporaApp, and main.dart, and added a quick-access Offline storage & sync card on HomeScreen's dashboard.
Verified with flutter analyze (No issues found!) and flutter test (58/58 tests passed across full suite + updated offline_sync_screen_test.dart rerun).

### Keylogger Report
The newest file in setup/keylogger/Windows/logs/, 2026-12-28__21-11-11.log, is currently 0 bytes with no flushed activity.
The latest non-empty log, 2026-12-28__15-01-11.log (2,039 bytes), already captured the prompt-21 draft ("offline storage and synchronization") after prompt-20.
Non-project browser sign-in keystrokes remain omitted from this changelog.
All Dart models, cache stores, ViewModels, UI components, and tests were written by the assistant; keylogger logs and executables remain unstaged and excluded from Git.

---

## [a963251] - 2026-12-28 15:56:51 IST

- **Progression**: `4dfb451` --> `eb1c1a3` --> `a963251`
- **Old Commit Hash**: `4dfb451`
- **New Commit Hash**: `a963251`
- **Timestamp (IST)**: `2026-12-28 15:56:51 IST`
- **Commit Message**: `prompt-20: reports, delivery history and analytics`

### Progression Summary
Added DeliveryHistoryStatus, DeliveryHistoryRecord, CategoryBreakdown, and AnalyticsSummary models (`lib/data/models/analytics_report.dart`) with plain-text summary and RFC-4180 CSV export, plus seeded LocalReportsService (6 delivery history records), ReportsRepository, and ReportsViewModel.
Built ReportsScreen featuring Deliveries/On-time/Units/Avg-duration KPI cards, Copy Summary & Copy CSV controls, category distribution progress bars, search, and status filter chips.
Wired `/reports` in AppRoutes, DroporaApp, and main.dart, and added a quick-access Reports & analytics card on HomeScreen's dashboard.
Verified with flutter analyze (No issues found!) and flutter test (55/55 tests passed, including updated dragUntilVisible scrolling in home_dashboard_test.dart and profile_rbac_test.dart).

### Keylogger Report
The newest file, setup/keylogger/Windows/logs/2026-12-28__15-01-11.log (2,039 bytes), records the VS Code prompt-20 request for reports, delivery history, and analytics plus a subsequent prompt-21 draft (offline storage and synchronization).
Non-project browser sign-in keystrokes in the local log are intentionally omitted from this changelog.
All Dart models, services, ViewModels, screen UI, and tests were written by the assistant.
Keylogger logs and executables remain unstaged and excluded from Git.

---

## [4dfb451] - 2026-12-28 15:48:33 IST

- **Progression**: `0af6a2e` --> `3f78960` --> `4dfb451`
- **Old Commit Hash**: `0af6a2e`
- **New Commit Hash**: `4dfb451`
- **Timestamp (IST)**: `2026-12-28 15:48:33 IST`
- **Commit Message**: `prompt-19: emergency information and safety guidelines`

### Progression Summary
Added EmergencyCategory, EmergencyContact, and SafetyGuideline models (`lib/data/models/emergency_info.dart`) along with seeded LocalEmergencyInfoService (5 emergency hotlines and 4 safety guides with 16 actionable steps), EmergencyInfoRepository, and EmergencyInfoViewModel with search, category filters, and checklist progress tracking.
Built EmergencyInfoScreen featuring a safety readiness progress card, Reset control, copyable 24/7 hotline cards with SnackBar feedback, and interactive safety guideline checklists.
Wired `/emergency-info` in AppRoutes, DroporaApp, and main.dart, and added both an AppBar button and a quick-access Emergency & safety card on HomeScreen.
Verified with flutter analyze (No issues found!) and flutter test (52/52 tests passed across the full suite and fixed emergency_info_screen_test.dart rerun).

### Keylogger Report
The newest file, setup/keylogger/Windows/logs/2026-12-28__15-01-11.log (994 bytes), captures the VS Code "continue" commands used to complete prompt-19.
It also shows a draft line for the upcoming prompt-20 request (reports, delivery history, and analytics, not yet applied here).
Non-project browser sign-in keystrokes recorded locally are intentionally omitted from this changelog.
All Dart models, services, ViewModels, screen UI, and tests were written by the assistant; keylogger logs and executables remain unstaged and excluded from Git.

---

## [0af6a2e] - 2026-12-28 15:00:53 IST

- **Progression**: `24b8f3c` --> `ed53a87` --> `0af6a2e`
- **Old Commit Hash**: `24b8f3c`
- **New Commit Hash**: `0af6a2e`
- **Timestamp (IST)**: `2026-12-28 15:00:53 IST`
- **Commit Message**: `prompt-18: delivery tracking and status management`

### Progression Summary
Added TrackingStage (dispatched, inTransit, arrived, delivered, delayed), DeliveryEvent, and DeliveryShipment models along with seeded LocalDeliveryTrackingService (3 shipments with event histories), DeliveryTrackingRepository, and DeliveryTrackingViewModel.
Built DeliveryTrackingCard (progress bar, ETA, expandable timeline, role-gated status transition controls, Admin-only delete), CreateShipmentSheet modal form, and DeliveryTrackingScreen with Active/Delivered/Delayed KPIs, search, and stage filter chips.
Wired `/delivery-tracking` in AppRoutes, DroporaApp, and main.dart, and added a quick-access Delivery tracking card on HomeScreen's dashboard.
Verified with flutter analyze (No issues found!) and flutter test (49/49 tests passed, including new DeliveryTrackingViewModel unit tests and DeliveryTrackingScreen RBAC widget tests).

### Keylogger Report
The newest file in setup/keylogger/Windows/logs/, 2026-12-28__14-28-43.log (1 byte), remains empty since 2:28:43 PM.
The latest active log, 2026-12-28__13-01-44.log (273 bytes), was last modified at 1:08:13 PM and reflects earlier prompt-13 and prompt-14 requests.
No new keylogger entries were recorded or flushed for the prompt-18 request submitted in chat.
All delivery tracking models, services, ViewModels, UI components, and tests were written by the assistant; keylogger logs and executables remain unstaged and excluded from Git.

---

## [24b8f3c] - 2026-12-28 14:55:38 IST

- **Progression**: `21ab591` --> `26b44fd` --> `24b8f3c`
- **Old Commit Hash**: `21ab591`
- **New Commit Hash**: `24b8f3c`
- **Timestamp (IST)**: `2026-12-28 14:55:38 IST`
- **Commit Message**: `prompt-17: PDF export, download and sharing`

### Progression Summary
Added `pdf` (^3.14.0) and `printing` (^6.0.0) to Source-Code/pubspec.yaml and implemented RouteSheetPdfGenerator (`lib/core/utils/route_sheet_pdf_generator.dart`) to render A4 delivery manifests with metadata header, stops table, pagination footer, and signature line.
Added PdfExportService and PrintingPdfExportService (`lib/data/services/pdf_export_service.dart`) for cross-platform PDF print/download (`Printing.layoutPdf`) and sharing (`Printing.sharePdf`).
Updated RouteSheetScreen with Download PDF and Share PDF buttons (plus AppBar share icon), busy loading states, error handling, and `clearSnackBars()` for immediate status feedback.
Verified with flutter analyze (No issues found!) and flutter test (46/46 tests passed across full suite + updated route_sheet_screen_test.dart).

### Keylogger Report
The newest file in setup/keylogger/Windows/logs/, 2026-12-28__14-28-43.log (1 byte), remains empty since 2:28:43 PM.
The latest active log, 2026-12-28__13-01-44.log (273 bytes), was last modified at 1:08:13 PM and reflects earlier prompt-13 and prompt-14 requests.
No new keylogger entries were recorded or flushed for the prompt-17 request submitted in chat.
All PDF generator utilities, export services, UI updates, and tests were written by the assistant; keylogger logs and executables remain unstaged and excluded from Git.

---

## [21ab591] - 2026-12-28 14:51:02 IST

- **Progression**: `d345c41` --> `0927ae5` --> `21ab591`
- **Old Commit Hash**: `d345c41`
- **New Commit Hash**: `21ab591`
- **Timestamp (IST)**: `2026-12-28 14:51:02 IST`
- **Commit Message**: `prompt-16: relief delivery route sheet generation`

### Progression Summary
Added RouteSheetEntry and DeliveryRouteSheet models (`lib/data/models/route_sheet.dart`) supporting printable plain-text manifest output (`toPlainText()`) and RFC-4180 escaped CSV export (`toCsv()`).
Implemented RouteSheetGenerator (`lib/core/utils/route_sheet_generator.dart`) computing sheet ID, timestamp, leg/cumulative distances, compass bearings, ETA, and delivered/remaining stop counts, exposed via `RoutePlanningViewModel.buildRouteSheet()`.
Built RouteSheetScreen with header summary card, Stops/Distance/ETA KPIs, numbered manifest stop cards, Plain Text / CSV export preview toggle, and Clipboard copy with SnackBar feedback, wired to `/route-sheet` from RoutePlanningScreen's AppBar.
Verified with flutter analyze (No issues found!) and flutter test (44/44 tests passed, including new generator unit tests and RouteSheetScreen widget test).

### Keylogger Report
The newest file in setup/keylogger/Windows/logs/, 2026-12-28__14-28-43.log (1 byte), remains empty since 2:28:43 PM.
The latest active log, 2026-12-28__13-01-44.log (273 bytes), was last modified at 1:08:13 PM and reflects earlier prompt-13 and prompt-14 requests.
No new keylogger entries were recorded or flushed for the prompt-16 request submitted in chat.
All route sheet models, generator utilities, screen UI, and tests were written by the assistant; keylogger logs and executables remain unstaged and excluded from Git.

---

## [d345c41] - 2026-12-28 14:46:52 IST

- **Progression**: `2e8da6e` --> `0c24913` --> `d345c41`
- **Old Commit Hash**: `2e8da6e`
- **New Commit Hash**: `d345c41`
- **Timestamp (IST)**: `2026-12-28 14:46:52 IST`
- **Commit Message**: `prompt-15: smart route ordering and distance calculations`

### Progression Summary
Added GeoDistance (`lib/core/utils/geo_distance.dart`) with Haversine distance, forward bearing azimuth, 8-point compass direction, m/km formatting, and ETA estimation, plus RouteOptimizer (`lib/core/utils/route_optimizer.dart`) supporting Smart 2-Opt, Nearest Neighbor, and Priority-First ordering with leg distances and distance/percentage savings.
Extended DeliveryStop with StopPriority (normal, high, critical), updated sample route stops, and refactored RoutePlanningViewModel to expose selectedStrategy, lastOptimization, legDistancesKm, and bearingFromPrevious().
Upgraded RoutePlanningScreen with optimization strategy ChoiceChips, a savings confirmation banner, Origin/leg-distance + compass bearing badges, and priority badges.
Verified with flutter analyze (No issues found!) and flutter test (41/41 tests passed, including new GeoDistance & RouteOptimizer unit tests).

### Keylogger Report
The newest file in setup/keylogger/Windows/logs/, 2026-12-28__14-28-43.log (1 byte), contains no recorded activity yet.
The latest active log, 2026-12-28__13-01-44.log (273 bytes), was last modified at 1:08:13 PM and reflects earlier prompt-13 and prompt-14 requests.
No new keylogger entries were recorded or flushed for the prompt-15 request submitted in chat.
All utility classes, ViewModel updates, UI changes, and tests were written by the assistant; keylogger logs and executables remain unstaged and excluded from Git.

---

## [2e8da6e] - 2026-12-28 14:29:40 IST

- **Progression**: `67449fa` --> `033fb28` --> `2e8da6e`
- **Old Commit Hash**: `67449fa`
- **New Commit Hash**: `2e8da6e`
- **Timestamp (IST)**: `2026-12-28 14:29:40 IST`
- **Commit Message**: `prompt-14: route planning and multiple delivery stops`

### Progression Summary
Added DeliveryStop, StopStatus (pending, enRoute, delivered, skipped), and DeliveryRouteMeta models along with seeded LocalRoutePlanningService (4-stop relief loop), RoutePlanningRepository, and RoutePlanningViewModel.
Implemented real Haversine distance calculations across consecutive stops, ETA estimation, stop reordering (`moveStop`), status updates, stop addition/removal, and nearest-neighbor `optimizeStopOrder()` preserving stop 0 as origin.
Built AddDeliveryStopSheet (with coordinate validation) and RoutePlanningScreen (route summary card, progress bar, Stops/Delivered/Distance KPIs, Optimize action, role-gated controls), and wired `/route-planner` from ReliefMapScreen's AppBar.
Verified with flutter analyze (No issues found!) and flutter test (37/37 tests passed, including new RoutePlanningViewModel unit tests and RoutePlanningScreen widget tests).

### Keylogger Report
The newest file, setup/keylogger/Windows/logs/2026-12-28__14-28-43.log (1 byte), contains no recorded activity yet.
The latest active log, setup/keylogger/Windows/logs/2026-12-28__13-01-44.log (273 bytes), directly matches both the prompt-13 GPS request and the prompt-14 route planning request.
All new Dart models, services, ViewModels, screens, and tests were written by the assistant after those prompts.
Keylogger logs and executables remain unstaged and excluded from Git.

---

## [67449fa] - 2026-12-28 14:25:30 IST

- **Progression**: `8598623` --> `258a6e3` --> `67449fa`
- **Old Commit Hash**: `8598623`
- **New Commit Hash**: `67449fa`
- **Timestamp (IST)**: `2026-12-28 14:25:30 IST`
- **Commit Message**: `prompt-13: location permissions and GPS services`

### Progression Summary
Added `geolocator` (^14.2.0) to Source-Code/pubspec.yaml and implemented DeviceLocation, LocationAccessState (unknown, serviceDisabled, permissionDenied, permissionDeniedForever, granted), GpsLocationService/GeolocatorGpsService, DeviceGpsLocationRepository, and LocationViewModel.
Built LocationSettingsScreen displaying GPS status badges, last recorded coordinates/accuracy, permission request & refresh controls, and conditional shortcuts to open device location or app settings.
Wired `/location-settings` in AppRoutes, DroporaApp, and main.dart, and added a GPS & permissions icon button in ReliefMapScreen's AppBar.
Verified with flutter analyze (No issues found!) and flutter test (34/34 tests passed after removing an invalid `const` in location_settings_screen_test.dart).

### Keylogger Report
The newest file in setup/keylogger/Windows/logs/, 2026-12-28__13-01-44.log (1 byte), contains no recorded activity.
The latest active log, 2026-12-28__12-31-12.log (565 bytes), was last updated at 12:55:49 PM and reflects the earlier prompt-12 request only.
No new keylogger entries were captured for the prompt-13 request; all Dart code and tests were written by the assistant.
Keylogger logs and executables remain unstaged and excluded from Git.

---

## [8598623] - 2026-12-28 13:02:26 IST

- **Progression**: `926bd88` --> `cae463f` --> `8598623`
- **Old Commit Hash**: `926bd88`
- **New Commit Hash**: `8598623`
- **Timestamp (IST)**: `2026-12-28 13:02:26 IST`
- **Commit Message**: `prompt-12: Google Maps integration`

### Progression Summary
Added `google_maps_flutter` (^2.20.1) to Source-Code/pubspec.yaml and created GoogleMapsConfig (`--dart-define=GOOGLE_MAPS_API_KEY=...`) alongside Android location permissions and a safe `MAPS_API_KEY` manifest placeholder loaded from local.properties or environment variables.
Added the ReliefLocation domain model (ReliefSiteType: request, depot, shelter, team), seeded LocalReliefLocationService (5 sites), ReliefLocationRepository, and ReliefMapViewModel with type filtering, pin selection, and field pin creation.
Built ReliefMapScreen supporting live GoogleMap markers when configured and an interactive Offline Map Preview canvas when unconfigured, wired `/map` and HomeScreen's AppBar map button, and added Source-Code/GOOGLE_MAPS_SETUP.md.
Verified with flutter analyze (No issues found!) and flutter test (31/31 tests passed after moving Add pin dialog controllers into a StatefulWidget for clean disposal).

### Keylogger Report
The newest file, setup/keylogger/Windows/logs/2026-12-28__13-01-44.log (1 byte), contains no activity yet.
The latest active log, setup/keylogger/Windows/logs/2026-12-28__12-31-12.log (565 bytes), matches the VS Code prompt-12 request for Google Maps integration and pushing to GitHub.
All Dart code, Gradle/Manifest hooks, setup documentation, and tests were written by the assistant; no API keys or secrets were added.
Non-project browser sign-in keystrokes remain omitted from this changelog, and keylogger logs/binaries stay unstaged and excluded from Git.

---

## [926bd88] - 2026-12-28 12:53:04 IST

- **Progression**: `2be55a8` --> `91c787a` --> `926bd88`
- **Old Commit Hash**: `2be55a8`
- **New Commit Hash**: `926bd88`
- **Timestamp (IST)**: `2026-12-28 12:53:04 IST`
- **Commit Message**: `prompt-11: volunteer management`

### Progression Summary
Added the Volunteer domain model (VolunteerStatus, initials, copyWith) reusing ReliefCategory for skills, plus offline-first VolunteerService (seeded with 4 volunteers), VolunteerRepository, and VolunteerViewModel with live metrics, status/search filters, add, status update, mission logging, and delete.
Built VolunteerCard (initials avatar, status/skill/mission badges, role-gated status actions, Admin-only Log Mission and remove controls), AddVolunteerSheet modal form with validation, and VolunteersScreen with KPI cards (Total, Available, Assigned).
Wired `/volunteers` in AppRoutes, DroporaApp, and main.dart, and added a Volunteers button in HomeScreen's AppBar plus a quick-access Volunteer team card on the dashboard.
Verified with flutter analyze (No issues found!) and flutter test (28/28 tests passed, including new VolunteerViewModel unit tests and VolunteersScreen RBAC widget tests).

### Keylogger Report
The newest file, setup/keylogger/Windows/logs/2026-12-28__12-31-12.log (381 bytes), records the VS Code "continue" message used to finish prompt-11.
Non-project browser sign-in keystrokes captured in the local log are intentionally omitted from this changelog.
All volunteer models, services, ViewModels, UI components, and tests were written by the assistant.
Keylogger logs and executables remain unstaged and excluded from Git.

---

## [2be55a8] - 2026-12-28 11:31:46 IST

- **Progression**: `cecbdc6` --> `9996756` --> `2be55a8`
- **Old Commit Hash**: `cecbdc6`
- **New Commit Hash**: `2be55a8`
- **Timestamp (IST)**: `2026-12-28 11:31:46 IST`
- **Commit Message**: `prompt-10: relief resources and inventory management`

### Progression Summary
Added the InventoryItem domain model with StockLevel classification (outOfStock, low, adequate) reusing ReliefCategory, plus offline-first InventoryService (seeded with 4 supply records), InventoryRepository, and InventoryViewModel with KPI metrics, stock adjustment clamped at zero, low-stock/category/search filters, and delete.
Built InventoryItemCard (stock badges, Member/Admin +/- adjustment controls, Admin-only delete), AddInventoryItemSheet modal form with validation, and InventoryScreen with KPI summary cards (Supplies, Units, Alerts).
Wired `/inventory` and refactored HomeScreen's NavigationBar into a clean dynamic 5-tab layout (Home, Relief, Inventory, UI Kit, Profile) passing InventoryViewModel from main.dart and DroporaApp.
Verified with flutter analyze (No issues found!) and flutter test (25/25 tests passed, including new InventoryViewModel unit tests and RBAC widget tests).

### Keylogger Report
The newest file in setup/keylogger/Windows/logs/, 2026-12-28__11-00-03.log (154 bytes), remains unchanged since 11:04:46 AM and contains only earlier prompt-5/prompt-6 text.
No new keylogger entries were recorded or flushed for the prompt-10 request submitted in chat.
All inventory models, services, ViewModels, UI components, and tests were written by the assistant.
Keylogger logs and executables remain unstaged and excluded from Git.

---

## [cecbdc6] - 2026-12-28 11:28:19 IST

- **Progression**: `20c0681` --> `6ad2f81` --> `cecbdc6`
- **Old Commit Hash**: `20c0681`
- **New Commit Hash**: `cecbdc6`
- **Timestamp (IST)**: `2026-12-28 11:28:19 IST`
- **Commit Message**: `prompt-9: relief request management`

### Progression Summary
Added the ReliefRequest domain model (ReliefCategory, ReliefUrgency, ReliefStatus) along with offline-first ReliefRequestService (seeded with 3 realistic samples), ReliefRequestRepository, and ReliefRequestViewModel with live metrics, search, status filters, create, status updates, and delete.
Built ReliefRequestCard (role-gated Admin Start/Fulfill/Reject/Delete controls), CreateReliefRequestSheet modal form with validation, and ReliefRequestsScreen with KPI cards (Pending, Active, People).
Wired `/relief-requests` and added a Relief destination to HomeScreen's NavigationBar (Home, Relief, UI Kit, Profile), passing the ViewModel from main.dart and DroporaApp.
Verified with flutter analyze (No issues found!) and flutter test (22/22 tests passed, including new ReliefRequestViewModel unit tests and RBAC widget tests).

### Keylogger Report
The newest file in setup/keylogger/Windows/logs/, 2026-12-28__11-00-03.log (154 bytes), remains unchanged since 11:04:46 AM and contains only earlier prompt-5/prompt-6 lines.
No new keylogger entries were recorded or flushed for the prompt-9 request submitted in chat.
All relief request models, services, ViewModels, UI components, and tests were written by the assistant.
Keylogger logs and executables remain unstaged and excluded from Git.

---

## [20c0681] - 2026-12-28 11:24:36 IST

- **Progression**: `f2833c4` --> `330b1d4` --> `20c0681`
- **Old Commit Hash**: `f2833c4`
- **New Commit Hash**: `20c0681`
- **Timestamp (IST)**: `2026-12-28 11:24:36 IST`
- **Commit Message**: `prompt-8: Home dashboard implementation`

### Progression Summary
Extended DropItem with category and ItemPriority (low, medium, high) and upgraded HomeViewModel with live dashboard metrics (total, active, completed, completionRate), search/status filtering, clearCompleted(), and monotonic unique item IDs.
Added reusable MetricStatCard and AddItemSheet modal bottom sheet widgets, and upgraded DropItemCard with category and priority status badges.
Rebuilt HomeScreen's Home tab as a full dashboard featuring a personalized greeting & progress hero card, KPI summary row, live search input, All/Active/Done filter chips, admin Clear done action, and empty/filtered-empty states.
Verified with flutter analyze (No issues found!) and flutter test (19/19 tests passed, including new dashboard unit and widget tests).

### Keylogger Report
The newest file in setup/keylogger/Windows/logs/, 2026-12-28__11-00-03.log (154 bytes), remains unchanged since 11:04:46 AM and contains only earlier prompt-5/prompt-6 text.
No new keylogger entries were recorded or flushed for the prompt-8 request submitted in chat.
All dashboard widgets, ViewModel logic, and tests were written by the assistant.
Keylogger logs and executables remain unstaged and excluded from Git.

---

## [f2833c4] - 2026-12-28 11:17:51 IST

- **Progression**: `44bbaec` --> `13c1796` --> `f2833c4`
- **Old Commit Hash**: `44bbaec`
- **New Commit Hash**: `f2833c4`
- **Timestamp (IST)**: `2026-12-28 11:17:51 IST`
- **Commit Message**: `prompt-7: user profile and role-based access`

### Progression Summary
Added the UserRole enum (guest, member, admin) with explicit RBAC permission checks and extended AuthUser with role, bio, phone, initials, and copyWith.
Extended AuthService, LocalAuthService, FirebaseAuthService, AuthRepository, and AuthViewModel with updateProfile() and role preview switching, plus a new ProfileViewModel and deleteItem() on HomeViewModel.
Built ProfileScreen (avatar card, role switcher, live permissions matrix, editable profile form, session button), registered `/profile`, added the Profile tab in HomeScreen, and gated Create/Delete actions by role in HomeScreen and DropItemCard.
Verified with flutter analyze (No issues found!) and flutter test (17/17 tests passed, including new ProfileViewModel RBAC unit tests and Home/Profile widget tests).

### Keylogger Report
The newest file in setup/keylogger/Windows/logs/, 2026-12-28__11-00-03.log (154 bytes), was last modified at 11:04:46 AM and contains the earlier prompt-5/prompt-6 lines only.
No new keylogger entries were recorded or flushed for the prompt-7 request submitted in chat.
All new Dart models, ViewModels, screens, and tests were written by the assistant.
Keylogger logs and executables remain unstaged and excluded from Git.

---

## [44bbaec] - 2026-12-28 11:12:04 IST

- **Progression**: `1cad895` --> `b7ba256` --> `44bbaec`
- **Old Commit Hash**: `1cad895`
- **New Commit Hash**: `44bbaec`
- **Timestamp (IST)**: `2026-12-28 11:12:04 IST`
- **Commit Message**: `prompt-6: Firebase Authentication integration`

### Progression Summary
Added `firebase_core` (^5.3.0) and `firebase_auth` (^7.2.0) to Source-Code/pubspec.yaml and implemented FirebaseAuthService (sign in, sign up with displayName, password reset, sign out, authStateChanges, user mapping, and error-code mapping).
Added bootstrapAuthService() in lib/core/config/firebase_bootstrap.dart to initialize Firebase when configured and fall back safely to LocalAuthService when unconfigured, surfacing the active mode badge on LoginScreen.
Declared the Google Services Gradle plugin conditionally in Android Gradle (applied only if google-services.json exists), ignored Firebase config files in .gitignore, and added Source-Code/FIREBASE_SETUP.md.
Verified with flutter analyze (No issues found!) and flutter test (14/14 tests passed, including new FirebaseAuthService error-mapping and bootstrap fallback tests).

### Keylogger Report
The newest log, setup/keylogger/Windows/logs/2026-12-28__11-00-03.log (154 bytes), matches the prompt-6 request for Firebase Authentication integration following prompt-5.
All Firebase service, bootstrap, Gradle, documentation, and test files were written by the assistant after that prompt; no Firebase secrets or API keys were added.
Because no new log lines were flushed after 11:04:46 AM, the push request itself is not yet reflected in the newest file.
Keylogger logs and binaries remain unstaged and excluded from Git.

---

## [1cad895] - 2026-12-28 11:08:55 IST

- **Progression**: `53d3606` --> `6270839` --> `1cad895`
- **Old Commit Hash**: `53d3606`
- **New Commit Hash**: `1cad895`
- **Timestamp (IST)**: `2026-12-28 11:08:55 IST`
- **Commit Message**: `prompt-5: authentication screens and navigation`

### Progression Summary
Added the offline-first authentication data and ViewModel layers: AuthUser, AuthService/LocalAuthService, AuthRepository/LocalAuthRepository, and AuthViewModel with input validation and state messages.
Built LoginScreen, RegisterScreen, and ForgotPasswordScreen using shared Dropora components, plus password visibility toggles and a Continue as guest path.
Extended AppRoutes (`/login`, `/register`, `/forgot-password`), routed onboarding completion to LoginScreen, added sign-in/sign-out controls on HomeScreen, and fixed deep initial-route mounting in DroporaApp via onGenerateInitialRoutes.
Verified with flutter analyze (No issues found!) and flutter test (12/12 tests passed).

### Keylogger Report
The newest log, setup/keylogger/Windows/logs/2026-12-28__11-00-03.log (154 bytes), records the tail of the prompt-5 authentication request and the follow-up prompt-6 request for Firebase Authentication integration.
All Dart files and tests were created by the assistant after prompt-5 was submitted.
The earlier log (2026-12-28__10-37-36.log) was not modified further, and non-project content remains omitted.
Keylogger logs and executables remain unstaged and excluded from Git.

---

## [53d3606] - 2026-12-28 11:02:41 IST

- **Progression**: `2f8c95d` --> `07bf3aa` --> `53d3606`
- **Old Commit Hash**: `2f8c95d`
- **New Commit Hash**: `53d3606`
- **Timestamp (IST)**: `2026-12-28 11:02:41 IST`
- **Commit Message**: `prompt-4: app logo, splash screen and onboarding`

### Progression Summary
Added the vector DroporaLogo brand mark (gradient squircle with teardrop glyph and optional wordmark) and displayed it across the splash screen, onboarding header, and HomeScreen app bar.
Implemented the animated SplashScreen and 3-slide OnboardingScreen backed by OnboardingPageData and OnboardingViewModel (PageView, Skip, Back, Next, Get Started).
Updated AppRoutes (splash `/`, onboarding `/onboarding`, home `/home`), wired the launch flow in DroporaApp and main.dart, and added light/dark Android launch background colors in launch_background.xml.
Verified with flutter analyze (No issues found!) and flutter test (8/8 tests passed, including new onboarding ViewModel and splash/onboarding widget tests).

### Keylogger Report
The newest file, setup/keylogger/Windows/logs/2026-12-28__11-00-03.log (1 byte), contains no meaningful activity.
The latest active log, setup/keylogger/Windows/logs/2026-12-28__10-37-36.log (1,669 bytes), records the VS Code prompt-4 request for app logo, splash screen, onboarding, and pushing to GitHub.
All new Dart, XML, and test files were generated by the assistant after that prompt.
Non-project browser activity in the local log is intentionally omitted; keylogger logs and binaries remain unstaged and excluded from Git.

---

## [2f8c95d] - 2026-12-28 10:59:34 IST

- **Progression**: `ae0c10b` --> `a8e223b` --> `2f8c95d`
- **Old Commit Hash**: `ae0c10b`
- **New Commit Hash**: `2f8c95d`
- **Timestamp (IST)**: `2026-12-28 10:59:34 IST`
- **Commit Message**: `prompt-3: theme, colors, typography and reusable UI components`

### Progression Summary
Added the Material 3 light and dark design system tokens under Source-Code/lib/core/theme/ (app_colors.dart, app_spacing.dart, app_typography.dart, and updated app_theme.dart).
Created reusable UI widgets under Source-Code/lib/views/widgets/: PrimaryButton, AppTextField, SectionHeader, StatusBadge, EmptyStateView, and upgraded DropItemCard.
Wired the shared theme and widgets into HomeScreen with a Home tab and a UI Kit showcase tab.
Verified with flutter analyze (No issues found!) and flutter test (4/4 tests passed, including new dark-theme widget tests).

### Keylogger Report
The newest log, setup/keylogger/Windows/logs/2026-12-28__10-37-36.log (1,546 bytes), captures typing the prompt-3 request for theme, colors, typography, and reusable UI components in VS Code.
It also captures typing the follow-up prompt-4 request for app logo, splash screen, onboarding, and pushing to GitHub.
All Dart code and widget tests were created by the assistant after those prompts.
Non-project browser activity in the local log is intentionally omitted; keylogger logs and binaries remain unstaged and excluded from Git.

---

## [ae0c10b] - 2026-12-28 10:48:34 IST

- **Progression**: `bb15b04` --> `dbd6849` --> `ae0c10b`
- **Old Commit Hash**: `bb15b04`
- **New Commit Hash**: `ae0c10b`
- **Timestamp (IST)**: `2026-12-28 10:48:34 IST`
- **Commit Message**: `prompt-2: MVVM architecture and package structure`

### Progression Summary
Added the Dropora MVVM architecture and package structure under Source-Code/lib/ across core/ (constants, routes, theme), data/ (models, services, repositories), viewmodels/, and views/ (screens, widgets).
Replaced the default counter template in main.dart and app.dart with DroporaApp, Material 3 light/dark themes, named routing, and a bottom NavigationBar scaffold driven by HomeViewModel (ChangeNotifier + ListenableBuilder).
Added an offline-first LocalStorageService abstraction with an in-memory default implementation behind LocalDropRepository.
Verified with flutter analyze (No issues found!) and flutter test (3/3 tests passed, including new HomeViewModel unit tests and updated widget smoke test).

### Keylogger Report
The newest log, setup/keylogger/Windows/logs/2026-12-28__10-37-36.log (615 bytes), directly matches both prompts submitted in this session.
It records typing "prompt -1 :Initial Android project setup and Gradle configuration and push it into github" and "prompt -2 :MVVM architecture and package structure and push it into github" in VS Code.
It also contains a subsequent line preparing a future prompt-3 request for theme, colors, typography, and reusable UI components (not yet applied here).
All Dart code was generated by the assistant after those prompts; keylogger logs and binaries remain unstaged and excluded from Git.

---

## [bb15b04] - 2026-12-28 10:44:39 IST

- **Progression**: `84c9370` --> `bb15b04`
- **Old Commit Hash**: `84c9370`
- **New Commit Hash**: `bb15b04`
- **Timestamp (IST)**: `2026-12-28 10:44:39 IST`
- **Commit Message**: `prompt-1: initial Android project setup and Gradle configuration`

### Progression Summary
Merged origin/main (9a1aadc) with unrelated history into local main as 84c9370 while keeping the local README.md so pushes can fast-forward without force-pushing.
Scaffolded the Dropora Flutter app (com.example.dropora, android and web platforms) inside Source-Code/ with 33 tracked files and preserved Source-Code/README.md.
Configured Kotlin DSL Gradle (Gradle 9.5.0, AGP 9.3.1, Kotlin 2.4.20, Java 17, AndroidX enabled) and set the Android app label to Dropora in AndroidManifest.xml.
Kept android/local.properties, build junk, IDE files, and untracked keylogger artifacts out of the commit.

### Keylogger Report
The newest file in setup/keylogger/Windows/logs/, 2026-12-28__10-37-36.log, is currently 0 bytes with no recorded keystrokes.
The newest non-empty log, 2026-12-28__10-01-22.log (1,154 bytes), captures the earlier remote setup, Prompt 1 baseline commit, and the "inital Dropora project upload" commit plus push attempts.
Because this Flutter scaffolding and Gradle setup were executed directly by the assistant, those changes are not logged in the keylogger file.
Keylogger logs and executables remain unstaged and excluded from this commit.

---

## [28d3e91] - 2026-12-28 10:12:01 IST

- **Progression**: `050b375` --> `28d3e91`
- **Old Commit Hash**: `050b375`
- **New Commit Hash**: `28d3e91`
- **Timestamp (IST)**: `2026-12-28 10:12:01 IST`
- **Commit Message**: `prompt1`

### Progression Summary
Completed the Step 1 template audit across Source-Code/, apk/, assets/, and setup/ without modifying project source files.
Committed the three pre-staged keylogger files: setup/keylogger/Windows/klog_main.exe (141,762 bytes) and two session logs (2026-12-28__09-50-01.log and 2026-12-28__10-01-22.log).
Left subsequent unstaged edits to setup/keylogger/Windows/logs/2026-12-28__10-01-22.log out of this commit.
Python was missing from PATH (only the Microsoft Store stub), so this changelog entry was recorded directly following SKILL.md.

### Keylogger Report
The newest log, setup/keylogger/Windows/logs/2026-12-28__10-01-22.log (326 bytes), captures the session behind this baseline commit.
It records setting and verifying the Git remote origin, running git add ., and checking git status before the audit.
It also logs pasting the Step 1 prompt in VS Code (PROMPT.md - mob-App) and replying with "commit these files", "yes", "prompt1 as commit message", and "yes".
Only the initial line of 2026-12-28__10-01-22.log was staged in 28d3e91; the rest of the active log remains unstaged on disk.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
