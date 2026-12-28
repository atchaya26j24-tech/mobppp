import 'package:dropora/app.dart';
import 'package:dropora/data/repositories/drop_repository.dart';
import 'package:dropora/data/services/local_storage_service.dart';
import 'package:dropora/viewmodels/home_viewmodel.dart';
import 'package:dropora/viewmodels/onboarding_viewmodel.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final storageService = InMemoryLocalStorageService();
  final dropRepository = LocalDropRepository(storageService);
  final homeViewModel = HomeViewModel(dropRepository)..loadItems();
  final onboardingViewModel = OnboardingViewModel();

  runApp(
    DroporaApp(
      homeViewModel: homeViewModel,
      onboardingViewModel: onboardingViewModel,
    ),
  );
}
