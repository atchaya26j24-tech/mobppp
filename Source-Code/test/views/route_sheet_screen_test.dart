import 'dart:convert';

import 'package:dropora/app.dart';
import 'package:dropora/core/routes/app_routes.dart';
import 'package:dropora/data/repositories/drop_repository.dart';
import 'package:dropora/data/repositories/route_planning_repository.dart';
import 'package:dropora/data/services/local_storage_service.dart';
import 'package:dropora/data/services/pdf_export_service.dart';
import 'package:dropora/data/services/route_planning_service.dart';
import 'package:dropora/viewmodels/home_viewmodel.dart';
import 'package:dropora/viewmodels/route_planning_viewmodel.dart';
import 'package:dropora/views/screens/route_sheet_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakePdfExportService implements PdfExportService {
  Uint8List? downloadedBytes;
  String? downloadedFileName;
  Uint8List? sharedBytes;
  String? sharedFileName;

  @override
  Future<bool> downloadPdf({
    required Uint8List bytes,
    required String fileName,
  }) async {
    downloadedBytes = bytes;
    downloadedFileName = fileName;
    return true;
  }

  @override
  Future<bool> sharePdf({
    required Uint8List bytes,
    required String fileName,
  }) async {
    sharedBytes = bytes;
    sharedFileName = fileName;
    return true;
  }
}

void main() {
  testWidgets(
      'Route sheet opens from Route Planner, toggles CSV, and copies export',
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
    expect(find.text('Download PDF'), findsOneWidget);
    expect(find.text('Share PDF'), findsOneWidget);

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

  testWidgets('Route sheet downloads and shares valid PDF documents',
      (WidgetTester tester) async {
    final routeVm = RoutePlanningViewModel(
      LocalRoutePlanningRepository(LocalRoutePlanningService()),
    );
    await routeVm.loadRoute();
    final fakePdf = _FakePdfExportService();

    await tester.pumpWidget(
      MaterialApp(
        home: RouteSheetScreen(
          viewModel: routeVm,
          pdfExportService: fakePdf,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Download PDF'));
    await tester.pumpAndSettle();
    expect(fakePdf.downloadedFileName, endsWith('.pdf'));
    expect(ascii.decode(fakePdf.downloadedBytes!.sublist(0, 5)), '%PDF-');
    expect(
      find.text('PDF ready: ${fakePdf.downloadedFileName}'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(OutlinedButton, 'Share PDF'));
    await tester.pumpAndSettle();
    expect(fakePdf.sharedFileName, endsWith('.pdf'));
    expect(ascii.decode(fakePdf.sharedBytes!.sublist(0, 5)), '%PDF-');
    expect(
      find.text('Shared ${fakePdf.sharedFileName}'),
      findsOneWidget,
    );
  });
}
