import 'package:dropora/app.dart';
import 'package:dropora/core/routes/app_routes.dart';
import 'package:dropora/data/repositories/drop_repository.dart';
import 'package:dropora/data/services/local_storage_service.dart';
import 'package:dropora/viewmodels/home_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Dropora MVVM smoke test adds an item', (
    WidgetTester tester,
  ) async {
    final viewModel = HomeViewModel(
      LocalDropRepository(InMemoryLocalStorageService()),
    );

    await tester.pumpWidget(
      DroporaApp(
        homeViewModel: viewModel,
        initialRoute: AppRoutes.home,
      ),
    );

    expect(find.text('Dropora'), findsOneWidget);
    expect(find.textContaining('MVVM architecture ready'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('Item 1'), findsOneWidget);
  });
}
