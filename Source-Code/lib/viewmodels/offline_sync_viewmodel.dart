import 'package:dropora/data/models/sync_record.dart';
import 'package:dropora/data/repositories/offline_sync_repository.dart';
import 'package:flutter/foundation.dart';

class OfflineSyncViewModel extends ChangeNotifier {
  OfflineSyncViewModel(this._repository);

  final OfflineSyncRepository _repository;

  List<SyncQueueItem> _items = <SyncQueueItem>[];
  bool _isLoading = false;
  bool _isSyncing = false;
  bool _isOnline = true;
  DateTime? _lastSyncedAt;
  SyncItemStatus? _statusFilter;
  String? _statusMessage;
  int _nextId = 1;

  List<SyncQueueItem> get items => List<SyncQueueItem>.unmodifiable(_items);
  bool get isLoading => _isLoading;
  bool get isSyncing => _isSyncing;
  bool get isOnline => _isOnline;
  DateTime? get lastSyncedAt => _lastSyncedAt;
  SyncItemStatus? get statusFilter => _statusFilter;
  String? get statusMessage => _statusMessage;

  int get totalCount => _items.length;
  int get pendingCount =>
      _items.where((item) => item.status == SyncItemStatus.pending).length;
  int get syncedCount =>
      _items.where((item) => item.status == SyncItemStatus.synced).length;
  int get failedCount =>
      _items.where((item) => item.status == SyncItemStatus.failed).length;
  int get unsyncedCount => pendingCount + failedCount;

  String get lastSyncedLabel {
    final dt = _lastSyncedAt;
    if (dt == null) return 'Never synced';
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$y-$m-$d $hh:$mm';
  }

  List<SyncQueueItem> get filteredItems {
    if (_statusFilter == null) return items;
    return List<SyncQueueItem>.unmodifiable(
      _items.where((item) => item.status == _statusFilter),
    );
  }

  Future<void> loadSyncState() async {
    _isLoading = true;
    notifyListeners();
    try {
      _items = List<SyncQueueItem>.of(await _repository.loadQueue());
      _lastSyncedAt = await _repository.loadLastSyncedAt();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setOnline(bool online) {
    if (_isOnline == online) return;
    _isOnline = online;
    _statusMessage = online
        ? 'Connection restored. Ready to synchronize.'
        : 'Offline mode active. Changes will queue locally.';
    notifyListeners();
  }

  void setStatusFilter(SyncItemStatus? status) {
    if (_statusFilter == status) return;
    _statusFilter = status;
    notifyListeners();
  }

  Future<void> enqueueChange({
    required String entityType,
    required String entityId,
    required SyncOperationType operation,
    required String summary,
  }) async {
    final now = DateTime.now();
    final item = SyncQueueItem(
      id: 'sync-${now.microsecondsSinceEpoch}-${_nextId++}',
      entityType: entityType,
      entityId: entityId,
      operation: operation,
      summary: summary.trim(),
      createdAt: now,
      status: SyncItemStatus.pending,
    );
    _items = <SyncQueueItem>[item, ..._items];
    await _repository.saveQueue(_items);
    _statusMessage = 'Queued offline change: $entityType.';
    notifyListeners();
  }

  Future<int> syncNow() async {
    if (_isSyncing) return 0;
    _isSyncing = true;
    notifyListeners();

    try {
      final now = DateTime.now();
      if (!_isOnline) {
        _items = _items.map((item) {
          if (item.status != SyncItemStatus.pending) return item;
          return item.copyWith(
            status: SyncItemStatus.failed,
            retryCount: item.retryCount + 1,
            lastError: 'Device offline; queued for retry.',
          );
        }).toList();
        await _repository.saveQueue(_items);
        _statusMessage = 'Sync paused: device is offline.';
        return 0;
      }

      var syncedNow = 0;
      _items = _items.map((item) {
        if (item.status == SyncItemStatus.synced) return item;
        syncedNow++;
        return item.copyWith(
          status: SyncItemStatus.synced,
          syncedAt: now,
          clearError: true,
        );
      }).toList();

      _lastSyncedAt = now;
      await _repository.saveQueue(_items);
      await _repository.saveLastSyncedAt(now);
      _statusMessage = syncedNow > 0
          ? 'Synchronized $syncedNow queued change${syncedNow == 1 ? '' : 's'}.'
          : 'All local data is already up to date.';
      return syncedNow;
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  Future<void> retryFailed() async {
    var resetCount = 0;
    _items = _items.map((item) {
      if (item.status != SyncItemStatus.failed) return item;
      resetCount++;
      return item.copyWith(
        status: SyncItemStatus.pending,
        clearError: true,
      );
    }).toList();
    if (resetCount == 0) return;
    await _repository.saveQueue(_items);
    _statusMessage = 'Queued $resetCount failed item${resetCount == 1 ? '' : 's'} for retry.';
    notifyListeners();
  }

  Future<void> clearSynced() async {
    final before = _items.length;
    _items = _items
        .where((item) => item.status != SyncItemStatus.synced)
        .toList();
    if (_items.length == before) return;
    await _repository.saveQueue(_items);
    _statusMessage = 'Cleared ${before - _items.length} synced record(s).';
    notifyListeners();
  }

  Future<void> removeItem(String id) async {
    _items = _items.where((item) => item.id != id).toList();
    await _repository.saveQueue(_items);
    notifyListeners();
  }

  Future<void> purgeCache() async {
    _items = <SyncQueueItem>[];
    _lastSyncedAt = null;
    await _repository.clearCache();
    _statusMessage = 'Local offline cache cleared.';
    notifyListeners();
  }
}
