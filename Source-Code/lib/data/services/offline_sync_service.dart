import 'dart:convert';

import 'package:dropora/data/models/sync_record.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Simple key/value persistence abstraction for offline storage.
abstract interface class OfflineCacheStore {
  Future<String?> readString(String key);
  Future<void> writeString(String key, String value);
  Future<void> remove(String key);
}

/// Persistent cache backed by [SharedPreferences] (Android + Web).
class SharedPreferencesCacheStore implements OfflineCacheStore {
  const SharedPreferencesCacheStore();

  @override
  Future<String?> readString(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  @override
  Future<void> writeString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  @override
  Future<void> remove(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }
}

/// Fast in-memory cache store used in unit and widget tests.
class InMemoryCacheStore implements OfflineCacheStore {
  final Map<String, String> _values = <String, String>{};

  @override
  Future<String?> readString(String key) async => _values[key];

  @override
  Future<void> writeString(String key, String value) async {
    _values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _values.remove(key);
  }
}

abstract interface class OfflineSyncService {
  Future<List<SyncQueueItem>> loadQueue();
  Future<void> saveQueue(List<SyncQueueItem> items);
  Future<DateTime?> loadLastSyncedAt();
  Future<void> saveLastSyncedAt(DateTime timestamp);
  Future<void> clearCache();
}

class LocalOfflineSyncService implements OfflineSyncService {
  LocalOfflineSyncService(
    this._store, {
    this.seedSamples = true,
  });

  static const String queueKey = 'dropora_offline_sync_queue_v1';
  static const String lastSyncKey = 'dropora_offline_last_synced_v1';

  final OfflineCacheStore _store;
  final bool seedSamples;

  static final List<SyncQueueItem> _initialSamples = [
    SyncQueueItem(
      id: 'sync-1',
      entityType: 'ReliefRequest',
      entityId: 'rel-1',
      operation: SyncOperationType.create,
      summary: 'Clean drinking water supply for Ward 4 Hall',
      createdAt: DateTime(2026, 12, 28, 14, 15),
      status: SyncItemStatus.pending,
    ),
    SyncQueueItem(
      id: 'sync-2',
      entityType: 'InventoryItem',
      entityId: 'inv-1',
      operation: SyncOperationType.update,
      summary: 'Adjusted bottled water stock to 12 crates',
      createdAt: DateTime(2026, 12, 28, 14, 5),
      status: SyncItemStatus.failed,
      retryCount: 1,
      lastError: 'Device offline when sync was attempted.',
    ),
    SyncQueueItem(
      id: 'sync-3',
      entityType: 'Delivery',
      entityId: 'trk-3',
      operation: SyncOperationType.update,
      summary: 'Marked DRP-2039 delivered at North Shelter',
      createdAt: DateTime(2026, 12, 28, 11, 22),
      status: SyncItemStatus.synced,
      syncedAt: DateTime(2026, 12, 28, 11, 24),
    ),
  ];

  @override
  Future<List<SyncQueueItem>> loadQueue() async {
    final raw = await _store.readString(queueKey);
    if (raw == null || raw.trim().isEmpty) {
      if (!seedSamples) return <SyncQueueItem>[];
      await saveQueue(_initialSamples);
      return List<SyncQueueItem>.of(_initialSamples);
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(SyncQueueItem.fromJson)
          .toList();
    } catch (_) {
      return seedSamples
          ? List<SyncQueueItem>.of(_initialSamples)
          : <SyncQueueItem>[];
    }
  }

  @override
  Future<void> saveQueue(List<SyncQueueItem> items) async {
    final encoded = jsonEncode(items.map((item) => item.toJson()).toList());
    await _store.writeString(queueKey, encoded);
  }

  @override
  Future<DateTime?> loadLastSyncedAt() async {
    final raw = await _store.readString(lastSyncKey);
    if (raw == null || raw.trim().isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  @override
  Future<void> saveLastSyncedAt(DateTime timestamp) async {
    await _store.writeString(lastSyncKey, timestamp.toIso8601String());
  }

  @override
  Future<void> clearCache() async {
    await _store.remove(queueKey);
    await _store.remove(lastSyncKey);
  }
}
