import 'package:dropora/core/constants/app_constants.dart';
import 'package:dropora/core/localization/app_localizations.dart';
import 'package:dropora/core/routes/app_routes.dart';
import 'package:dropora/core/theme/app_theme.dart';
import 'package:dropora/data/repositories/auth_repository.dart';
import 'package:dropora/data/repositories/delivery_tracking_repository.dart';
import 'package:dropora/data/repositories/emergency_info_repository.dart';
import 'package:dropora/data/repositories/gps_location_repository.dart';
import 'package:dropora/data/repositories/inventory_repository.dart';
import 'package:dropora/data/repositories/offline_sync_repository.dart';
import 'package:dropora/data/repositories/relief_location_repository.dart';
import 'package:dropora/data/repositories/relief_request_repository.dart';
import 'package:dropora/data/repositories/reports_repository.dart';
import 'package:dropora/data/repositories/route_planning_repository.dart';
import 'package:dropora/data/repositories/volunteer_repository.dart';
import 'package:dropora/data/services/auth_service.dart';
import 'package:dropora/data/services/delivery_tracking_service.dart';
import 'package:dropora/data/services/emergency_info_service.dart';
import 'package:dropora/data/services/gps_location_service.dart';
import 'package:dropora/data/services/inventory_service.dart';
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
import 'package:dropora/views/screens/accessibility_settings_screen.dart';
import 'package:dropora/views/screens/auth/forgot_password_screen.dart';
import 'package:dropora/views/screens/auth/login_screen.dart';
import 'package:dropora/views/screens/auth/register_screen.dart';
import 'package:dropora/views/screens/delivery_tracking_screen.dart';
import 'package:dropora/views/screens/emergency_info_screen.dart';
import 'package:dropora/views/screens/home_screen.dart';
import 'package:dropora/views/screens/inventory_screen.dart';
import 'package:dropora/views/screens/location_settings_screen.dart';
import 'package:dropora/views/screens/offline_sync_screen.dart';
import 'package:dropora/views/screens/onboarding_screen.dart';
import 'package:dropora/views/screens/profile_screen.dart';
import 'package:dropora/views/screens/relief_map_screen.dart';
import 'package:dropora/views/screens/relief_requests_screen.dart';
import 'package:dropora/views/screens/reports_screen.dart';
import 'package:dropora/views/screens/route_planning_screen.dart';
import 'package:dropora/views/screens/route_sheet_screen.dart';
import 'package:dropora/views/screens/splash_screen.dart';
import 'package:dropora/views/screens/volunteers_screen.dart';
import 'package:material_ui/material_ui.dart';

class DroporaApp extends StatefulWidget {
  const DroporaApp({
    super.key,
    required this.homeViewModel,
    this.onboardingViewModel,
    this.authRepository,
    this.authViewModel,
    this.profileViewModel,
    this.reliefRequestViewModel,
    this.inventoryViewModel,
    this.volunteerViewModel,
    this.reliefMapViewModel,
    this.locationViewModel,
    this.routePlanningViewModel,
    this.deliveryTrackingViewModel,
    this.emergencyInfoViewModel,
    this.reportsViewModel,
    this.offlineSyncViewModel,
    this.settingsViewModel,
    this.initialRoute = AppRoutes.splash,
    this.splashDuration = const Duration(milliseconds: 1800),
  });

  final HomeViewModel homeViewModel;
  final OnboardingViewModel? onboardingViewModel;
  final AuthRepository? authRepository;
  final AuthViewModel? authViewModel;
  final ProfileViewModel? profileViewModel;
  final ReliefRequestViewModel? reliefRequestViewModel;
  final InventoryViewModel? inventoryViewModel;
  final VolunteerViewModel? volunteerViewModel;
  final ReliefMapViewModel? reliefMapViewModel;
  final LocationViewModel? locationViewModel;
  final RoutePlanningViewModel? routePlanningViewModel;
  final DeliveryTrackingViewModel? deliveryTrackingViewModel;
  final EmergencyInfoViewModel? emergencyInfoViewModel;
  final ReportsViewModel? reportsViewModel;
  final OfflineSyncViewModel? offlineSyncViewModel;
  final SettingsViewModel? settingsViewModel;
  final String initialRoute;
  final Duration splashDuration;

  @override
  State<DroporaApp> createState() => _DroporaAppState();
}

