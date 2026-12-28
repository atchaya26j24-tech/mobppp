import 'package:dropora/data/models/inventory_item.dart';
import 'package:dropora/data/models/relief_request.dart';
import 'package:dropora/data/repositories/inventory_repository.dart';
import 'package:flutter/foundation.dart';

class InventoryViewModel extends ChangeNotifier {
  InventoryViewModel(this._repository);

  final InventoryRepository _repository;

  List<InventoryItem> _items = <InventoryItem>[];
  bool _isLoading = false;
  ReliefCategory? _categoryFilter;
  bool _lowStockOnly = false;
  String _searchQuery = '';
  int _nextId = 1;

  List<InventoryItem> get items => List<InventoryItem>.unmodifiable(_items);
  bool get isLoading => _isLoading;
  ReliefCategory? get categoryFilter => _categoryFilter;
  bool get lowStockOnly => _lowStockOnly;
  String get searchQuery => _searchQuery;

  int get totalSkus => _items.length;
  int get totalUnits => _items.fold(0, (sum, item) => sum + item.quantity);
  int get lowStockCount =>
      _items.where((item) => item.stockLevel == StockLevel.low).length;
  int get outOfStockCount =>
      _items.where((item) => item.stockLevel == StockLevel.outOfStock).length;
  int get alertCount => lowStockCount + outOfStockCount;

  List<InventoryItem> get filteredItems {
    final query = _searchQuery.trim().toLowerCase();
    final filtered = _items.where((item) {
      if (_categoryFilter != null && item.category != _categoryFilter) {
        return false;
      }
      if (_lowStockOnly && item.stockLevel == StockLevel.adequate) {
        return false;
      }
      if (query.isEmpty) return true;
      return item.name.toLowerCase().contains(query) ||
          item.location.toLowerCase().contains(query) ||
          item.unit.toLowerCase().contains(query) ||
          item.category.label.toLowerCase().contains(query);
    });
    return List<InventoryItem>.unmodifiable(filtered);
  }

  Future<void> loadItems() async {
    _isLoading = true;
    notifyListeners();
    try {
      _items = List<InventoryItem>.of(await _repository.getItems());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addItem({
    required String name,
    required ReliefCategory category,
    required int quantity,
    required String unit,
    required int reorderThreshold,
    required String location,
  }) async {
    final trimmedName = name.trim();
    final trimmedLocation = location.trim();
    final trimmedUnit = unit.trim();
    if (trimmedName.isEmpty ||
        trimmedLocation.isEmpty ||
        trimmedUnit.isEmpty ||
        quantity < 0 ||
        reorderThreshold < 0) {
      return false;
    }

    final next = InventoryItem(
      id: 'inv-${DateTime.now().microsecondsSinceEpoch}-${_nextId++}',
      name: trimmedName,
      category: category,
      quantity: quantity,
      unit: trimmedUnit,
      reorderThreshold: reorderThreshold,
      location: trimmedLocation,
      lastUpdated: DateTime.now(),
    );

    _items = <InventoryItem>[next, ..._items];
    await _repository.saveAll(_items);
    notifyListeners();
    return true;
  }

  Future<void> adjustQuantity(String id, int delta) async {
    _items = _items.map((item) {
      if (item.id != id) return item;
      final nextQty = (item.quantity + delta).clamp(0, 1000000);
      return item.copyWith(
        quantity: nextQty,
        lastUpdated: DateTime.now(),
      );
    }).toList();
    await _repository.saveAll(_items);
    notifyListeners();
  }

  Future<void> deleteItem(String id) async {
    _items = _items.where((item) => item.id != id).toList();
    await _repository.saveAll(_items);
    notifyListeners();
  }

  void setCategoryFilter(ReliefCategory? category) {
    if (_categoryFilter == category) return;
    _categoryFilter = category;
    notifyListeners();
  }

  void toggleLowStockOnly() {
    _lowStockOnly = !_lowStockOnly;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void clearFilters() {
    if (_categoryFilter == null && !_lowStockOnly && _searchQuery.isEmpty) {
      return;
    }
    _categoryFilter = null;
    _lowStockOnly = false;
    _searchQuery = '';
    notifyListeners();
  }
}
