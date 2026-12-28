import 'package:dropora/core/utils/geo_distance.dart';
import 'package:dropora/core/utils/route_optimizer.dart';
import 'package:dropora/core/utils/route_sheet_generator.dart';
import 'package:dropora/data/models/delivery_route.dart';
import 'package:dropora/data/models/route_sheet.dart';
import 'package:dropora/data/repositories/route_planning_repository.dart';
import 'package:flutter/foundation.dart';

class RoutePlanningViewModel extends ChangeNotifier {
  RoutePlanningViewModel(this._repository);

  final RoutePlanningRepository _repository;

  DeliveryRouteMeta _meta = const DeliveryRouteMeta(
    id: 'route-default',
    title: 'Delivery Route',
    driverName: 'Unassigned',
    vehicleCode: 'N/A',
  );
  List<DeliveryStop> _stops = <DeliveryStop>[];
  bool _isLoading = false;
  OptimizationStrategy _selectedStrategy = OptimizationStrategy.smartTwoOpt;
  RouteOptimizationResult? _lastOptimization;
  int _nextId = 1;

  DeliveryRouteMeta get meta => _meta;
  List<DeliveryStop> get stops => List<DeliveryStop>.unmodifiable(_stops);
  bool get isLoading => _isLoading;
  OptimizationStrategy get selectedStrategy => _selectedStrategy;
  RouteOptimizationResult? get lastOptimization => _lastOptimization;

  int get totalStops => _stops.length;
  int get deliveredCount =>
      _stops.where((stop) => stop.status == StopStatus.delivered).length;
  int get remainingCount => _stops
      .where(
        (stop) =>
            stop.status == StopStatus.pending ||
            stop.status == StopStatus.enRoute,
      )
      .length;
  double get progress => totalStops == 0 ? 0.0 : deliveredCount / totalStops;

  double get totalDistanceKm => RouteOptimizer.totalDistanceKm(_stops);
  List<double> get legDistancesKm =>
      RouteOptimizer.computeLegDistancesKm(_stops);

  String? bearingFromPrevious(int index) {
    if (index <= 0 || index >= _stops.length) return null;
    final bearing = GeoDistance.bearingDegrees(
      _stops[index - 1].latitude,
      _stops[index - 1].longitude,
      _stops[index].latitude,
      _stops[index].longitude,
    );
    return GeoDistance.compassDirection(bearing);
  }

  int get estimatedMinutes => GeoDistance.estimateEtaMinutes(
        distanceKm: totalDistanceKm,
        stopCount: _stops.length,
      );

  Future<void> loadRoute() async {
    _isLoading = true;
    notifyListeners();
    try {
      _meta = await _repository.getRouteMeta();
      _stops = List<DeliveryStop>.of(await _repository.getStops());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setStrategy(OptimizationStrategy strategy) {
    if (_selectedStrategy == strategy) return;
    _selectedStrategy = strategy;
    notifyListeners();
  }

  Future<bool> addStop({
    required String locationName,
    required String address,
    required double latitude,
    required double longitude,
    required String supplySummary,
    StopPriority priority = StopPriority.normal,
  }) async {
    final trimmedName = locationName.trim();
    if (trimmedName.isEmpty) return false;

    final next = DeliveryStop(
      id: 'stop-${DateTime.now().microsecondsSinceEpoch}-${_nextId++}',
      locationName: trimmedName,
      address: address.trim().isEmpty ? 'Field stop' : address.trim(),
      latitude: latitude,
      longitude: longitude,
      supplySummary: supplySummary.trim().isEmpty
          ? 'Relief package drop-off'
          : supplySummary.trim(),
      priority: priority,
    );

    _stops = <DeliveryStop>[..._stops, next];
    _lastOptimization = null;
    await _repository.saveStops(_stops);
    notifyListeners();
    return true;
  }

  Future<void> updateStopStatus(String id, StopStatus status) async {
    _stops = _stops
        .map((stop) => stop.id == id ? stop.copyWith(status: status) : stop)
        .toList();
    await _repository.saveStops(_stops);
    notifyListeners();
  }

  Future<void> moveStop(int fromIndex, int toIndex) async {
    if (fromIndex < 0 ||
        toIndex < 0 ||
        fromIndex >= _stops.length ||
        toIndex >= _stops.length ||
        fromIndex == toIndex) {
      return;
    }
    final next = List<DeliveryStop>.of(_stops);
    final moved = next.removeAt(fromIndex);
    next.insert(toIndex, moved);
    _stops = next;
    _lastOptimization = null;
    await _repository.saveStops(_stops);
    notifyListeners();
  }

  Future<void> removeStop(String id) async {
    _stops = _stops.where((stop) => stop.id != id).toList();
    _lastOptimization = null;
    await _repository.saveStops(_stops);
    notifyListeners();
  }

  Future<RouteOptimizationResult> optimizeStopOrder({
    OptimizationStrategy? strategy,
  }) async {
    final activeStrategy = strategy ?? _selectedStrategy;
    _selectedStrategy = activeStrategy;
    final result = RouteOptimizer.optimize(_stops, strategy: activeStrategy);
    _stops = List<DeliveryStop>.of(result.orderedStops);
    _lastOptimization = result;
    await _repository.saveStops(_stops);
    notifyListeners();
    return result;
  }

  static double haversineKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    return GeoDistance.haversineKm(lat1, lon1, lat2, lon2);
  }

  DeliveryRouteSheet buildRouteSheet({DateTime? generatedAt}) {
    return RouteSheetGenerator.generate(
      meta: _meta,
      stops: _stops,
      strategy: _selectedStrategy,
      generatedAt: generatedAt,
    );
  }
}
