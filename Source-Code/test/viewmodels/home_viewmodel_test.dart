import 'package:dropora/data/repositories/drop_repository.dart';
import 'package:dropora/data/services/local_storage_service.dart';
import 'package:dropora/viewmodels/home_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HomeViewModel', () {
    late HomeViewModel viewModel;

    setUp(() {
      viewModel = HomeViewModel(
        LocalDropRepository(InMemoryLocalStorageService()),
      );
    });

    test('starts empty and adds/toggles items', () async {
      await viewModel.loadItems();
      expect(viewModel.items, isEmpty);

      await viewModel.addItem(
        title: 'Setup MVVM',
        description: 'Verify repository and ViewModel flow',
      );
      expect(viewModel.items.length, 1);
      expect(viewModel.items.first.isCompleted, isFalse);

      await viewModel.toggleItem(viewModel.items.first.id);
      expect(viewModel.items.first.isCompleted, isTrue);
    });

    test('ignores blank titles and updates selected tab', () async {
      await viewModel.addItem(title: '   ', description: 'ignored');
      expect(viewModel.items, isEmpty);

      viewModel.selectTab(1);
      expect(viewModel.selectedTabIndex, 1);
    });
  });
}
