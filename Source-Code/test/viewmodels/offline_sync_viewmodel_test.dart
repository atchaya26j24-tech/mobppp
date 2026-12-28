import 'package:dropora/data/models/sync_record.dart';
import 'package:dropora/data/repositories/offline_sync_repository.dart';
import 'package:dropora/data/services/offline_sync_service.dart';
import 'package:dropora/viewmodels/offline_sync_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('OfflineSyncViewModel', () {
    late InMemoryCacheStore store;
    late OfflineSyncViewModel viewModel;

    setUp(() {
      store = InMemoryCacheStore();
      viewModel = OfflineSyncViewModel(
        LocalOfflineSyncRepository(LocalOfflineSyncService(store)),
      );
    });

    test('persists queued changes and syncs when online', () async {
      await viewModel.loadSyncState();
      expect(viewModel.totalCount, 3);
      expect(viewModel.pendingCount, 1);
      expect(viewModel.failedCount, 1);
      expect(viewModel.syncedCount, 1);

      await viewModel.enqueueChange(
        entityType: 'ReliefRequest',
        entityId: 'rel-99',
        operation: SyncOperationType.create,
        summary: 'Water drop for Zone 7',
      );
      expect(viewModel.pendingCount, 2);

      // Reload from the same store to prove JSON persistence works.
      final reloaded = OfflineSyncViewModel(
        LocalOfflineSyncRepository(LocalOfflineSyncService(store)),
      );
      await reloaded.loadSyncState();
      expect(reloaded.totalCount, 4);
      expect(reloaded.items.first.entityId, 'rel-99');

      final synced = await reloaded.syncNow();
      expect(synced, 3); // 2 pending + 1 failed retried & synced
      expect(reloaded.unsyncedCount, 0);
      expect(reloaded.syncedCount, 4);
      expect(reloaded.lastSyncedAt, isNotNull);

      await reloaded.clearSynced();
      expect(reloaded.totalCount, 0);
    });

    test('marks pending items failed when offline and retries them', () async {
      await viewModel.loadSyncState();
      viewModel.setOnline(false);

      final synced = await viewModel.syncNow();
      expect(synced, 0);
      expect(viewModel.pendingCount, 0);
      expect(viewModel.failedCount, 2);

      await viewModel.retryFailed();
      expect(viewModel.failedCount, 0);
      expect(viewModel.pendingCount, 2);

      await viewModel.purgeCache();
      expect(viewModel.totalCount, 0);
      expect(viewModel.lastSyncedAt, isNull);
    });
  });
}
