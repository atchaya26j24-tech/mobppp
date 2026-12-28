import 'package:dropora/data/models/device_location.dart';
import 'package:dropora/data/repositories/gps_location_repository.dart';
import 'package:flutter/foundation.dart';

class LocationViewModel extends ChangeNotifier {
  LocationViewModel(this._repository);

  final GpsLocationRepository _repository;

  LocationAccessState _accessState = LocationAccessState.unknown;
  DeviceLocation? _currentLocation;
  bool _isLoading = false;
  String? _statusMessage;
  String? _errorMessage;

  LocationAccessState get accessState => _accessState;
  DeviceLocation? get currentLocation => _currentLocation;
  bool get isLoading => _isLoading;
  String? get statusMessage => _statusMessage;
  String? get errorMessage => _errorMessage;
  bool get hasPermission => _accessState == LocationAccessState.granted;

  void clearMessages() {
    if (_statusMessage == null && _errorMessage == null) return;
    _statusMessage = null;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> checkStatus() async {
    _setLoading(true);
    clearMessages();
    try {
      _accessState = await _repository.checkAccessState();
      _statusMessage = _accessState.description;
    } catch (error) {
      _errorMessage = 'Unable to check GPS status: $error';
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> requestPermissionAndLocate() async {
    _setLoading(true);
    clearMessages();
    try {
      _accessState = await _repository.requestPermission();
      if (_accessState != LocationAccessState.granted) {
        _errorMessage = _accessState.description;
        return false;
      }
      _currentLocation = await _repository.getCurrentLocation();
      _statusMessage =
          'GPS fix acquired (${_currentLocation!.coordinatesLabel}).';
      return true;
    } catch (error) {
      _errorMessage = 'Could not read current GPS location: $error';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> openLocationSettings() async {
    final opened = await _repository.openLocationSettings();
    if (!opened) {
      _errorMessage = 'Location settings are unavailable on this platform.';
      notifyListeners();
    }
  }

  Future<void> openAppSettings() async {
    final opened = await _repository.openAppSettings();
    if (!opened) {
      _errorMessage = 'App settings are unavailable on this platform.';
      notifyListeners();
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