class _DroporaAppState extends State<DroporaApp> {
  late final OnboardingViewModel _onboardingVm;
  late final AuthRepository _authRepo;
  late final AuthViewModel _authVm;
  late final ProfileViewModel _profileVm;
  late final ReliefRequestViewModel _reliefVm;
  late final InventoryViewModel _inventoryVm;
  late final VolunteerViewModel _volunteerVm;
  late final ReliefMapViewModel _mapVm;
  late final LocationViewModel _locationVm;
  late final RoutePlanningViewModel _routeVm;
  late final DeliveryTrackingViewModel _trackingVm;
  late final EmergencyInfoViewModel _emergencyVm;
  late final ReportsViewModel _reportsVm;
  late final OfflineSyncViewModel _syncVm;
  late final SettingsViewModel _settingsVm;
  final List<ChangeNotifier> _ownedNotifiers = <ChangeNotifier>[];

  T _own<T extends ChangeNotifier>(T? provided, T Function() create) {
    if (provided != null) return provided;
    final instance = create();
    _ownedNotifiers.add(instance);
    return instance;
  }

  @override
  void initState() {
    super.initState();
    _onboardingVm = _own(widget.onboardingViewModel, OnboardingViewModel.new);
    _authRepo =
        widget.authRepository ?? LocalAuthRepository(LocalAuthService());
    _authVm = _own(widget.authViewModel, () => AuthViewModel(_authRepo));
    _profileVm = _own(
      widget.profileViewModel,
      () => ProfileViewModel(
        authRepository: _authRepo,
        authViewModel: _authVm,
      ),
    );
    _reliefVm = _own(
      widget.reliefRequestViewModel,
      () => ReliefRequestViewModel(
        LocalReliefRequestRepository(LocalReliefRequestService()),
      )..loadRequests(),
    );
    _inventoryVm = _own(
      widget.inventoryViewModel,
      () => InventoryViewModel(
        LocalInventoryRepository(LocalInventoryService()),
      )..loadItems(),
    );
    _volunteerVm = _own(
      widget.volunteerViewModel,
      () => VolunteerViewModel(
        LocalVolunteerRepository(LocalVolunteerService()),
      )..loadVolunteers(),
    );
    _mapVm = _own(
      widget.reliefMapViewModel,
      () => ReliefMapViewModel(
        LocalReliefLocationRepository(LocalReliefLocationService()),
      )..loadLocations(),
    );
    _locationVm = _own(
      widget.locationViewModel,
      () => LocationViewModel(
        const DeviceGpsLocationRepository(GeolocatorGpsService()),
      ),
    );
    _routeVm = _own(
      widget.routePlanningViewModel,
      () => RoutePlanningViewModel(
        LocalRoutePlanningRepository(LocalRoutePlanningService()),
      )..loadRoute(),
    );
    _trackingVm = _own(
      widget.deliveryTrackingViewModel,
      () => DeliveryTrackingViewModel(
        LocalDeliveryTrackingRepository(LocalDeliveryTrackingService()),
      )..loadShipments(),
    );
    _emergencyVm = _own(
      widget.emergencyInfoViewModel,
      () => EmergencyInfoViewModel(
        const LocalEmergencyInfoRepository(LocalEmergencyInfoService()),
      )..loadEmergencyInfo(),
    );
    _reportsVm = _own(
      widget.reportsViewModel,
      () => ReportsViewModel(
        const LocalReportsRepository(LocalReportsService()),
      )..loadReports(),
    );
    _syncVm = _own(
      widget.offlineSyncViewModel,
      () => OfflineSyncViewModel(
        LocalOfflineSyncRepository(
          LocalOfflineSyncService(InMemoryCacheStore()),
        ),
      )..loadSyncState(),
    );
    _settingsVm = _own(
      widget.settingsViewModel,
      () => SettingsViewModel(InMemoryCacheStore()),
    );
  }

