import 'package:dropora/app.dart';
import 'package:dropora/core/routes/app_routes.dart';
import 'package:dropora/data/models/user_role.dart';
import 'package:dropora/data/repositories/auth_repository.dart';
import 'package:dropora/data/repositories/delivery_tracking_repository.dart';
import 'package:dropora/data/repositories/drop_repository.dart';
import 'package:dropora/data/services/auth_service.dart';
import 'package:dropora/data/services/delivery_tracking_service.dart';
import 'package:dropora/data/services/local_storage_service.dart';
import 'package:dropora/viewmodels/auth_viewmodel.dart';
import 'package:dropora/viewmodels/delivery_tracking_viewmodel.dart';
import 'package:dropora/viewmodels/home_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
      'Delivery tracking opens from Home, expands timeline, updates stage, and enforces RBAC',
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
    final trackingVm = DeliveryTrackingViewModel(
      LocalDeliveryTrackingRepository(LocalDeliveryTrackingService()),
    );
    await trackingVm.loadShipments();

    await tester.pumpWidget(
      DroporaApp(
        homeViewModel: homeVm,
        authRepository: authRepo,
        authViewModel: authVm,
        deliveryTrackingViewModel: trackingVm,
        initialRoute: AppRoutes.home,
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -280));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delivery tracking'));
    await tester.pumpAndSettle();

    expect(find.text('Delivery Tracking'), findsOneWidget);
    expect(find.text('DRP-2041'), findsOneWidget);

    // Expand timeline for first shipment.
    await tester.drag(find.byType(ListView), const Offset(0, -220));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Timeline (2)').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('North Junction'), findsOneWidget);

    // Mark first shipment delivered (Member allowed, no delete button).
    expect(find.byTooltip('Delete shipment'), findsNothing);
    await tester.ensureVisible(find.text('Deliver').first);
    await tester.tap(find.text('Deliver').first);
    await tester.pumpAndSettle();
    expect(trackingVm.deliveredCount, 2);

    // Admin sees Delete shipment; Guest is read-only.
    authVm.setRolePreview(UserRole.admin);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Delete shipment'), findsWidgets);

    authVm.setRolePreview(UserRole.guest);
    await tester.pumpAndSettle();
    expect(find.text('Dispatch'), findsNothing);
    expect(find.byTooltip('Delete shipment'), findsNothing);
  });
}
