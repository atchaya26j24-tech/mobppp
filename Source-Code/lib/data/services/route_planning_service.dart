import 'package:dropora/data/models/delivery_route.dart';

abstract interface class RoutePlanningService {
  Future<DeliveryRouteMeta> fetchRouteMeta();
  Future<List<DeliveryStop>> fetchStops();
  Future<void> saveStops(List<DeliveryStop> stops);
}

class LocalRoutePlanningService implements RoutePlanningService {
  LocalRoutePlanningService({bool seedSamples = true})
      : _stops = seedSamples
            ? List<DeliveryStop>.of(_initialStops)
            : <DeliveryStop>[];

  static const DeliveryRouteMeta _meta = DeliveryRouteMeta(
    id: 'route-1',
    title: 'Central Relief Loop A',
    driverName: 'Karthik Subramanian',
    vehicleCode: 'TN-01-REL-204',
  );

  static const List<DeliveryStop> _initialStops = [
    DeliveryStop(
      id: 'stop-1',
      locationName: 'Central Depot A',
      address: 'Industrial Estate Rd (Origin)',
      latitude: 13.0674,
      longitude: 80.2376,
      supplySummary: 'Load water crates, trauma kits, and dry rations',
      status: StopStatus.delivered,
      priority: StopPriority.normal,
    ),
    DeliveryStop(
      id: 'stop-2',
      locationName: 'North Shelter Annex',
      address: 'North Avenue Block C',
      latitude: 13.1067,
      longitude: 80.2206,
      supplySummary: '25 dry food packs',
      status: StopStatus.pending,
      priority: StopPriority.normal,
    ),
    DeliveryStop(
      id: 'stop-3',
      locationName: 'East River Relief Camp',
      address: 'East River Bank Sector 2',
      latitude: 13.0475,
      longitude: 80.2824,
      supplySummary: '10 first-aid trauma kits',
      status: StopStatus.enRoute,
      priority: StopPriority.high,
    ),
    DeliveryStop(
      id: 'stop-4',
      locationName: 'Ward 4 Community Hall',
      address: 'Ward 4, Central Zone',
      latitude: 13.0827,
      longitude: 80.2707,
      supplySummary: '12 bottled water crates',
      status: StopStatus.pending,
      priority: StopPriority.critical,
    ),
  ];

  final List<DeliveryStop> _stops;

  @override
  Future<DeliveryRouteMeta> fetchRouteMeta() async => _meta;

  @override
  Future<List<DeliveryStop>> fetchStops() async =>
      List<DeliveryStop>.unmodifiable(_stops);

  @override
  Future<void> saveStops(List<DeliveryStop> stops) async {
    _stops
      ..clear()
      ..addAll(stops);
  }
}
