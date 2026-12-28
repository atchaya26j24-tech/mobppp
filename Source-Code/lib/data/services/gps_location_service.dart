import 'package:dropora/data/models/device_location.dart';
import 'package:geolocator/geolocator.dart';

/// Contract for checking device GPS status, permissions, and fetching location.
abstract interface class GpsLocationService {
  Future<LocationAccessState> checkAccessState();
  Future<LocationAccessState> requestPermission();
  Future<DeviceLocation> getCurrentLocation();
  Future<bool> openLocationSettings();
  Future<bool> openAppSettings();
}

/// Real GPS implementation powered by `geolocator`.
class GeolocatorGpsService implements GpsLocationService {
  const GeolocatorGpsService();

  LocationAccessState _mapPermission(LocationPermission permission) {
    return switch (permission) {
      LocationPermission.always ||
      LocationPermission.whileInUse =>
        LocationAccessState.granted,
      LocationPermission.deniedForever =>
        LocationAccessState.permissionDeniedForever,
      LocationPermission.denied ||
      LocationPermission.unableToDetermine =>
        LocationAccessState.permissionDenied,
    };
  }

  @override
  Future<LocationAccessState> checkAccessState() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return LocationAccessState.serviceDisabled;
    }
    final permission = await Geolocator.checkPermission();
    return _mapPermission(permission);
  }

  @override
  Future<LocationAccessState> requestPermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return LocationAccessState.serviceDisabled;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return _mapPermission(permission);
  }

  @override
  Future<DeviceLocation> getCurrentLocation() async {
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
    return DeviceLocation(
      latitude: position.latitude,
      longitude: position.longitude,
      accuracyMeters: position.accuracy,
      recordedAt: position.timestamp,
    );
  }

  @override
  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();

  @override
  Future<bool> openAppSettings() => Geolocator.openAppSettings();
}
