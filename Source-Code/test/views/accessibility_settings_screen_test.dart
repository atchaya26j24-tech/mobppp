import 'package:dropora/app.dart';
import 'package:dropora/core/routes/app_routes.dart';
import 'package:dropora/data/repositories/drop_repository.dart';
import 'package:dropora/data/services/local_storage_service.dart';
import 'package:dropora/data/services/offline_sync_service.dart';
import 'package:dropora/viewmodels/home_viewmodel.dart';
import 'package:dropora/viewmodels/settings_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
      'Language & Accessibility switches English to Tamil and toggles accessibility options',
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

    await tester.dragUntilVisible(
      find.text('Language & accessibility'),
      find.byType(ListView),
      const Offset(0, -250),
    );
    await tester.tap(find.text('Language & accessibility'));
    await tester.pumpAndSettle();

    expect(find.text('Language & Accessibility'), findsOneWidget);
    expect(find.text('Live localized preview'), findsOneWidget);

    // Switch to Tamil.
    await tester.tap(find.text('தமிழ் (Tamil)'));
    await tester.pumpAndSettle();

    expect(settingsVm.locale.languageCode, 'ta');
    expect(find.text('மொழி & அணுகல்தன்மை'), findsOneWidget);
    expect(find.text('நேரடி மொழி முன்னோட்டம்'), findsOneWidget);

    // Increase text size and toggle high contrast.
    await tester.tap(find.text('பெரியது (115%)'));
    await tester.pumpAndSettle();
    expect(settingsVm.textScaleFactor, 1.15);

    await tester.dragUntilVisible(
      find.text('உயர் மாறுபாடு'),
      find.byType(ListView),
      const Offset(0, -200),
    );
    await tester.tap(find.text('உயர் மாறுபாடு'));
    await tester.pumpAndSettle();
    expect(settingsVm.highContrast, isTrue);

    // Reset back to English defaults.
    await tester.dragUntilVisible(
      find.text('இயல்புநிலைக்கு மீட்டமை'),
      find.byType(ListView),
      const Offset(0, -200),
    );
    await tester.tap(find.text('இயல்புநிலைக்கு மீட்டமை'));
    await tester.pumpAndSettle();

    expect(settingsVm.locale.languageCode, 'en');
    expect(settingsVm.textScaleFactor, 1.0);
    expect(settingsVm.highContrast, isFalse);
  });
}
