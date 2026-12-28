import 'package:dropora/app.dart';
import 'package:dropora/core/routes/app_routes.dart';
import 'package:dropora/data/models/device_location.dart';
import 'package:dropora/data/repositories/drop_repository.dart';
import 'package:dropora/data/repositories/gps_location_repository.dart';
import 'package:dropora/data/services/gps_location_service.dart';
import 'package:dropora/data/services/local_storage_service.dart';
import 'package:dropora/viewmodels/home_viewmodel.dart';
import 'package:dropora/viewmodels/location_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestGpsService implements GpsLocationService {
  @override
  Future<LocationAccessState> checkAccessState() async =>
      LocationAccessState.serviceDisabled;

  @override
  Future<LocationAccessState> requestPermission() async =>
      LocationAccessState.granted;

  @override
  Future<DeviceLocation> getCurrentLocation() async => const DeviceLocation(
        latitude: 13.0674,
        longitude: 80.2376,
        accuracyMeters: 8,
      );

  @override
  Future<bool> openLocationSettings() async => true;

  @override
  Future<bool> openAppSettings() async => true;
}

void main() {
  testWidgets(
      'Location settings screen opens from map and acquires GPS coordinates',
      (WidgetTester tester) async {
    final homeVm = HomeViewModel(
      LocalDropRepository(InMemoryLocalStorageService()),
    );
    final locationVm = LocationViewModel(
      DeviceGpsLocationRepository(_TestGpsService()),
    );

    await tester.pumpWidget(
      DroporaApp(
        homeViewModel: homeVm,
        locationViewModel: locationVm,
        initialRoute: AppRoutes.map,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('GPS & permissions'));
    await tester.pumpAndSettle();

    expect(find.text('GPS & Location'), findsOneWidget);
    expect(find.text('No fix yet'), findsOneWidget);

    await tester.tap(find.text('Enable location & locate'));
    await tester.pumpAndSettle();

    expect(find.text('Active'), findsOneWidget);
    expect(find.text('13.06740, 80.23760'), findsOneWidget);
    expect(find.text('±8 m'), findsOneWidget);
  });
}
