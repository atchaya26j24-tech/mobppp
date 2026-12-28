import 'package:dropora/core/constants/app_constants.dart';
import 'package:dropora/core/routes/app_routes.dart';
import 'package:dropora/core/theme/app_theme.dart';
import 'package:dropora/viewmodels/home_viewmodel.dart';
import 'package:dropora/viewmodels/onboarding_viewmodel.dart';
import 'package:dropora/views/screens/home_screen.dart';
import 'package:dropora/views/screens/onboarding_screen.dart';
import 'package:dropora/views/screens/splash_screen.dart';
import 'package:material_ui/material_ui.dart';

class DroporaApp extends StatelessWidget {
  const DroporaApp({
    super.key,
    required this.homeViewModel,
    this.onboardingViewModel,
    this.initialRoute = AppRoutes.splash,
    this.splashDuration = const Duration(milliseconds: 1800),
  });

  final HomeViewModel homeViewModel;
  final OnboardingViewModel? onboardingViewModel;
  final String initialRoute;
  final Duration splashDuration;

  @override
  Widget build(BuildContext context) {
    final resolvedOnboardingVm = onboardingViewModel ?? OnboardingViewModel();

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      initialRoute: initialRoute,
      routes: {
        AppRoutes.splash: (_) => SplashScreen(
              displayDuration: splashDuration,
              nextRoute: AppRoutes.onboarding,
            ),
        AppRoutes.onboarding: (_) => OnboardingScreen(
              viewModel: resolvedOnboardingVm,
            ),
        AppRoutes.home: (_) => HomeScreen(viewModel: homeViewModel),
      },
    );
  }
}
