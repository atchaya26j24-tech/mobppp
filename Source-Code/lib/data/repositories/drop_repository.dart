import 'package:dropora/data/models/drop_item.dart';
import 'package:dropora/data/services/local_storage_service.dart';

/// Repository abstraction separating ViewModels from concrete storage sources.
abstract interface class DropRepository {
  Future<List<DropItem>> getItems();
  Future<void> saveAll(List<DropItem> items);
}

class LocalDropRepository implements DropRepository {
  LocalDropRepository(this._storageService);

  final LocalStorageService _storageService;

  @override
  Future<List<DropItem>> getItems() => _storageService.readItems();

  @override
  Future<void> saveAll(List<DropItem> items) =>
      _storageService.saveItems(items);
}
