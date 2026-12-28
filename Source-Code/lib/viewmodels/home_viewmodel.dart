import 'package:flutter/foundation.dart';
import 'package:dropora/data/models/drop_item.dart';
import 'package:dropora/data/repositories/drop_repository.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel(this._repository);

  final DropRepository _repository;

  List<DropItem> _items = <DropItem>[];
  bool _isLoading = false;
  int _selectedTabIndex = 0;

  List<DropItem> get items => List<DropItem>.unmodifiable(_items);
  bool get isLoading => _isLoading;
  int get selectedTabIndex => _selectedTabIndex;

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
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) return;

    final nextItem = DropItem(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: trimmedTitle,
      description: description.trim(),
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

  void selectTab(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    notifyListeners();
  }
}
