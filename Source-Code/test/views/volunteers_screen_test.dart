import 'package:dropora/app.dart';
import 'package:dropora/core/routes/app_routes.dart';
import 'package:dropora/data/models/user_role.dart';
import 'package:dropora/data/repositories/auth_repository.dart';
import 'package:dropora/data/repositories/drop_repository.dart';
import 'package:dropora/data/repositories/volunteer_repository.dart';
import 'package:dropora/data/services/auth_service.dart';
import 'package:dropora/data/services/local_storage_service.dart';
import 'package:dropora/data/services/volunteer_service.dart';
import 'package:dropora/viewmodels/auth_viewmodel.dart';
import 'package:dropora/viewmodels/home_viewmodel.dart';
import 'package:dropora/viewmodels/volunteer_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
      'Volunteers screen lets members add/assign and admins log missions/remove',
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
    final volunteerVm = VolunteerViewModel(
      LocalVolunteerRepository(LocalVolunteerService()),
    );
    await volunteerVm.loadVolunteers();

    await tester.pumpWidget(
      DroporaApp(
        homeViewModel: homeVm,
        authRepository: authRepo,
        authViewModel: authVm,
        volunteerViewModel: volunteerVm,
        initialRoute: AppRoutes.home,
      ),
    );

    // Open Volunteers screen from Home AppBar button.
    await tester.tap(find.byTooltip('Volunteers'));
    await tester.pumpAndSettle();

    expect(find.text('Volunteer roster'), findsOneWidget);
    expect(find.text('Ananya Rao'), findsOneWidget);
    // Member cannot log missions or delete volunteers.
    expect(find.text('Log Mission'), findsNothing);
    expect(find.byTooltip('Remove volunteer'), findsNothing);

    // Add a new volunteer.
    await tester.tap(find.text('New volunteer'));
    await tester.pumpAndSettle();

    final fields = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.at(0), 'Rohan Mehta');
    await tester.enterText(fields.at(1), '+91 98000 55667');
    await tester.enterText(fields.at(2), 'South Relief Hub');
    await tester.ensureVisible(find.text('Save volunteer'));
    await tester.tap(find.text('Save volunteer'));
    await tester.pumpAndSettle();

    expect(find.text('Rohan Mehta'), findsOneWidget);
    expect(volunteerVm.totalCount, 5);

    // Switch to Admin: Log Mission and Remove volunteer buttons appear.
    authVm.setRolePreview(UserRole.admin);
    await tester.pumpAndSettle();
    expect(find.text('Log Mission'), findsWidgets);
    expect(find.byTooltip('Remove volunteer'), findsWidgets);

    await tester.drag(find.byType(ListView), const Offset(0, -260));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log Mission').first);
    await tester.pumpAndSettle();
    expect(volunteerVm.totalMissions, 33);

    // Guest is read-only.
    authVm.setRolePreview(UserRole.guest);
    await tester.pumpAndSettle();
    expect(find.text('New volunteer'), findsNothing);
    expect(find.text('Log Mission'), findsNothing);
  });
}
