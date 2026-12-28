/// Runtime configuration for Google Maps without committing secrets.
///
/// Provide an API key at build/run time with:
/// `flutter run --dart-define=GOOGLE_MAPS_API_KEY=YOUR_KEY`
/// or on Android inside `android/local.properties`:
/// `MAPS_API_KEY=YOUR_KEY`
class GoogleMapsConfig {
  GoogleMapsConfig._();

  static const String apiKey = String.fromEnvironment('GOOGLE_MAPS_API_KEY');

  static bool get isConfigured => apiKey.trim().isNotEmpty;
}
