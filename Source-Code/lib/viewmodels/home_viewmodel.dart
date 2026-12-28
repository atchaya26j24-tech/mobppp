import 'package:dropora/data/models/drop_item.dart';
import 'package:dropora/data/repositories/drop_repository.dart';
import 'package:flutter/foundation.dart';

enum ItemFilter {
  all,
  active,
  completed;

  String get label => switch (this) {
        ItemFilter.all => 'All',
        ItemFilter.active => 'Active',
        ItemFilter.completed => 'Done',
      };
}

class HomeViewModel extends ChangeNotifier {
  HomeViewModel(this._repository);

  final DropRepository _repository;

  List<DropItem> _items = <DropItem>[];
  bool _isLoading = false;
  int _selectedTabIndex = 0;
  ItemFilter _activeFilter = ItemFilter.all;
  String _searchQuery = '';
  int _nextId = 1;

  List<DropItem> get items => List<DropItem>.unmodifiable(_items);
  bool get isLoading => _isLoading;
  int get selectedTabIndex => _selectedTabIndex;
  ItemFilter get activeFilter => _activeFilter;
  String get searchQuery => _searchQuery;

  int get totalCount => _items.length;
  int get completedCount => _items.where((item) => item.isCompleted).length;
  int get activeCount => totalCount - completedCount;
  double get completionRate =>
      totalCount == 0 ? 0.0 : completedCount / totalCount;

  List<DropItem> get filteredItems {
    final normalizedQuery = _searchQuery.trim().toLowerCase();
    final filtered = _items.where((item) {
      final matchesFilter = switch (_activeFilter) {
        ItemFilter.all => true,
        ItemFilter.active => !item.isCompleted,
        ItemFilter.completed => item.isCompleted,
      };
      if (!matchesFilter) return false;
      if (normalizedQuery.isEmpty) return true;
      return item.title.toLowerCase().contains(normalizedQuery) ||
          item.description.toLowerCase().contains(normalizedQuery) ||
          item.category.toLowerCase().contains(normalizedQuery);
    });
    return List<DropItem>.unmodifiable(filtered);
  }

  Future<void> loadItems() async {
    _isLoading = true;
    notifyListeners();

    try {
      _items = List<DropItem>.of(await _repository.getItems());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addItem({
    required String title,
    required String description,
    String category = 'General',
    ItemPriority priority = ItemPriority.medium,
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) return;

    final nextItem = DropItem(
      id: '${DateTime.now().microsecondsSinceEpoch}-${_nextId++}',
      title: trimmedTitle,
      description: description.trim(),
      category: category.trim().isEmpty ? 'General' : category.trim(),
      priority: priority,
    );

    _items = <DropItem>[..._items, nextItem];
    await _repository.saveAll(_items);
    notifyListeners();
  }

  Future<void> toggleItem(String id) async {
    _items = _items
        .map(
          (item) => item.id == id
              ? item.copyWith(isCompleted: !item.isCompleted)
              : item,
        )
        .toList();
    await _repository.saveAll(_items);
    notifyListeners();
  }

  Future<void> deleteItem(String id) async {
    _items = _items.where((item) => item.id != id).toList();
    await _repository.saveAll(_items);
    notifyListeners();
  }

  Future<void> clearCompleted() async {
    if (completedCount == 0) return;
    _items = _items.where((item) => !item.isCompleted).toList();
    await _repository.saveAll(_items);
    notifyListeners();
  }

  void setFilter(ItemFilter filter) {
    if (_activeFilter == filter) return;
    _activeFilter = filter;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void clearFilters() {
    if (_activeFilter == ItemFilter.all && _searchQuery.isEmpty) return;
    _activeFilter = ItemFilter.all;
    _searchQuery = '';
    notifyListeners();
  }

  void selectTab(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    notifyListeners();
  }
}
