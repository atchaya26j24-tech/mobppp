import 'package:dropora/data/models/delivery_tracking.dart';
import 'package:dropora/data/repositories/delivery_tracking_repository.dart';
import 'package:dropora/data/services/delivery_tracking_service.dart';
import 'package:dropora/viewmodels/delivery_tracking_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DeliveryTrackingViewModel', () {
    late DeliveryTrackingViewModel viewModel;

    setUp(() {
      viewModel = DeliveryTrackingViewModel(
        LocalDeliveryTrackingRepository(LocalDeliveryTrackingService()),
      );
    });

    test('loads seeded shipments and computes summary counts', () async {
      await viewModel.loadShipments();

      expect(viewModel.totalCount, 3);
      expect(viewModel.activeCount, 2);
      expect(viewModel.deliveredCount, 1);
      expect(viewModel.delayedCount, 1);
    });

    test('dispatches, updates stages with timeline events, filters, and deletes',
        () async {
      await viewModel.loadShipments();

      final invalid = await viewModel.createShipment(
        destination: '',
        recipientName: 'Site Lead',
        driverName: 'Driver A',
        vehicleCode: 'TN-01-TEST',
        supplySummary: 'Water',
      );
      expect(invalid, isFalse);

      final created = await viewModel.createShipment(
        destination: 'South Relief Shelter',
        recipientName: 'Ravi Kumar',
        driverName: 'Vikram Dev',
        vehicleCode: 'TN-01-REL-205',
        supplySummary: '15 water crates',
      );
      expect(created, isTrue);
      expect(viewModel.totalCount, 4);

      final newId = viewModel.shipments.first.id;
      expect(viewModel.shipments.first.events.length, 1);

      await viewModel.updateStage(
        newId,
        TrackingStage.inTransit,
        note: 'Departed depot',
        actorName: 'Vikram Dev',
      );
      expect(viewModel.shipments.first.currentStage, TrackingStage.inTransit);
      expect(viewModel.shipments.first.events.length, 2);

      await viewModel.updateStage(newId, TrackingStage.delivered);
      expect(viewModel.deliveredCount, 2);

      viewModel.setStageFilter(TrackingStage.delayed);
      expect(viewModel.filteredShipments.length, 1);

      viewModel.clearFilters();
      viewModel.setSearchQuery('South Relief');
      expect(viewModel.filteredShipments.length, 1);

      await viewModel.deleteShipment(newId);
      expect(viewModel.totalCount, 3);
    });
  });
}
