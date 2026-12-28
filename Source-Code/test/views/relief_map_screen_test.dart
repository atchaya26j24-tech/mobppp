import 'package:dropora/app.dart';
import 'package:dropora/core/routes/app_routes.dart';
import 'package:dropora/data/models/user_role.dart';
import 'package:dropora/data/repositories/auth_repository.dart';
import 'package:dropora/data/repositories/drop_repository.dart';
import 'package:dropora/data/repositories/relief_location_repository.dart';
import 'package:dropora/data/services/auth_service.dart';
import 'package:dropora/data/services/local_storage_service.dart';
import 'package:dropora/data/services/relief_location_service.dart';
import 'package:dropora/viewmodels/auth_viewmodel.dart';
import 'package:dropora/viewmodels/home_viewmodel.dart';
import 'package:dropora/viewmodels/relief_map_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
      'Relief Map opens from Home, filters sites, and supports adding pins',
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
    final mapVm = ReliefMapViewModel(
      LocalReliefLocationRepository(LocalReliefLocationService()),
    );
    await mapVm.loadLocations();

    await tester.pumpWidget(
      DroporaApp(
        homeViewModel: homeVm,
        authRepository: authRepo,
        authViewModel: authVm,
        reliefMapViewModel: mapVm,
        initialRoute: AppRoutes.home,
      ),
    );

    await tester.tap(find.byTooltip('Relief map'));
    await tester.pumpAndSettle();

    expect(find.text('Relief Map'), findsOneWidget);
    expect(find.text('Offline Map Preview'), findsOneWidget);
    expect(find.text('Ward 4 Community Hall'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Depots (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Central Depot A'), findsOneWidget);

    // Add field pin as Member.
    await tester.tap(find.text('Add pin'));
    await tester.pumpAndSettle();

    final fields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.at(0), 'Harbor Aid Station');
    await tester.enterText(fields.at(1), 'Harbor Road');
    await tester.tap(find.widgetWithText(FilledButton, 'Add pin'));
    await tester.pumpAndSettle();

    expect(mapVm.totalCount, 6);

    // Guest role hides Add pin FAB.
    authVm.setRolePreview(UserRole.guest);
    await tester.pumpAndSettle();
    expect(find.text('Add pin'), findsNothing);
  });
}
