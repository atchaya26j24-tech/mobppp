import 'package:dropora/app.dart';
import 'package:dropora/core/routes/app_routes.dart';
import 'package:dropora/data/models/user_role.dart';
import 'package:dropora/data/repositories/auth_repository.dart';
import 'package:dropora/data/repositories/drop_repository.dart';
import 'package:dropora/data/repositories/relief_request_repository.dart';
import 'package:dropora/data/services/auth_service.dart';
import 'package:dropora/data/services/local_storage_service.dart';
import 'package:dropora/data/services/relief_request_service.dart';
import 'package:dropora/viewmodels/auth_viewmodel.dart';
import 'package:dropora/viewmodels/home_viewmodel.dart';
import 'package:dropora/viewmodels/relief_request_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
      'Relief tab lets members create requests and admins update/delete them',
      (WidgetTester tester) async {
    final homeVm = HomeViewModel(
      LocalDropRepository(InMemoryLocalStorageService()),
    );
    final authRepo = LocalAuthRepository(LocalAuthService());
    final authVm = AuthViewModel(authRepo);
    await authVm.signUp(
      fullName: 'Atchaya Govind',
      email: 'atchaya@example.com',
      password: 'password123',
      confirmPassword: 'password123',
    );
    final reliefVm = ReliefRequestViewModel(
      LocalReliefRequestRepository(LocalReliefRequestService()),
    );
    await reliefVm.loadRequests();

    await tester.pumpWidget(
      DroporaApp(
        homeViewModel: homeVm,
        authRepository: authRepo,
        authViewModel: authVm,
        reliefRequestViewModel: reliefVm,
        initialRoute: AppRoutes.home,
      ),
    );

    await tester.tap(find.text('Relief'));
    await tester.pumpAndSettle();

    expect(find.text('Relief requests'), findsOneWidget);
    expect(find.text('Clean drinking water supply'), findsOneWidget);
    // Member cannot see Admin status action buttons.
    expect(find.text('Start'), findsNothing);

    // Create a new relief request via sheet.
    await tester.tap(find.text('New request'));
    await tester.pumpAndSettle();

    final fields = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.at(0), 'Solar lanterns');
    await tester.enterText(fields.at(1), 'Hillside Camp');
    await tester.enterText(fields.at(2), '20');
    await tester.ensureVisible(find.text('Submit request'));
    await tester.tap(find.text('Submit request'));
    await tester.pumpAndSettle();

    expect(find.text('Solar lanterns'), findsOneWidget);
    expect(reliefVm.totalCount, 4);

    // Switch to Admin role: Start and Fulfill buttons appear.
    authVm.setRolePreview(UserRole.admin);
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Start'), findsWidgets);

    await tester.tap(find.text('Start').first);
    await tester.pumpAndSettle();
    expect(reliefVm.inProgressCount, 2);

    // Guest role is read-only.
    authVm.setRolePreview(UserRole.guest);
    await tester.pumpAndSettle();
    expect(find.text('New request'), findsNothing);
    expect(find.text('Start'), findsNothing);
  });
}
