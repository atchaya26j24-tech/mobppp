import 'package:dropora/data/models/drop_item.dart';

/// Offline-first local storage contract for the data layer.
abstract interface class LocalStorageService {
  Future<List<DropItem>> readItems();
  Future<void> saveItems(List<DropItem> items);
}

/// Default in-memory implementation used until persistent storage is wired.
class InMemoryLocalStorageService implements LocalStorageService {
  final List<DropItem> _items = <DropItem>[];

  @override
  Future<List<DropItem>> readItems() async {
    return List<DropItem>.unmodifiable(_items);
  }

  @override
  Future<void> saveItems(List<DropItem> items) async {
    _items
      ..clear()
      ..addAll(items);
  }
}
