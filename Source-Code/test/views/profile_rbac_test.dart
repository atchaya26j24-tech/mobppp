import 'package:dropora/app.dart';
import 'package:dropora/core/routes/app_routes.dart';
import 'package:dropora/data/models/user_role.dart';
import 'package:dropora/data/repositories/auth_repository.dart';
import 'package:dropora/data/repositories/drop_repository.dart';
import 'package:dropora/data/services/auth_service.dart';
import 'package:dropora/data/services/local_storage_service.dart';
import 'package:dropora/viewmodels/auth_viewmodel.dart';
import 'package:dropora/viewmodels/home_viewmodel.dart';
import 'package:dropora/viewmodels/profile_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Home and Profile enforce Guest, Member, and Admin permissions',
      (WidgetTester tester) async {
    final homeVm = HomeViewModel(
      LocalDropRepository(InMemoryLocalStorageService()),
    );
    final authRepo = LocalAuthRepository(LocalAuthService());
    final authVm = AuthViewModel(authRepo);
    final profileVm = ProfileViewModel(
      authRepository: authRepo,
      authViewModel: authVm,
    );

    await authVm.signUp(
      fullName: 'Taylor Quinn',
      email: 'taylor@example.com',
      password: 'password123',
      confirmPassword: 'password123',
    );

    await tester.pumpWidget(
      DroporaApp(
        homeViewModel: homeVm,
        authRepository: authRepo,
        authViewModel: authVm,
        profileViewModel: profileVm,
        initialRoute: AppRoutes.home,
      ),
    );

    // Member can create items via AddItemSheet, cannot delete items.
    expect(find.byType(FloatingActionButton), findsOneWidget);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    final sheetFields = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(TextField),
    );
    await tester.enterText(sheetFields.first, 'Item 1');
    await tester.tap(find.text('Create item'));
    await tester.pumpAndSettle();

    await tester.dragUntilVisible(
      find.text('Item 1'),
      find.byType(ListView),
      const Offset(0, -250),
    );
    await tester.pumpAndSettle();
    expect(find.text('Item 1'), findsOneWidget);
    expect(find.byTooltip('Delete item'), findsNothing);

    // Open Profile tab and switch to Admin.
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Taylor Quinn'), findsOneWidget);
    expect(find.text('Role & Access Control'), findsOneWidget);

    await tester.tap(find.text('Admin'));
    await tester.pumpAndSettle();
    expect(profileVm.role, UserRole.admin);

    // Back on Home tab: Admin sees Delete button and can delete Item 1.
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.dragUntilVisible(
      find.byTooltip('Delete item'),
      find.byType(ListView),
      const Offset(0, -250),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('Delete item'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete item'));
    await tester.pumpAndSettle();
    expect(find.text('Item 1'), findsNothing);

    // Switch to Guest: FAB disappears and read-only message shows.
    profileVm.switchRole(UserRole.guest);
    await tester.pumpAndSettle();
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.text('Read-only Guest preview'), findsOneWidget);
  });
}
