import 'package:dropora/data/models/delivery_tracking.dart';
import 'package:dropora/data/services/delivery_tracking_service.dart';

abstract interface class DeliveryTrackingRepository {
  Future<List<DeliveryShipment>> getShipments();
  Future<void> saveAll(List<DeliveryShipment> shipments);
}

class LocalDeliveryTrackingRepository implements DeliveryTrackingRepository {
  LocalDeliveryTrackingRepository(this._service);

  final DeliveryTrackingService _service;

  @override
  Future<List<DeliveryShipment>> getShipments() => _service.fetchShipments();

  @override
  Future<void> saveAll(List<DeliveryShipment> shipments) =>
      _service.saveShipments(shipments);
}
