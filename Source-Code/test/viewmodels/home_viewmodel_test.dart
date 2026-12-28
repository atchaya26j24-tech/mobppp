import 'package:dropora/data/models/drop_item.dart';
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
        category: 'Development',
        priority: ItemPriority.high,
      );
      expect(viewModel.items.length, 1);
      expect(viewModel.items.first.isCompleted, isFalse);
      expect(viewModel.completionRate, 0.0);

      await viewModel.toggleItem(viewModel.items.first.id);
      expect(viewModel.items.first.isCompleted, isTrue);
      expect(viewModel.completedCount, 1);
      expect(viewModel.completionRate, 1.0);
    });

    test('supports metrics, search, status filtering, and clearCompleted',
        () async {
      await viewModel.addItem(
        title: 'Design system',
        description: 'Colors and typography',
        category: 'Design',
      );
      await viewModel.addItem(
        title: 'Build dashboard',
        description: 'KPI summary cards',
        category: 'Development',
      );
      await viewModel.toggleItem(viewModel.items.first.id);

      expect(viewModel.totalCount, 2);
      expect(viewModel.completedCount, 1);
      expect(viewModel.activeCount, 1);
      expect(viewModel.completionRate, 0.5);

      viewModel.setFilter(ItemFilter.completed);
      expect(viewModel.filteredItems.map((i) => i.title), ['Design system']);

      viewModel.setFilter(ItemFilter.all);
      viewModel.setSearchQuery('dashboard');
      expect(viewModel.filteredItems.map((i) => i.title), ['Build dashboard']);

      viewModel.clearFilters();
      await viewModel.clearCompleted();
      expect(viewModel.totalCount, 1);
      expect(viewModel.items.first.title, 'Build dashboard');
    });

    test('ignores blank titles and updates selected tab', () async {
      await viewModel.addItem(title: '   ', description: 'ignored');
      expect(viewModel.items, isEmpty);

      viewModel.selectTab(1);
      expect(viewModel.selectedTabIndex, 1);
    });
  });
}
