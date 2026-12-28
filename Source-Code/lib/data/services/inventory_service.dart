import 'package:dropora/data/models/inventory_item.dart';
import 'package:dropora/data/models/relief_request.dart';

abstract interface class InventoryService {
  Future<List<InventoryItem>> fetchItems();
  Future<void> saveItems(List<InventoryItem> items);
}

class LocalInventoryService implements InventoryService {
  LocalInventoryService({bool seedSamples = true})
      : _items = seedSamples
            ? List<InventoryItem>.of(_initialSamples)
            : <InventoryItem>[];

  static final List<InventoryItem> _initialSamples = [
    InventoryItem(
      id: 'inv-1',
      name: 'Bottled drinking water',
      category: ReliefCategory.water,
      quantity: 12,
      unit: 'crates',
      reorderThreshold: 20,
      location: 'Central Depot A',
      lastUpdated: DateTime(2026, 12, 28, 9, 30),
    ),
    InventoryItem(
      id: 'inv-2',
      name: 'First-aid trauma kits',
      category: ReliefCategory.medical,
      quantity: 48,
      unit: 'kits',
      reorderThreshold: 15,
      location: 'Medical Hub East',
      lastUpdated: DateTime(2026, 12, 28, 8, 50),
    ),
    InventoryItem(
      id: 'inv-3',
      name: 'Dry food ration packs',
      category: ReliefCategory.food,
      quantity: 85,
      unit: 'packs',
      reorderThreshold: 30,
      location: 'North Shelter Store',
      lastUpdated: DateTime(2026, 12, 27, 18, 10),
    ),
    InventoryItem(
      id: 'inv-4',
      name: 'Thermal blankets',
      category: ReliefCategory.shelter,
      quantity: 0,
      unit: 'units',
      reorderThreshold: 25,
      location: 'Ward 4 Annex',
      lastUpdated: DateTime(2026, 12, 27, 16, 00),
    ),
  ];

  final List<InventoryItem> _items;

  @override
  Future<List<InventoryItem>> fetchItems() async {
    return List<InventoryItem>.unmodifiable(_items);
  }

  @override
  Future<void> saveItems(List<InventoryItem> items) async {
    _items
      ..clear()
      ..addAll(items);
  }
}
