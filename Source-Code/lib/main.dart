import 'package:dropora/app.dart';
import 'package:dropora/core/config/firebase_bootstrap.dart';
import 'package:dropora/data/repositories/auth_repository.dart';
import 'package:dropora/data/repositories/delivery_tracking_repository.dart';
import 'package:dropora/data/repositories/drop_repository.dart';
import 'package:dropora/data/repositories/emergency_info_repository.dart';
import 'package:dropora/data/repositories/gps_location_repository.dart';
import 'package:dropora/data/repositories/inventory_repository.dart';
import 'package:dropora/data/repositories/offline_sync_repository.dart';
import 'package:dropora/data/repositories/relief_location_repository.dart';
import 'package:dropora/data/repositories/relief_request_repository.dart';
import 'package:dropora/data/repositories/reports_repository.dart';
import 'package:dropora/data/repositories/route_planning_repository.dart';
import 'package:dropora/data/repositories/volunteer_repository.dart';
import 'package:dropora/data/services/delivery_tracking_service.dart';
import 'package:dropora/data/services/emergency_info_service.dart';
import 'package:dropora/data/services/gps_location_service.dart';
import 'package:dropora/data/services/inventory_service.dart';
import 'package:dropora/data/services/local_storage_service.dart';
import 'package:dropora/data/services/offline_sync_service.dart';
import 'package:dropora/data/services/relief_location_service.dart';
import 'package:dropora/data/services/relief_request_service.dart';
import 'package:dropora/data/services/reports_service.dart';
import 'package:dropora/data/services/route_planning_service.dart';
import 'package:dropora/data/services/volunteer_service.dart';
import 'package:dropora/viewmodels/auth_viewmodel.dart';
import 'package:dropora/viewmodels/delivery_tracking_viewmodel.dart';
import 'package:dropora/viewmodels/emergency_info_viewmodel.dart';
import 'package:dropora/viewmodels/home_viewmodel.dart';
import 'package:dropora/viewmodels/inventory_viewmodel.dart';
import 'package:dropora/viewmodels/location_viewmodel.dart';
import 'package:dropora/viewmodels/offline_sync_viewmodel.dart';
import 'package:dropora/viewmodels/onboarding_viewmodel.dart';
import 'package:dropora/viewmodels/profile_viewmodel.dart';
import 'package:dropora/viewmodels/relief_map_viewmodel.dart';
import 'package:dropora/viewmodels/relief_request_viewmodel.dart';
import 'package:dropora/viewmodels/reports_viewmodel.dart';
import 'package:dropora/viewmodels/route_planning_viewmodel.dart';
import 'package:dropora/viewmodels/settings_viewmodel.dart';
import 'package:dropora/viewmodels/volunteer_viewmodel.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final authBootstrap = await bootstrapAuthService();
  final storageService = InMemoryLocalStorageService();
  final dropRepository = LocalDropRepository(storageService);
  final homeViewModel = HomeViewModel(dropRepository)..loadItems();
  final onboardingViewModel = OnboardingViewModel();
  final authRepository = LocalAuthRepository(authBootstrap.service);
  final authViewModel = AuthViewModel(
    authRepository,
    authModeLabel: authBootstrap.isFirebaseEnabled
        ? 'Firebase Auth'
        : 'Local Auth (Offline)',
  );
  final profileViewModel = ProfileViewModel(
    authRepository: authRepository,
    authViewModel: authViewModel,
  );
  final reliefRequestViewModel = ReliefRequestViewModel(
    LocalReliefRequestRepository(LocalReliefRequestService()),
  )..loadRequests();
  final inventoryViewModel = InventoryViewModel(
    LocalInventoryRepository(LocalInventoryService()),
  )..loadItems();
  final volunteerViewModel = VolunteerViewModel(
    LocalVolunteerRepository(LocalVolunteerService()),
  )..loadVolunteers();
  final reliefMapViewModel = ReliefMapViewModel(
    LocalReliefLocationRepository(LocalReliefLocationService()),
  )..loadLocations();
  final locationViewModel = LocationViewModel(
    const DeviceGpsLocationRepository(GeolocatorGpsService()),
  );
  final routePlanningViewModel = RoutePlanningViewModel(
    LocalRoutePlanningRepository(LocalRoutePlanningService()),
  )..loadRoute();
  final deliveryTrackingViewModel = DeliveryTrackingViewModel(
    LocalDeliveryTrackingRepository(LocalDeliveryTrackingService()),
  )..loadShipments();
  final emergencyInfoViewModel = EmergencyInfoViewModel(
    const LocalEmergencyInfoRepository(LocalEmergencyInfoService()),
  )..loadEmergencyInfo();
  final reportsViewModel = ReportsViewModel(
    const LocalReportsRepository(LocalReportsService()),
  )..loadReports();
  final offlineSyncViewModel = OfflineSyncViewModel(
    LocalOfflineSyncRepository(
      LocalOfflineSyncService(const SharedPreferencesCacheStore()),
    ),
  )..loadSyncState();
  final settingsViewModel =
      SettingsViewModel(const SharedPreferencesCacheStore())..loadSettings();

  runApp(
    DroporaApp(
      homeViewModel: homeViewModel,
      onboardingViewModel: onboardingViewModel,
      authRepository: authRepository,
      authViewModel: authViewModel,
      profileViewModel: profileViewModel,
      reliefRequestViewModel: reliefRequestViewModel,
      inventoryViewModel: inventoryViewModel,
      volunteerViewModel: volunteerViewModel,
      reliefMapViewModel: reliefMapViewModel,
      locationViewModel: locationViewModel,
      routePlanningViewModel: routePlanningViewModel,
      deliveryTrackingViewModel: deliveryTrackingViewModel,
      emergencyInfoViewModel: emergencyInfoViewModel,
      reportsViewModel: reportsViewModel,
      offlineSyncViewModel: offlineSyncViewModel,
      settingsViewModel: settingsViewModel,
    ),
  );
}
