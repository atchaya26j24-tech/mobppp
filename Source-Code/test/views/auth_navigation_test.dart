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
  testWidgets('auth screens navigate between login, register, reset, and home',
      (WidgetTester tester) async {
    final homeVm = HomeViewModel(
      LocalDropRepository(InMemoryLocalStorageService()),
    );
    final authVm = AuthViewModel(LocalAuthRepository(LocalAuthService()));

    await tester.pumpWidget(
      DroporaApp(
        homeViewModel: homeVm,
        authViewModel: authVm,
        initialRoute: AppRoutes.login,
      ),
    );

    expect(find.text('Welcome back'), findsOneWidget);

    await tester.ensureVisible(find.text('Forgot password?'));
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    expect(find.text('Forgot your password?'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'user@example.com');
    await tester.ensureVisible(find.text('Send reset link'));
    await tester.tap(find.text('Send reset link'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('user@example.com'),
      findsWidgets,
    );

    await tester.ensureVisible(find.text('Back to sign in'));
    await tester.tap(find.text('Back to sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Forgot your password?'), findsNothing);
    expect(find.text('Welcome back'), findsOneWidget);

    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(find.text('Join Dropora'), findsOneWidget);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Jordan Taylor');
    await tester.enterText(fields.at(1), 'jordan@example.com');
    await tester.enterText(fields.at(2), 'secret123');
    await tester.enterText(fields.at(3), 'secret123');

    await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Create account'));
    await tester.tap(find.widgetWithText(ElevatedButton, 'Create account'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome, Jordan'), findsOneWidget);
    expect(authVm.isAuthenticated, isTrue);

    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(authVm.isAuthenticated, isFalse);
  });

  testWidgets('continue as guest opens home', (WidgetTester tester) async {
    final homeVm = HomeViewModel(
      LocalDropRepository(InMemoryLocalStorageService()),
    );

    await tester.pumpWidget(
      DroporaApp(
        homeViewModel: homeVm,
        initialRoute: AppRoutes.login,
      ),
    );

    await tester.tap(find.text('Continue as guest'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome, Guest'), findsOneWidget);
  });
}
