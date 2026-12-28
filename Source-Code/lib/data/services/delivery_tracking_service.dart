import 'package:dropora/data/models/delivery_tracking.dart';

abstract interface class DeliveryTrackingService {
  Future<List<DeliveryShipment>> fetchShipments();
  Future<void> saveShipments(List<DeliveryShipment> shipments);
}

class LocalDeliveryTrackingService implements DeliveryTrackingService {
  LocalDeliveryTrackingService({bool seedSamples = true})
      : _shipments = seedSamples
            ? List<DeliveryShipment>.of(_initialSamples)
            : <DeliveryShipment>[];

  static final List<DeliveryShipment> _initialSamples = [
    DeliveryShipment(
      id: 'trk-1',
      trackingCode: 'DRP-2041',
      routeTitle: 'Central Relief Loop A',
      destination: 'Ward 4 Community Hall',
      recipientName: 'Maya Patel',
      driverName: 'Karthik Subramanian',
      vehicleCode: 'TN-01-REL-204',
      supplySummary: '12 bottled water crates',
      currentStage: TrackingStage.inTransit,
      estimatedArrival: DateTime(2026, 12, 28, 15, 45),
      events: [
        DeliveryEvent(
          id: 'ev-1',
          stage: TrackingStage.dispatched,
          note: 'Departed Central Depot A after stock check.',
          timestamp: DateTime(2026, 12, 28, 14, 10),
          actorName: 'Depot Lead',
        ),
        DeliveryEvent(
          id: 'ev-2',
          stage: TrackingStage.inTransit,
          note: 'Passed North Junction checkpoint.',
          timestamp: DateTime(2026, 12, 28, 14, 42),
          actorName: 'Karthik Subramanian',
        ),
      ],
    ),
    DeliveryShipment(
      id: 'trk-2',
      trackingCode: 'DRP-2042',
      routeTitle: 'East Corridor Medical Run',
      destination: 'East River Relief Camp',
      recipientName: 'Dr. Arun Nair',
      driverName: 'Ananya Rao',
      vehicleCode: 'TN-01-MED-109',
      supplySummary: '10 first-aid trauma kits',
      currentStage: TrackingStage.delayed,
      estimatedArrival: DateTime(2026, 12, 28, 16, 20),
      events: [
        DeliveryEvent(
          id: 'ev-3',
          stage: TrackingStage.dispatched,
          note: 'Loaded emergency medical supplies.',
          timestamp: DateTime(2026, 12, 28, 13, 30),
          actorName: 'Medical Hub East',
        ),
        DeliveryEvent(
          id: 'ev-4',
          stage: TrackingStage.delayed,
          note: 'Road detour due to waterlogging near River Bridge.',
          timestamp: DateTime(2026, 12, 28, 14, 25),
          actorName: 'Ananya Rao',
        ),
      ],
    ),
    DeliveryShipment(
      id: 'trk-3',
      trackingCode: 'DRP-2039',
      routeTitle: 'North Shelter Morning Drop',
      destination: 'North Shelter Annex',
      recipientName: 'Priya Menon',
      driverName: 'Meera Krishnan',
      vehicleCode: 'TN-01-REL-118',
      supplySummary: '25 dry food ration packs',
      currentStage: TrackingStage.delivered,
      estimatedArrival: DateTime(2026, 12, 28, 11, 30),
      events: [
        DeliveryEvent(
          id: 'ev-5',
          stage: TrackingStage.dispatched,
          note: 'Left North Store.',
          timestamp: DateTime(2026, 12, 28, 10, 15),
          actorName: 'Store Officer',
        ),
        DeliveryEvent(
          id: 'ev-6',
          stage: TrackingStage.arrived,
          note: 'Arrived at shelter gate.',
          timestamp: DateTime(2026, 12, 28, 11, 10),
          actorName: 'Meera Krishnan',
        ),
        DeliveryEvent(
          id: 'ev-7',
          stage: TrackingStage.delivered,
          note: 'Handed over and signed by Priya Menon.',
          timestamp: DateTime(2026, 12, 28, 11, 22),
          actorName: 'Meera Krishnan',
        ),
      ],
    ),
  ];

  final List<DeliveryShipment> _shipments;

  @override
  Future<List<DeliveryShipment>> fetchShipments() async =>
      List<DeliveryShipment>.unmodifiable(_shipments);

  @override
  Future<void> saveShipments(List<DeliveryShipment> shipments) async {
    _shipments
      ..clear()
      ..addAll(shipments);
  }
}
