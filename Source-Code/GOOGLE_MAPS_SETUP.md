# Google Maps Setup (Dropora)

`google_maps_flutter` is integrated into `lib/views/screens/relief_map_screen.dart`
and wired to the `/map` route.

Without an API key, Dropora safely shows an interactive **Offline Map Preview**
with clickable relief site markers and category filters so development and tests
work without committing secrets.

## Enable Live Google Maps Tiles

1. Enable **Maps SDK for Android** (and **Maps JavaScript API** for web) in
   [Google Cloud Console](https://console.cloud.google.com/).
2. Create an API key restricted to your app package (`com.example.dropora`) and
   SHA-1 fingerprint.
3. For **Android**, add the key to git-ignored `Source-Code/android/local.properties`:
   ```properties
   MAPS_API_KEY=YOUR_GOOGLE_MAPS_API_KEY
   ```
   *(Gradle injects it automatically into `AndroidManifest.xml` via `manifestPlaceholders`.)*
4. Run Flutter with the Dart define flag so the live `GoogleMap` widget activates:
   ```powershell
   flutter run --dart-define=GOOGLE_MAPS_API_KEY=YOUR_GOOGLE_MAPS_API_KEY
   ```
5. For **Web**, add the Maps JavaScript API `<script>` tag to `web/index.html`
   locally (never commit an unrestricted API key).
