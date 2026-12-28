import 'package:dropora/app.dart';
import 'package:dropora/core/routes/app_routes.dart';
import 'package:dropora/data/models/user_role.dart';
import 'package:dropora/data/repositories/auth_repository.dart';
import 'package:dropora/data/repositories/drop_repository.dart';
import 'package:dropora/data/repositories/inventory_repository.dart';
import 'package:dropora/data/services/auth_service.dart';
import 'package:dropora/data/services/inventory_service.dart';
import 'package:dropora/data/services/local_storage_service.dart';
import 'package:dropora/viewmodels/auth_viewmodel.dart';
import 'package:dropora/viewmodels/home_viewmodel.dart';
import 'package:dropora/viewmodels/inventory_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
      'Inventory tab filters low stock, adjusts quantity, and enforces RBAC',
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
    final inventoryVm = InventoryViewModel(
      LocalInventoryRepository(LocalInventoryService()),
    );
    await inventoryVm.loadItems();

    await tester.pumpWidget(
      DroporaApp(
        homeViewModel: homeVm,
        authRepository: authRepo,
        authViewModel: authVm,
        inventoryViewModel: inventoryVm,
        initialRoute: AppRoutes.home,
      ),
    );

    await tester.tap(find.text('Inventory'));
    await tester.pumpAndSettle();

    expect(find.text('Resource inventory'), findsOneWidget);
    expect(find.text('Bottled drinking water'), findsOneWidget);
    // Member can adjust stock, cannot delete supplies.
    expect(find.byTooltip('Increase quantity'), findsWidgets);
    expect(find.byTooltip('Delete supply'), findsNothing);

    await tester.drag(find.byType(ListView), const Offset(0, -240));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'Low stock'));
    await tester.pumpAndSettle();
    expect(find.text('Bottled drinking water'), findsOneWidget);
    expect(find.text('First-aid trauma kits'), findsNothing);

    // Increment Bottled drinking water from 12 to 13.
    await tester.tap(find.byTooltip('Increase quantity').first);
    await tester.pumpAndSettle();
    expect(find.text('13 crates'), findsOneWidget);

    // Add a new supply item via AddInventoryItemSheet.
    await tester.drag(find.byType(ListView), const Offset(0, 240));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New supply'));
    await tester.pumpAndSettle();

    final fields = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.at(0), 'Water purification tablets');
    await tester.enterText(fields.at(1), 'South Relief Hub');
    await tester.enterText(fields.at(2), '5');
    await tester.enterText(fields.at(3), 'boxes');
    await tester.enterText(fields.at(4), '15');
    await tester.ensureVisible(find.text('Add supply'));
    await tester.tap(find.text('Add supply'));
    await tester.pumpAndSettle();
    expect(inventoryVm.totalSkus, 5);

    // Admin sees Delete supply; Guest is read-only.
    authVm.setRolePreview(UserRole.admin);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Delete supply'), findsWidgets);

    authVm.setRolePreview(UserRole.guest);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Increase quantity'), findsNothing);
    expect(find.text('New supply'), findsNothing);
  });
}
