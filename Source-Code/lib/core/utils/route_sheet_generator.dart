import 'package:dropora/core/utils/geo_distance.dart';
import 'package:dropora/core/utils/route_optimizer.dart';
import 'package:dropora/data/models/delivery_route.dart';
import 'package:dropora/data/models/route_sheet.dart';

/// Builds a printable/exportable [DeliveryRouteSheet] from a planned route.
class RouteSheetGenerator {
  RouteSheetGenerator._();

  static DeliveryRouteSheet generate({
    required DeliveryRouteMeta meta,
    required List<DeliveryStop> stops,
    OptimizationStrategy strategy = OptimizationStrategy.smartTwoOpt,
    DateTime? generatedAt,
  }) {
    final timestamp = generatedAt ?? DateTime.now();
    final legs = RouteOptimizer.computeLegDistancesKm(stops);
    final totalDistance = RouteOptimizer.totalDistanceKm(stops);
    final eta = GeoDistance.estimateEtaMinutes(
      distanceKm: totalDistance,
      stopCount: stops.length,
    );

    final entries = <RouteSheetEntry>[];
    var cumulative = 0.0;
    var deliveredCount = 0;
    var remainingCount = 0;

    for (var i = 0; i < stops.length; i++) {
      final stop = stops[i];
      final legKm = i < legs.length ? legs[i] : 0.0;
      cumulative += legKm;

      if (stop.status == StopStatus.delivered) {
        deliveredCount++;
      } else if (stop.status == StopStatus.pending ||
          stop.status == StopStatus.enRoute) {
        remainingCount++;
      }

      String? bearing;
      if (i > 0) {
        final deg = GeoDistance.bearingDegrees(
          stops[i - 1].latitude,
          stops[i - 1].longitude,
          stop.latitude,
          stop.longitude,
        );
        bearing = GeoDistance.compassDirection(deg);
      }

      entries.add(
        RouteSheetEntry(
          stopNumber: i + 1,
          locationName: stop.locationName,
          address: stop.address,
          coordinatesLabel: stop.coordinatesLabel,
          supplySummary: stop.supplySummary,
          statusLabel: stop.status.label,
          priorityLabel: stop.priority.label,
          legDistanceKm: legKm,
          cumulativeDistanceKm: cumulative,
          bearing: bearing,
        ),
      );
    }

    final y = timestamp.year.toString().padLeft(4, '0');
    final m = timestamp.month.toString().padLeft(2, '0');
    final d = timestamp.day.toString().padLeft(2, '0');
    final code = meta.id
        .replaceAll(RegExp(r'[^A-Za-z0-9]'), '')
        .toUpperCase();
    final sheetId = 'RS-$y$m$d-${code.isEmpty ? 'ROUTE' : code}';

    return DeliveryRouteSheet(
      sheetId: sheetId,
      generatedAt: timestamp,
      routeTitle: meta.title,
      driverName: meta.driverName,
      vehicleCode: meta.vehicleCode,
      strategyLabel: strategy.label,
      totalStops: stops.length,
      deliveredCount: deliveredCount,
      remainingCount: remainingCount,
      totalDistanceKm: totalDistance,
      estimatedMinutes: eta,
      entries: List<RouteSheetEntry>.unmodifiable(entries),
    );
  }
}
