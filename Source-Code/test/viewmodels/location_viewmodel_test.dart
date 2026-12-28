import 'package:dropora/data/models/device_location.dart';
import 'package:dropora/data/repositories/gps_location_repository.dart';
import 'package:dropora/data/services/gps_location_service.dart';
import 'package:dropora/viewmodels/location_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeGpsService implements GpsLocationService {
  LocationAccessState state = LocationAccessState.permissionDenied;
  LocationAccessState nextRequestState = LocationAccessState.granted;
  bool openedLocationSettings = false;
  bool openedAppSettings = false;

  @override
  Future<LocationAccessState> checkAccessState() async => state;

  @override
  Future<LocationAccessState> requestPermission() async => nextRequestState;

  @override
  Future<DeviceLocation> getCurrentLocation() async {
    return DeviceLocation(
      latitude: 13.0827,
      longitude: 80.2707,
      accuracyMeters: 12,
      recordedAt: DateTime(2026, 12, 28, 13, 0),
    );
  }

  @override
  Future<bool> openLocationSettings() async {
    openedLocationSettings = true;
    return true;
  }

  @override
  Future<bool> openAppSettings() async {
    openedAppSettings = true;
    return true;
  }
}

void main() {
  group('LocationViewModel', () {
    late _FakeGpsService fakeGps;
    late LocationViewModel viewModel;

    setUp(() {
      fakeGps = _FakeGpsService();
      viewModel = LocationViewModel(DeviceGpsLocationRepository(fakeGps));
    });

    test('handles serviceDisabled and deniedForever states', () async {
      fakeGps.state = LocationAccessState.serviceDisabled;
      await viewModel.checkStatus();
      expect(viewModel.accessState, LocationAccessState.serviceDisabled);
      expect(viewModel.hasPermission, isFalse);

      await viewModel.openLocationSettings();
      expect(fakeGps.openedLocationSettings, isTrue);

      fakeGps.nextRequestState = LocationAccessState.permissionDeniedForever;
      final granted = await viewModel.requestPermissionAndLocate();
      expect(granted, isFalse);
      expect(
        viewModel.accessState,
        LocationAccessState.permissionDeniedForever,
      );
      expect(viewModel.errorMessage, isNotNull);

      await viewModel.openAppSettings();
      expect(fakeGps.openedAppSettings, isTrue);
    });

    test('requests permission and acquires GPS coordinates', () async {
      fakeGps.nextRequestState = LocationAccessState.granted;
      final granted = await viewModel.requestPermissionAndLocate();

      expect(granted, isTrue);
      expect(viewModel.hasPermission, isTrue);
      expect(viewModel.currentLocation?.coordinatesLabel, '13.08270, 80.27070');
      expect(viewModel.currentLocation?.accuracyLabel, '±12 m');
    });
  });
}
