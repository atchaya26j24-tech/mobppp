import 'package:dropora/app.dart';
import 'package:dropora/core/routes/app_routes.dart';
import 'package:dropora/data/models/user_role.dart';
import 'package:dropora/data/repositories/auth_repository.dart';
import 'package:dropora/data/repositories/drop_repository.dart';
import 'package:dropora/data/repositories/reports_repository.dart';
import 'package:dropora/data/services/auth_service.dart';
import 'package:dropora/data/services/local_storage_service.dart';
import 'package:dropora/data/services/offline_sync_service.dart';
import 'package:dropora/data/services/reports_service.dart';
import 'package:dropora/viewmodels/auth_viewmodel.dart';
import 'package:dropora/viewmodels/home_viewmodel.dart';
import 'package:dropora/viewmodels/reports_viewmodel.dart';
import 'package:dropora/viewmodels/settings_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Dropora end-to-end integration tests', () {
    testWidgets(
      'Flow 1: splash -> onboarding -> register -> relief & inventory -> profile security -> sign out',
      (WidgetTester tester) async {
        final homeVm = HomeViewModel(
          LocalDropRepository(InMemoryLocalStorageService()),
        );

        await tester.pumpWidget(
          DroporaApp(
            homeViewModel: homeVm,
            splashDuration: const Duration(milliseconds: 40),
          ),
        );

        // Splash -> Onboarding
        await tester.pump(const Duration(milliseconds: 60));
        await tester.pumpAndSettle();
        expect(find.text('Capture ideas anywhere'), findsOneWidget);

        await tester.tap(find.text('Skip'));
        await tester.pumpAndSettle();
        expect(find.text('Welcome back'), findsOneWidget);

        // Register a new Member account
        await tester.ensureVisible(find.text('Create account'));
        await tester.tap(find.text('Create account'));
        await tester.pumpAndSettle();

        final fields = find.byType(TextField);
        await tester.enterText(fields.at(0), 'Maya Krishnan');
        await tester.enterText(fields.at(1), 'maya@dropora.org');
        await tester.enterText(fields.at(2), 'ReliefPass1!');
        await tester.enterText(fields.at(3), 'ReliefPass1!');
        await tester.ensureVisible(
          find.widgetWithText(ElevatedButton, 'Create account'),
        );
        await tester.tap(find.widgetWithText(ElevatedButton, 'Create account'));
        await tester.pumpAndSettle();

        expect(find.text('Welcome, Maya'), findsOneWidget);

        // Navigate through Relief and Inventory tabs
        await tester.tap(find.text('Relief'));
        await tester.pumpAndSettle();
        expect(find.text('Clean drinking water supply'), findsOneWidget);

        await tester.tap(find.text('Inventory'));
        await tester.pumpAndSettle();
        expect(find.text('Bottled drinking water'), findsOneWidget);

        // Profile shows user identity & Security & privacy card
        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();
        expect(find.text('Maya Krishnan'), findsOneWidget);
        await tester.dragUntilVisible(
          find.text('Security & privacy'),
          find.byType(ListView),
          const Offset(0, -250),
        );
        expect(find.text('Security & privacy'), findsOneWidget);

        // Sign out returns to login
        await tester.tap(find.byTooltip('Sign out'));
        await tester.pumpAndSettle();
        expect(find.text('Welcome back'), findsOneWidget);
      },
    );

    testWidgets(
      'Flow 2: admin navigates Route Planner -> Route Sheet -> Reports & verifies Clear filters resets search field',
      (WidgetTester tester) async {
        final homeVm = HomeViewModel(
          LocalDropRepository(InMemoryLocalStorageService()),
        );
        final authRepo = LocalAuthRepository(LocalAuthService());
        final authVm = AuthViewModel(authRepo);
        await authVm.signUp(
          fullName: 'Lead Coordinator',
          email: 'lead@dropora.org',
          password: 'LeadPassword1!',
          confirmPassword: 'LeadPassword1!',
        );
        authVm.setRolePreview(UserRole.admin);

        final reportsVm = ReportsViewModel(
          const LocalReportsRepository(LocalReportsService()),
        );
        await reportsVm.loadReports();

        await tester.pumpWidget(
          DroporaApp(
            homeViewModel: homeVm,
            authRepository: authRepo,
            authViewModel: authVm,
            reportsViewModel: reportsVm,
            initialRoute: AppRoutes.routePlanner,
          ),
        );
        await tester.pumpAndSettle();

        // Optimize route and open route sheet
        await tester.tap(find.text('Optimize'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Route sheet'));
        await tester.pumpAndSettle();
        expect(find.text('Delivery Route Sheet'), findsOneWidget);
        expect(find.text('Download PDF'), findsOneWidget);

        // Navigate directly to Reports screen via Navigator
        final navigator = tester.state<NavigatorState>(find.byType(Navigator));
        navigator.pushNamed(AppRoutes.reports);
        await tester.pumpAndSettle();
        expect(find.text('Reports & Analytics'), findsOneWidget);

        // Scroll to search field and enter a query with no matches
        await tester.drag(find.byType(ListView), const Offset(0, -500));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'NONEXISTENT-XYZ');
        await tester.pumpAndSettle();
        expect(find.text('No history records found'), findsOneWidget);

        // Tap Clear filters — regression check: search box text must clear too
        await tester.ensureVisible(find.text('Clear filters'));
        await tester.tap(find.text('Clear filters'));
        await tester.pumpAndSettle();
        final searchField = tester.widget<TextField>(find.byType(TextField));
        expect(searchField.controller?.text, isEmpty);
        expect(find.text('No history records found'), findsNothing);
      },
    );

    testWidgets(
      'Flow 3: Tamil localization and accessibility settings apply globally on HomeScreen',
      (WidgetTester tester) async {
        final homeVm = HomeViewModel(
          LocalDropRepository(InMemoryLocalStorageService()),
        );
        final settingsVm = SettingsViewModel(InMemoryCacheStore());

        await tester.pumpWidget(
          DroporaApp(
            homeViewModel: homeVm,
            settingsViewModel: settingsVm,
            initialRoute: AppRoutes.home,
          ),
        );
        await tester.pumpAndSettle();

        // Open Language & accessibility from Home quick access
        await tester.dragUntilVisible(
          find.text('Language & accessibility'),
          find.byType(ListView),
          const Offset(0, -250),
        );
        await tester.tap(find.text('Language & accessibility'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('தமிழ் (Tamil)'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('மிகப் பெரியது (130%)'));
        await tester.pumpAndSettle();
        await tester.dragUntilVisible(
          find.text('உயர் மாறுபாடு'),
          find.byType(ListView),
          const Offset(0, -200),
        );
        await tester.tap(find.text('உயர் மாறுபாடு'));
        await tester.pumpAndSettle();
        await tester.dragUntilVisible(
          find.text('இயக்கத்தைக் குறை'),
          find.byType(ListView),
          const Offset(0, -200),
        );
        await tester.tap(find.text('இயக்கத்தைக் குறை'));
        await tester.pumpAndSettle();

        // Return Home and confirm global localization + media query overrides
        await tester.pageBack();
        await tester.pumpAndSettle();

        expect(find.text('முகப்பு'), findsOneWidget);
        expect(find.text('நிவாரணம்'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('அறிக்கைகள் & பகுப்பாய்வு'),
          -150,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('அறிக்கைகள் & பகுப்பாய்வு'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('வணக்கம், Guest'),
          -200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('வணக்கம், Guest'), findsOneWidget);
        final mq = MediaQuery.of(tester.element(find.byType(Scaffold).last));
        expect(mq.textScaler.scale(10), closeTo(13.0, 0.01));
        expect(mq.disableAnimations, isTrue);
      },
    );

    testWidgets(
      'Flow 4: DroporaApp preserves fallback ViewModel state across parent rebuilds',
      (WidgetTester tester) async {
        final homeVm = HomeViewModel(
          LocalDropRepository(InMemoryLocalStorageService()),
        );
        final trigger = ValueNotifier<int>(0);
        addTearDown(trigger.dispose);

        await tester.pumpWidget(
          ValueListenableBuilder<int>(
            valueListenable: trigger,
            builder: (context, _, _) => DroporaApp(
              homeViewModel: homeVm,
              initialRoute: AppRoutes.accessibilitySettings,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Change language on DroporaApp's internally-created SettingsViewModel
        await tester.tap(find.text('தமிழ் (Tamil)'));
        await tester.pumpAndSettle();
        expect(find.text('மொழி & அணுகல்தன்மை'), findsOneWidget);

        // Force parent rebuild — previously this recreated fallback ViewModels
        // and silently reset the app back to English!
        trigger.value++;
        await tester.pumpAndSettle();

        expect(find.text('மொழி & அணுகல்தன்மை'), findsOneWidget);
      },
    );
  });
}
