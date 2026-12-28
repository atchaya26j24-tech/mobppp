import 'package:dropora/data/models/device_location.dart';
import 'package:dropora/data/services/gps_location_service.dart';

abstract interface class GpsLocationRepository {
  Future<LocationAccessState> checkAccessState();
  Future<LocationAccessState> requestPermission();
  Future<DeviceLocation> getCurrentLocation();
  Future<bool> openLocationSettings();
  Future<bool> openAppSettings();
}

class DeviceGpsLocationRepository implements GpsLocationRepository {
  const DeviceGpsLocationRepository(this._service);

  final GpsLocationService _service;

  @override
  Future<LocationAccessState> checkAccessState() => _service.checkAccessState();

  @override
  Future<LocationAccessState> requestPermission() =>
      _service.requestPermission();

  @override
  Future<DeviceLocation> getCurrentLocation() => _service.getCurrentLocation();

  @override
  Future<bool> openLocationSettings() => _service.openLocationSettings();

  @override
  Future<bool> openAppSettings() => _service.openAppSettings();
}
