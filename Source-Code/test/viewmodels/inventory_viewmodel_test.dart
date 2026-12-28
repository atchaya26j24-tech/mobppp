import 'package:dropora/data/models/inventory_item.dart';
import 'package:dropora/data/models/relief_request.dart';
import 'package:dropora/data/repositories/inventory_repository.dart';
import 'package:dropora/data/services/inventory_service.dart';
import 'package:dropora/viewmodels/inventory_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('InventoryViewModel', () {
    late InventoryViewModel viewModel;

    setUp(() {
      viewModel = InventoryViewModel(
        LocalInventoryRepository(LocalInventoryService()),
      );
    });

    test('loads seeded supplies and computes stock metrics', () async {
      await viewModel.loadItems();

      expect(viewModel.totalSkus, 4);
      expect(viewModel.totalUnits, 145);
      expect(viewModel.lowStockCount, 1);
      expect(viewModel.outOfStockCount, 1);
      expect(viewModel.alertCount, 2);
    });

    test('adds, adjusts (clamped at 0), filters, and deletes supplies',
        () async {
      await viewModel.loadItems();

      final invalid = await viewModel.addItem(
        name: '',
        category: ReliefCategory.water,
        quantity: 10,
        unit: 'crates',
        reorderThreshold: 5,
        location: 'Depot B',
      );
      expect(invalid, isFalse);

      final added = await viewModel.addItem(
        name: 'Solar torches',
        category: ReliefCategory.rescue,
        quantity: 5,
        unit: 'units',
        reorderThreshold: 10,
        location: 'Depot B',
      );
      expect(added, isTrue);
      expect(viewModel.totalSkus, 5);
      expect(viewModel.lowStockCount, 2);

      final id = viewModel.items.first.id;
      await viewModel.adjustQuantity(id, -10);
      expect(viewModel.items.first.quantity, 0);
      expect(viewModel.items.first.stockLevel, StockLevel.outOfStock);

      await viewModel.adjustQuantity(id, 15);
      expect(viewModel.items.first.quantity, 15);
      expect(viewModel.items.first.stockLevel, StockLevel.adequate);

      viewModel.toggleLowStockOnly();
      expect(viewModel.filteredItems.length, 2);

      viewModel.clearFilters();
      viewModel.setSearchQuery('torches');
      expect(viewModel.filteredItems.length, 1);

      await viewModel.deleteItem(id);
      expect(viewModel.totalSkus, 4);
    });
  });
}
