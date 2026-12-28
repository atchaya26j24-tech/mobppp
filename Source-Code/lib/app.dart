import 'package:dropora/core/constants/app_constants.dart';
import 'package:dropora/core/routes/app_routes.dart';
import 'package:dropora/core/theme/app_theme.dart';
import 'package:dropora/viewmodels/home_viewmodel.dart';
import 'package:dropora/views/screens/home_screen.dart';
import 'package:material_ui/material_ui.dart';

class DroporaApp extends StatelessWidget {
  const DroporaApp({super.key, required this.homeViewModel});

  final HomeViewModel homeViewModel;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      initialRoute: AppRoutes.home,
      routes: {
        AppRoutes.home: (_) => HomeScreen(viewModel: homeViewModel),
      },
    );
  }
}
