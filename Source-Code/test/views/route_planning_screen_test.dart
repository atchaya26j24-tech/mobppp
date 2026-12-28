import 'package:dropora/app.dart';
import 'package:dropora/core/routes/app_routes.dart';
import 'package:dropora/data/models/user_role.dart';
import 'package:dropora/data/repositories/auth_repository.dart';
import 'package:dropora/data/repositories/drop_repository.dart';
import 'package:dropora/data/repositories/route_planning_repository.dart';
import 'package:dropora/data/services/auth_service.dart';
import 'package:dropora/data/services/local_storage_service.dart';
import 'package:dropora/data/services/route_planning_service.dart';
import 'package:dropora/viewmodels/auth_viewmodel.dart';
import 'package:dropora/viewmodels/home_viewmodel.dart';
import 'package:dropora/viewmodels/route_planning_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
      'Route Planner opens from Relief Map, optimizes, adds stop, and enforces RBAC',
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
    final routeVm = RoutePlanningViewModel(
      LocalRoutePlanningRepository(LocalRoutePlanningService()),
    );
    await routeVm.loadRoute();

    await tester.pumpWidget(
      DroporaApp(
        homeViewModel: homeVm,
        authRepository: authRepo,
        authViewModel: authVm,
        routePlanningViewModel: routeVm,
        initialRoute: AppRoutes.map,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Route planner'));
    await tester.pumpAndSettle();

    expect(find.text('Route Planner'), findsOneWidget);
    expect(find.text('Central Relief Loop A'), findsOneWidget);
    expect(find.text('Optimize'), findsOneWidget);
    expect(find.text('Smart 2-Opt'), findsOneWidget);
    expect(find.text('Nearest'), findsOneWidget);
    expect(find.text('Priority'), findsOneWidget);
    expect(find.text('Origin'), findsOneWidget);

    await tester.tap(find.text('Optimize'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Smart 2-Opt:'), findsOneWidget);

    // Add a new stop via AddDeliveryStopSheet.
    await tester.tap(find.text('Add stop'));
    await tester.pumpAndSettle();

    final fields = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.at(0), 'South Harbor Shelter');
    await tester.enterText(fields.at(1), 'Harbor Road');
    await tester.enterText(fields.at(2), '20 ration packs');
    await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Add stop'));
    await tester.tap(find.widgetWithText(ElevatedButton, 'Add stop'));
    await tester.pumpAndSettle();

    expect(routeVm.totalStops, 5);

    // Admin sees Remove stop; Guest is read-only.
    authVm.setRolePreview(UserRole.admin);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove stop'), findsWidgets);

    authVm.setRolePreview(UserRole.guest);
    await tester.pumpAndSettle();
    expect(find.text('Optimize'), findsNothing);
    expect(find.text('Add stop'), findsNothing);
  });
}
