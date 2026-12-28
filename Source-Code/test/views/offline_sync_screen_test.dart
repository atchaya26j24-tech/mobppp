import 'package:dropora/app.dart';
import 'package:dropora/core/routes/app_routes.dart';
import 'package:dropora/data/models/user_role.dart';
import 'package:dropora/data/repositories/auth_repository.dart';
import 'package:dropora/data/repositories/drop_repository.dart';
import 'package:dropora/data/repositories/offline_sync_repository.dart';
import 'package:dropora/data/services/auth_service.dart';
import 'package:dropora/data/services/local_storage_service.dart';
import 'package:dropora/data/services/offline_sync_service.dart';
import 'package:dropora/viewmodels/auth_viewmodel.dart';
import 'package:dropora/viewmodels/home_viewmodel.dart';
import 'package:dropora/viewmodels/offline_sync_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
      'Offline sync screen opens from Home, queues, syncs, and enforces RBAC',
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
    final syncVm = OfflineSyncViewModel(
      LocalOfflineSyncRepository(
        LocalOfflineSyncService(InMemoryCacheStore()),
      ),
    );
    await syncVm.loadSyncState();

    await tester.pumpWidget(
      DroporaApp(
        homeViewModel: homeVm,
        authRepository: authRepo,
        authViewModel: authVm,
        offlineSyncViewModel: syncVm,
        initialRoute: AppRoutes.home,
      ),
    );
    await tester.pumpAndSettle();

    await tester.dragUntilVisible(
      find.text('Offline storage & sync'),
      find.byType(ListView),
      const Offset(0, -250),
    );
    await tester.ensureVisible(find.text('Offline storage & sync'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Offline storage & sync'));
    await tester.pumpAndSettle();

    expect(find.text('Offline Storage & Sync'), findsOneWidget);
    expect(find.text('Online & ready'), findsOneWidget);
    expect(find.byTooltip('Remove sync record'), findsNothing);

    await tester.tap(find.text('Queue Change'));
    await tester.pumpAndSettle();
    expect(syncVm.pendingCount, 2);

    await tester.tap(find.text('Sync Now'));
    await tester.pumpAndSettle();
    expect(syncVm.unsyncedCount, 0);
    expect(syncVm.syncedCount, 4);

    // Admin sees delete icon; Guest hides Sync Now.
    authVm.setRolePreview(UserRole.admin);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -450));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove sync record'), findsWidgets);

    authVm.setRolePreview(UserRole.guest);
    await tester.pumpAndSettle();
    expect(find.text('Sync Now'), findsNothing);
    expect(find.byTooltip('Remove sync record'), findsNothing);
  });
}
