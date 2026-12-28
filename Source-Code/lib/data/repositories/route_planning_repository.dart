import 'package:dropora/data/models/delivery_route.dart';
import 'package:dropora/data/services/route_planning_service.dart';

abstract interface class RoutePlanningRepository {
  Future<DeliveryRouteMeta> getRouteMeta();
  Future<List<DeliveryStop>> getStops();
  Future<void> saveStops(List<DeliveryStop> stops);
}

class LocalRoutePlanningRepository implements RoutePlanningRepository {
  LocalRoutePlanningRepository(this._service);

  final RoutePlanningService _service;

  @override
  Future<DeliveryRouteMeta> getRouteMeta() => _service.fetchRouteMeta();

  @override
  Future<List<DeliveryStop>> getStops() => _service.fetchStops();

  @override
  Future<void> saveStops(List<DeliveryStop> stops) => _service.saveStops(stops);
}
