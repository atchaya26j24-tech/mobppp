import 'package:dropora/app.dart';
import 'package:dropora/core/routes/app_routes.dart';
import 'package:dropora/data/repositories/drop_repository.dart';
import 'package:dropora/data/repositories/reports_repository.dart';
import 'package:dropora/data/services/local_storage_service.dart';
import 'package:dropora/data/services/reports_service.dart';
import 'package:dropora/viewmodels/home_viewmodel.dart';
import 'package:dropora/viewmodels/reports_viewmodel.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
      'Reports screen opens from Home, displays analytics, filters, and copies CSV',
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
    final reportsVm = ReportsViewModel(
      const LocalReportsRepository(LocalReportsService()),
    );
    await reportsVm.loadReports();

    await tester.pumpWidget(
      DroporaApp(
        homeViewModel: homeVm,
        reportsViewModel: reportsVm,
        initialRoute: AppRoutes.home,
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -450));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Reports & analytics'));
    await tester.tap(find.text('Reports & analytics'));
    await tester.pumpAndSettle();

    expect(find.text('Reports & Analytics'), findsOneWidget);
    expect(find.text('80%'), findsOneWidget);
    expect(find.text('175'), findsOneWidget);
    expect(find.text('Units by category'), findsOneWidget);

    await tester.tap(find.text('Copy CSV'));
    await tester.pumpAndSettle();
    expect(copiedText, startsWith('TrackingCode,Date,Destination'));

    await tester.drag(find.byType(ListView), const Offset(0, -450));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Delayed'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Delayed'));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -250));
    await tester.pumpAndSettle();
    expect(find.textContaining('DRP-2037'), findsOneWidget);
    expect(find.textContaining('DRP-2039'), findsNothing);
  });
}
