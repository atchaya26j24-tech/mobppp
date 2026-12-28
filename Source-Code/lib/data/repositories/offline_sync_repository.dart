import 'package:dropora/data/models/sync_record.dart';
import 'package:dropora/data/services/offline_sync_service.dart';

abstract interface class OfflineSyncRepository {
  Future<List<SyncQueueItem>> loadQueue();
  Future<void> saveQueue(List<SyncQueueItem> items);
  Future<DateTime?> loadLastSyncedAt();
  Future<void> saveLastSyncedAt(DateTime timestamp);
  Future<void> clearCache();
}

class LocalOfflineSyncRepository implements OfflineSyncRepository {
  const LocalOfflineSyncRepository(this._service);

  final OfflineSyncService _service;

  @override
  Future<List<SyncQueueItem>> loadQueue() => _service.loadQueue();

  @override
  Future<void> saveQueue(List<SyncQueueItem> items) => _service.saveQueue(items);

  @override
  Future<DateTime?> loadLastSyncedAt() => _service.loadLastSyncedAt();

  @override
  Future<void> saveLastSyncedAt(DateTime timestamp) =>
      _service.saveLastSyncedAt(timestamp);

  @override
  Future<void> clearCache() => _service.clearCache();
}
