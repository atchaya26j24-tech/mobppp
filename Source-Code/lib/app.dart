import 'package:dropora/core/constants/app_constants.dart';
import 'package:dropora/core/routes/app_routes.dart';
import 'package:dropora/core/theme/app_theme.dart';
import 'package:dropora/data/repositories/auth_repository.dart';
import 'package:dropora/data/services/auth_service.dart';
import 'package:dropora/viewmodels/auth_viewmodel.dart';
import 'package:dropora/viewmodels/home_viewmodel.dart';
import 'package:dropora/viewmodels/onboarding_viewmodel.dart';
import 'package:dropora/views/screens/auth/forgot_password_screen.dart';
import 'package:dropora/views/screens/auth/login_screen.dart';
import 'package:dropora/views/screens/auth/register_screen.dart';
import 'package:dropora/views/screens/home_screen.dart';
import 'package:dropora/views/screens/onboarding_screen.dart';
import 'package:dropora/views/screens/splash_screen.dart';
import 'package:material_ui/material_ui.dart';

class DroporaApp extends StatelessWidget {
  const DroporaApp({
    super.key,
    required this.homeViewModel,
    this.onboardingViewModel,
    this.authViewModel,
    this.initialRoute = AppRoutes.splash,
    this.splashDuration = const Duration(milliseconds: 1800),
  });

  final HomeViewModel homeViewModel;
  final OnboardingViewModel? onboardingViewModel;
  final AuthViewModel? authViewModel;
  final String initialRoute;
  final Duration splashDuration;

  @override
  Widget build(BuildContext context) {
    final resolvedOnboardingVm = onboardingViewModel ?? OnboardingViewModel();
    final resolvedAuthVm =
        authViewModel ?? AuthViewModel(LocalAuthRepository(LocalAuthService()));

    final routes = <String, WidgetBuilder>{
      AppRoutes.splash: (_) => SplashScreen(
            displayDuration: splashDuration,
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
      AppRoutes.home: (_) => HomeScreen(
            viewModel: homeViewModel,
            authViewModel: resolvedAuthVm,
          ),
    };

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      initialRoute: initialRoute,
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
  }
}
