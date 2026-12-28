import 'dart:math' as math;

import 'package:dropora/data/models/delivery_route.dart';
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
  int _nextId = 1;

  DeliveryRouteMeta get meta => _meta;
  List<DeliveryStop> get stops => List<DeliveryStop>.unmodifiable(_stops);
  bool get isLoading => _isLoading;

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

  /// Sum of great-circle (Haversine) distances between consecutive stops in km.
  double get totalDistanceKm {
    if (_stops.length < 2) return 0.0;
    var distance = 0.0;
    for (var i = 0; i < _stops.length - 1; i++) {
      distance += haversineKm(
        _stops[i].latitude,
        _stops[i].longitude,
        _stops[i + 1].latitude,
        _stops[i + 1].longitude,
      );
    }
    return distance;
  }

  /// Rough travel estimate at 25 km/h urban speed plus 8 min handling per stop.
  int get estimatedMinutes {
    if (_stops.isEmpty) return 0;
    final driveMinutes = (totalDistanceKm / 25.0) * 60.0;
    final handlingMinutes = math.max(0, _stops.length - 1) * 8;
    return (driveMinutes + handlingMinutes).round();
  }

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

  Future<bool> addStop({
    required String locationName,
    required String address,
    required double latitude,
    required double longitude,
    required String supplySummary,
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
    );

    _stops = <DeliveryStop>[..._stops, next];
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
    await _repository.saveStops(_stops);
    notifyListeners();
  }

  Future<void> removeStop(String id) async {
    _stops = _stops.where((stop) => stop.id != id).toList();
    await _repository.saveStops(_stops);
    notifyListeners();
  }

  /// Reorders stops after index 0 (origin depot) using nearest-neighbor routing.
  Future<void> optimizeStopOrder() async {
    if (_stops.length <= 2) return;
    final remaining = List<DeliveryStop>.of(_stops.sublist(1));
    final ordered = <DeliveryStop>[_stops.first];

    while (remaining.isNotEmpty) {
      final current = ordered.last;
      var bestIndex = 0;
      var bestDistance = double.infinity;

      for (var i = 0; i < remaining.length; i++) {
        final d = haversineKm(
          current.latitude,
          current.longitude,
          remaining[i].latitude,
          remaining[i].longitude,
        );
        if (d < bestDistance) {
          bestDistance = d;
          bestIndex = i;
        }
      }
      ordered.add(remaining.removeAt(bestIndex));
    }

    _stops = ordered;
    await _repository.saveStops(_stops);
    notifyListeners();
  }

  static double haversineKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadiusKm = 6371.0;
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(lat1)) *
            math.cos(_toRadians(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double _toRadians(double degrees) => degrees * math.pi / 180.0;
}
