import 'package:dropora/core/utils/geo_distance.dart';
import 'package:dropora/core/utils/route_optimizer.dart';
import 'package:dropora/data/models/delivery_route.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GeoDistance', () {
    test('calculates haversine distance, bearing, compass, and formatting', () {
      final zero = GeoDistance.haversineKm(13.0, 80.0, 13.0, 80.0);
      expect(zero, closeTo(0.0, 1e-9));

      // ~1 degree latitude ≈ 111.19 km due North
      final oneDegLat = GeoDistance.haversineKm(12.0, 80.0, 13.0, 80.0);
      expect(oneDegLat, closeTo(111.19, 0.2));

      final northBearing = GeoDistance.bearingDegrees(12.0, 80.0, 13.0, 80.0);
      expect(northBearing, closeTo(0.0, 0.5));
      expect(GeoDistance.compassDirection(northBearing), 'N');

      final eastBearing = GeoDistance.bearingDegrees(13.0, 80.0, 13.0, 81.0);
      expect(GeoDistance.compassDirection(eastBearing), 'E');

      expect(GeoDistance.formatDistance(0.42), '420 m');
      expect(GeoDistance.formatDistance(3.456), '3.5 km');

      expect(
        GeoDistance.estimateEtaMinutes(distanceKm: 10.0, stopCount: 3),
        40,
      );
    });
  });

  group('RouteOptimizer', () {
    const stops = [
      DeliveryStop(
        id: 'origin',
        locationName: 'Depot',
        address: 'Origin',
        latitude: 13.0000,
        longitude: 80.2000,
        supplySummary: 'Start',
      ),
      DeliveryStop(
        id: 'far',
        locationName: 'Far Stop',
        address: 'North',
        latitude: 13.1000,
        longitude: 80.2000,
        supplySummary: 'Food',
        priority: StopPriority.normal,
      ),
      DeliveryStop(
        id: 'mid',
        locationName: 'Mid Stop',
        address: 'Mid',
        latitude: 13.0500,
        longitude: 80.2000,
        supplySummary: 'Medical',
        priority: StopPriority.high,
      ),
      DeliveryStop(
        id: 'near-crit',
        locationName: 'Near Critical',
        address: 'South',
        latitude: 13.0150,
        longitude: 80.2000,
        supplySummary: 'Water',
        priority: StopPriority.critical,
      ),
    ];

    test('smartTwoOpt improves zig-zag ordering and keeps origin fixed', () {
      final result = RouteOptimizer.optimize(
        stops,
        strategy: OptimizationStrategy.smartTwoOpt,
      );

      expect(result.orderedStops.first.id, 'origin');
      expect(
        result.orderedStops.map((s) => s.id).toList(),
        ['origin', 'near-crit', 'mid', 'far'],
      );
      expect(result.distanceSavedKm, greaterThan(0.0));
      expect(result.percentSaved, greaterThan(0.0));
      expect(result.legDistancesKm.length, 4);
      expect(result.legDistancesKm.first, 0.0);
    });

    test('priorityFirst visits critical then high then normal after origin', () {
      final result = RouteOptimizer.optimize(
        stops,
        strategy: OptimizationStrategy.priorityFirst,
      );

      expect(
        result.orderedStops.map((s) => s.id).toList(),
        ['origin', 'near-crit', 'mid', 'far'],
      );
    });

    test('handles routes with 2 or fewer stops', () {
      final twoStops = stops.sublist(0, 2);
      final result = RouteOptimizer.optimize(twoStops);
      expect(result.orderedStops.length, 2);
      expect(result.distanceSavedKm, 0.0);
      expect(result.percentSaved, 0.0);
    });
  });
}
