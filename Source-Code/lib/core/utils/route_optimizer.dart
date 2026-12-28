import 'package:dropora/core/utils/geo_distance.dart';
import 'package:dropora/data/models/delivery_route.dart';

enum OptimizationStrategy {
  smartTwoOpt,
  nearestNeighbor,
  priorityFirst;

  String get label => switch (this) {
        OptimizationStrategy.smartTwoOpt => 'Smart 2-Opt',
        OptimizationStrategy.nearestNeighbor => 'Nearest',
        OptimizationStrategy.priorityFirst => 'Priority',
      };
}

class RouteOptimizationResult {
  const RouteOptimizationResult({
    required this.orderedStops,
    required this.originalDistanceKm,
    required this.optimizedDistanceKm,
    required this.strategy,
    required this.legDistancesKm,
  });

  final List<DeliveryStop> orderedStops;
  final double originalDistanceKm;
  final double optimizedDistanceKm;
  final OptimizationStrategy strategy;
  final List<double> legDistancesKm;

  double get distanceSavedKm =>
      (originalDistanceKm - optimizedDistanceKm).clamp(0.0, double.infinity);

  double get percentSaved => originalDistanceKm <= 0
      ? 0.0
      : (distanceSavedKm / originalDistanceKm) * 100.0;
}

/// Smart multi-stop route optimizer supporting Nearest Neighbor, 2-Opt, and
/// priority-aware ordering while preserving stop 0 as the origin depot.
class RouteOptimizer {
  RouteOptimizer._();

  static double totalDistanceKm(List<DeliveryStop> stops) {
    if (stops.length < 2) return 0.0;
    var total = 0.0;
    for (var i = 0; i < stops.length - 1; i++) {
      total += GeoDistance.haversineKm(
        stops[i].latitude,
        stops[i].longitude,
        stops[i + 1].latitude,
        stops[i + 1].longitude,
      );
    }
    return total;
  }

  /// Distance in km from the previous stop for each index (index 0 is 0.0).
  static List<double> computeLegDistancesKm(List<DeliveryStop> stops) {
    if (stops.isEmpty) return const <double>[];
    final legs = <double>[0.0];
    for (var i = 1; i < stops.length; i++) {
      legs.add(
        GeoDistance.haversineKm(
          stops[i - 1].latitude,
          stops[i - 1].longitude,
          stops[i].latitude,
          stops[i].longitude,
        ),
      );
    }
    return List<double>.unmodifiable(legs);
  }

  static RouteOptimizationResult optimize(
    List<DeliveryStop> stops, {
    OptimizationStrategy strategy = OptimizationStrategy.smartTwoOpt,
  }) {
    final originalDistance = totalDistanceKm(stops);
    if (stops.length <= 2) {
      return RouteOptimizationResult(
        orderedStops: List<DeliveryStop>.unmodifiable(stops),
        originalDistanceKm: originalDistance,
        optimizedDistanceKm: originalDistance,
        strategy: strategy,
        legDistancesKm: computeLegDistancesKm(stops),
      );
    }

    final ordered = switch (strategy) {
      OptimizationStrategy.nearestNeighbor => _nearestNeighbor(stops),
      OptimizationStrategy.smartTwoOpt => _twoOpt(_nearestNeighbor(stops)),
      OptimizationStrategy.priorityFirst => _priorityFirst(stops),
    };

    final optimizedDistance = totalDistanceKm(ordered);
    return RouteOptimizationResult(
      orderedStops: List<DeliveryStop>.unmodifiable(ordered),
      originalDistanceKm: originalDistance,
      optimizedDistanceKm: optimizedDistance,
      strategy: strategy,
      legDistancesKm: computeLegDistancesKm(ordered),
    );
  }

  static List<DeliveryStop> _nearestNeighbor(List<DeliveryStop> stops) {
    final remaining = List<DeliveryStop>.of(stops.sublist(1));
    final ordered = <DeliveryStop>[stops.first];

    while (remaining.isNotEmpty) {
      final current = ordered.last;
      var bestIdx = 0;
      var bestDist = double.infinity;
      for (var i = 0; i < remaining.length; i++) {
        final d = GeoDistance.haversineKm(
          current.latitude,
          current.longitude,
          remaining[i].latitude,
          remaining[i].longitude,
        );
        if (d < bestDist) {
          bestDist = d;
          bestIdx = i;
        }
      }
      ordered.add(remaining.removeAt(bestIdx));
    }
    return ordered;
  }

  static List<DeliveryStop> _priorityFirst(List<DeliveryStop> stops) {
    final remaining = List<DeliveryStop>.of(stops.sublist(1));
    final ordered = <DeliveryStop>[stops.first];

    while (remaining.isNotEmpty) {
      final current = ordered.last;
      var bestIdx = 0;
      var bestPriority = -1;
      var bestDist = double.infinity;

      for (var i = 0; i < remaining.length; i++) {
        final candidate = remaining[i];
        final rank = candidate.priority.rank;
        final d = GeoDistance.haversineKm(
          current.latitude,
          current.longitude,
          candidate.latitude,
          candidate.longitude,
        );
        if (rank > bestPriority || (rank == bestPriority && d < bestDist)) {
          bestPriority = rank;
          bestDist = d;
          bestIdx = i;
        }
      }
      ordered.add(remaining.removeAt(bestIdx));
    }
    return ordered;
  }

  /// Open-path 2-opt local search starting from index 1 (origin depot fixed).
  static List<DeliveryStop> _twoOpt(List<DeliveryStop> initial) {
    final route = List<DeliveryStop>.of(initial);
    var improved = true;

    while (improved) {
      improved = false;
      for (var i = 1; i < route.length - 1; i++) {
        for (var j = i + 1; j < route.length; j++) {
          final currentDist = totalDistanceKm(route);
          final candidate = List<DeliveryStop>.of(route);
          final segment = candidate.sublist(i, j + 1).reversed.toList();
          candidate.replaceRange(i, j + 1, segment);
          if (totalDistanceKm(candidate) + 1e-9 < currentDist) {
            route.replaceRange(i, j + 1, segment);
            improved = true;
          }
        }
      }
    }
    return route;
  }
}