  @override
  void dispose() {
    for (final notifier in _ownedNotifiers) {
      notifier.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final resolvedOnboardingVm = widget.onboardingViewModel ?? _onboardingVm;
    final resolvedAuthVm = widget.authViewModel ?? _authVm;
    final resolvedProfileVm = widget.profileViewModel ?? _profileVm;
    final resolvedReliefVm = widget.reliefRequestViewModel ?? _reliefVm;
    final resolvedInventoryVm = widget.inventoryViewModel ?? _inventoryVm;
    final resolvedVolunteerVm = widget.volunteerViewModel ?? _volunteerVm;
    final resolvedMapVm = widget.reliefMapViewModel ?? _mapVm;
    final resolvedLocationVm = widget.locationViewModel ?? _locationVm;
    final resolvedRouteVm = widget.routePlanningViewModel ?? _routeVm;
    final resolvedTrackingVm = widget.deliveryTrackingViewModel ?? _trackingVm;
    final resolvedEmergencyVm = widget.emergencyInfoViewModel ?? _emergencyVm;
    final resolvedReportsVm = widget.reportsViewModel ?? _reportsVm;
    final resolvedSyncVm = widget.offlineSyncViewModel ?? _syncVm;
    final resolvedSettingsVm = widget.settingsViewModel ?? _settingsVm;

    final routes = <String, WidgetBuilder>{
      AppRoutes.splash: (_) => SplashScreen(
            displayDuration: widget.splashDuration,
            nextRoute: AppRoutes.onboarding,
          ),
      AppRoutes.onboarding: (_) => OnboardingScreen(
            viewModel: resolvedOnboardingVm,
          ),
      AppRoutes.login: (_) => LoginScreen(viewModel: resolvedAuthVm),
      AppRoutes.register: (_) => RegisterScreen(viewModel: resolvedAuthVm),
      AppRoutes.forgotPassword: (_) => ForgotPasswordScreen(
            viewModel: resolvedAuthVm,
          ),
      AppRoutes.reliefRequests: (_) => ReliefRequestsScreen(
            viewModel: resolvedReliefVm,
            authViewModel: resolvedAuthVm,
          ),
      AppRoutes.inventory: (_) => InventoryScreen(
            viewModel: resolvedInventoryVm,
            authViewModel: resolvedAuthVm,
          ),
      AppRoutes.volunteers: (_) => VolunteersScreen(
            viewModel: resolvedVolunteerVm,
            authViewModel: resolvedAuthVm,
          ),
      AppRoutes.map: (_) => ReliefMapScreen(
            viewModel: resolvedMapVm,
            authViewModel: resolvedAuthVm,
            locationViewModel: resolvedLocationVm,
          ),
      AppRoutes.routePlanner: (_) => RoutePlanningScreen(
            viewModel: resolvedRouteVm,
            authViewModel: resolvedAuthVm,
          ),
      AppRoutes.routeSheet: (_) => RouteSheetScreen(
            viewModel: resolvedRouteVm,
          ),
      AppRoutes.deliveryTracking: (_) => DeliveryTrackingScreen(
            viewModel: resolvedTrackingVm,
            authViewModel: resolvedAuthVm,
          ),
      AppRoutes.emergencyInfo: (_) => EmergencyInfoScreen(
            viewModel: resolvedEmergencyVm,
          ),
      AppRoutes.reports: (_) => ReportsScreen(
            viewModel: resolvedReportsVm,
          ),
      AppRoutes.offlineSync: (_) => OfflineSyncScreen(
            viewModel: resolvedSyncVm,
            authViewModel: resolvedAuthVm,
          ),
      AppRoutes.accessibilitySettings: (_) => AccessibilitySettingsScreen(
            viewModel: resolvedSettingsVm,
          ),
      AppRoutes.locationSettings: (_) => LocationSettingsScreen(
            viewModel: resolvedLocationVm,
          ),
      AppRoutes.profile: (_) => ProfileScreen(viewModel: resolvedProfileVm),
      AppRoutes.home: (_) => HomeScreen(
            viewModel: widget.homeViewModel,
            authViewModel: resolvedAuthVm,
            profileViewModel: resolvedProfileVm,
            reliefRequestViewModel: resolvedReliefVm,
            inventoryViewModel: resolvedInventoryVm,
            volunteerViewModel: resolvedVolunteerVm,
            reliefMapViewModel: resolvedMapVm,
            deliveryTrackingViewModel: resolvedTrackingVm,
            emergencyInfoViewModel: resolvedEmergencyVm,
            reportsViewModel: resolvedReportsVm,
            offlineSyncViewModel: resolvedSyncVm,
            settingsViewModel: resolvedSettingsVm,
          ),
    };

    return ListenableBuilder(
      listenable: resolvedSettingsVm,
      builder: (context, _) {
        final lightTheme = resolvedSettingsVm.highContrast
            ? AppTheme.highContrastLight
            : AppTheme.light;
        final darkTheme = resolvedSettingsVm.highContrast
            ? AppTheme.highContrastDark
            : AppTheme.dark;

        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: lightTheme,
          darkTheme: darkTheme,
          builder: (context, child) {
            final mediaQuery = MediaQuery.of(context);
            return AppLocalizationsScope(
              locale: resolvedSettingsVm.locale,
              child: MediaQuery(
                data: mediaQuery.copyWith(
                  textScaler:
                      TextScaler.linear(resolvedSettingsVm.textScaleFactor),
                  disableAnimations: resolvedSettingsVm.reducedMotion,
                ),
                child: child ?? const SizedBox.shrink(),
              ),
            );
          },
          initialRoute: widget.initialRoute,
          onGenerateInitialRoutes: (routeName) {
            final builder = routes[routeName] ?? routes[AppRoutes.splash]!;
            return [
              MaterialPageRoute<void>(
                settings: RouteSettings(name: routeName),
                builder: builder,
              ),
            ];
          },
          routes: routes,
        );
      },
    );
  }
}
