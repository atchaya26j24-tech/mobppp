import 'package:dropora/app.dart';
import 'package:dropora/core/routes/app_routes.dart';
import 'package:dropora/data/repositories/drop_repository.dart';
import 'package:dropora/data/repositories/emergency_info_repository.dart';
import 'package:dropora/data/services/emergency_info_service.dart';
import 'package:dropora/data/services/local_storage_service.dart';
import 'package:dropora/viewmodels/emergency_info_viewmodel.dart';
import 'package:dropora/viewmodels/home_viewmodel.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
      'Emergency & Safety opens from Home, copies hotline, filters, and checks steps',
      (WidgetTester tester) async {
    String? copiedText;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copiedText =
            (call.arguments as Map<dynamic, dynamic>)['text'] as String?;
      }
      return null;
    });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    final homeVm = HomeViewModel(
      LocalDropRepository(InMemoryLocalStorageService()),
    );
    final emergencyVm = EmergencyInfoViewModel(
      const LocalEmergencyInfoRepository(LocalEmergencyInfoService()),
    );
    await emergencyVm.loadEmergencyInfo();

    await tester.pumpWidget(
      DroporaApp(
        homeViewModel: homeVm,
        emergencyInfoViewModel: emergencyVm,
        initialRoute: AppRoutes.home,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Emergency info'));
    await tester.pumpAndSettle();

    expect(find.text('Emergency & Safety'), findsOneWidget);
    expect(find.text('Safety readiness checklist'), findsOneWidget);
    expect(find.text('National Emergency Response'), findsOneWidget);

    // Copy emergency hotline 112.
    await tester.ensureVisible(find.byTooltip('Copy National Emergency Response'));
    await tester.tap(find.byTooltip('Copy National Emergency Response'));
    await tester.pumpAndSettle();
    expect(copiedText, '112');

    // Filter to Flood category and check off a safety guideline step.
    await tester.drag(find.byType(ListView), const Offset(0, 300));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Flood'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Flood'));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -350));
    await tester.pumpAndSettle();
    expect(find.text('Flood & Waterlogging Safety'), findsOneWidget);
    expect(find.text('Ambulance & Medical Aid'), findsNothing);

    await tester.ensureVisible(find.byType(Checkbox).first);
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();

    expect(emergencyVm.completedStepCount, 1);
    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(find.text('1 of 16 steps reviewed'), findsOneWidget);

    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(emergencyVm.completedStepCount, 0);
  });
}
