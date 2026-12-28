import 'package:dropora/app.dart';
import 'package:dropora/core/routes/app_routes.dart';
import 'package:dropora/data/repositories/drop_repository.dart';
import 'package:dropora/data/services/local_storage_service.dart';
import 'package:dropora/viewmodels/home_viewmodel.dart';
import 'package:dropora/viewmodels/onboarding_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('splash transitions to onboarding and Get Started opens home', (
    WidgetTester tester,
  ) async {
    final homeVm = HomeViewModel(
      LocalDropRepository(InMemoryLocalStorageService()),
    );
    final onboardingVm = OnboardingViewModel();

    await tester.pumpWidget(
      DroporaApp(
        homeViewModel: homeVm,
        onboardingViewModel: onboardingVm,
        splashDuration: const Duration(milliseconds: 50),
      ),
    );

    expect(find.text('Dropora'), findsOneWidget);
    expect(find.text('Offline-first mobile workspace'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 60));
    await tester.pumpAndSettle();

    expect(find.text('Capture ideas anywhere'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Organized by design'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Crafted for every screen'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('Ready to build'), findsOneWidget);
  });

  testWidgets('Skip button navigates directly to home', (
    WidgetTester tester,
  ) async {
    final homeVm = HomeViewModel(
      LocalDropRepository(InMemoryLocalStorageService()),
    );

    await tester.pumpWidget(
      DroporaApp(
        homeViewModel: homeVm,
        initialRoute: AppRoutes.onboarding,
      ),
    );

    expect(find.text('Skip'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Ready to build'), findsOneWidget);
  });
}
