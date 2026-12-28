import 'package:dropora/data/models/inventory_item.dart';
import 'package:dropora/data/services/inventory_service.dart';

abstract interface class InventoryRepository {
  Future<List<InventoryItem>> getItems();
  Future<void> saveAll(List<InventoryItem> items);
}

class LocalInventoryRepository implements InventoryRepository {
  LocalInventoryRepository(this._service);

  final InventoryService _service;

  @override
  Future<List<InventoryItem>> getItems() => _service.fetchItems();

  @override
  Future<void> saveAll(List<InventoryItem> items) => _service.saveItems(items);
}
