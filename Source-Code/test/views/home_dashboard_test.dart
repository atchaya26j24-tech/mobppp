import 'package:dropora/app.dart';
import 'package:dropora/core/routes/app_routes.dart';
import 'package:dropora/data/models/drop_item.dart';
import 'package:dropora/data/repositories/auth_repository.dart';
import 'package:dropora/data/repositories/drop_repository.dart';
import 'package:dropora/data/services/auth_service.dart';
import 'package:dropora/data/services/local_storage_service.dart';
import 'package:dropora/viewmodels/auth_viewmodel.dart';
import 'package:dropora/viewmodels/home_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Home dashboard displays KPIs, filters, and search results', (
    WidgetTester tester,
  ) async {
    final homeVm = HomeViewModel(
      LocalDropRepository(InMemoryLocalStorageService()),
    );
    await homeVm.addItem(
      title: 'Wire dashboard',
      description: 'Add progress card and metrics',
      category: 'Development',
      priority: ItemPriority.high,
    );
    await homeVm.addItem(
      title: 'Brand colors',
      description: 'Check contrast ratios',
      category: 'Design',
      priority: ItemPriority.low,
    );
    await homeVm.toggleItem(homeVm.items.first.id);

    final authRepo = LocalAuthRepository(LocalAuthService());
    final authVm = AuthViewModel(authRepo);
    await authVm.signUp(
      fullName: 'Atchaya Govind',
      email: 'atchaya@example.com',
      password: 'password123',
      confirmPassword: 'password123',
    );

    await tester.pumpWidget(
      DroporaApp(
        homeViewModel: homeVm,
        authRepository: authRepo,
        authViewModel: authVm,
        initialRoute: AppRoutes.home,
      ),
    );

    expect(find.text('Welcome, Atchaya'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('1 of 2 done'), findsOneWidget);

    await tester.dragUntilVisible(
      find.widgetWithText(ChoiceChip, 'Done'),
      find.byType(ListView),
      const Offset(0, -250),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Done'));
    await tester.pumpAndSettle();
    await tester.dragUntilVisible(
      find.text('Wire dashboard'),
      find.byType(ListView),
      const Offset(0, -180),
    );
    expect(find.text('Wire dashboard'), findsOneWidget);
    expect(find.text('Brand colors'), findsNothing);

    await tester.dragUntilVisible(
      find.widgetWithText(ChoiceChip, 'All'),
      find.byType(ListView),
      const Offset(0, 180),
    );
    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField).first,
      'Design',
    );
    await tester.pumpAndSettle();
    await tester.dragUntilVisible(
      find.text('Brand colors'),
      find.byType(ListView),
      const Offset(0, -180),
    );
    expect(find.text('Brand colors'), findsOneWidget);
    expect(find.text('Wire dashboard'), findsNothing);
  });
}
