import 'package:dropora/app.dart';
import 'package:dropora/core/routes/app_routes.dart';
import 'package:dropora/data/repositories/auth_repository.dart';
import 'package:dropora/data/repositories/drop_repository.dart';
import 'package:dropora/data/services/auth_service.dart';
import 'package:dropora/data/services/local_storage_service.dart';
import 'package:dropora/viewmodels/auth_viewmodel.dart';
import 'package:dropora/viewmodels/home_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Dropora MVVM smoke test adds an item for Member role', (
    WidgetTester tester,
  ) async {
    final viewModel = HomeViewModel(
      LocalDropRepository(InMemoryLocalStorageService()),
    );
    final authRepo = LocalAuthRepository(LocalAuthService());
    final authVm = AuthViewModel(authRepo);
    await authVm.signUp(
      fullName: 'Test Member',
      email: 'member@example.com',
      password: 'password123',
      confirmPassword: 'password123',
    );

    await tester.pumpWidget(
      DroporaApp(
        homeViewModel: viewModel,
        authRepository: authRepo,
        authViewModel: authVm,
        initialRoute: AppRoutes.home,
      ),
    );

    expect(find.text('Dropora'), findsOneWidget);
    expect(find.text('Welcome, Test'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).last, 'Item 1');
    await tester.tap(find.text('Create item'));
    await tester.pumpAndSettle();

    expect(find.text('Item 1'), findsOneWidget);
  });
}
