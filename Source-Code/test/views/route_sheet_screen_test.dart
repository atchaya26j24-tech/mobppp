import 'package:dropora/app.dart';
import 'package:dropora/core/routes/app_routes.dart';
import 'package:dropora/data/repositories/drop_repository.dart';
import 'package:dropora/data/repositories/route_planning_repository.dart';
import 'package:dropora/data/services/local_storage_service.dart';
import 'package:dropora/data/services/route_planning_service.dart';
import 'package:dropora/viewmodels/home_viewmodel.dart';
import 'package:dropora/viewmodels/route_planning_viewmodel.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
      'Route sheet opens from Route Planner, toggles CSV, and copies export',
      (WidgetTester tester) async {
    String? copiedText;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copiedText = (call.arguments as Map<dynamic, dynamic>)['text'] as String?;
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
    final routeVm = RoutePlanningViewModel(
      LocalRoutePlanningRepository(LocalRoutePlanningService()),
    );
    await routeVm.loadRoute();

    await tester.pumpWidget(
      DroporaApp(
        homeViewModel: homeVm,
        routePlanningViewModel: routeVm,
        initialRoute: AppRoutes.routePlanner,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Route sheet'));
    await tester.pumpAndSettle();

    expect(find.text('Delivery Route Sheet'), findsOneWidget);
    expect(find.text('Central Relief Loop A'), findsOneWidget);
    expect(find.text('Manifest stops'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -1000));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('CSV'));
    await tester.tap(find.text('CSV'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Copy CSV'));
    await tester.tap(find.text('Copy CSV'));
    await tester.pumpAndSettle();

    expect(copiedText, isNotNull);
    expect(copiedText, startsWith('Stop,Location,Address,Coordinates'));
    expect(find.text('Copied CSV to clipboard.'), findsOneWidget);
  });
}
