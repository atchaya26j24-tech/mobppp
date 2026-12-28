import 'package:dropora/core/utils/route_optimizer.dart';
import 'package:dropora/data/models/delivery_route.dart';
import 'package:dropora/data/repositories/route_planning_repository.dart';
import 'package:dropora/data/services/route_planning_service.dart';
import 'package:dropora/viewmodels/route_planning_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RoutePlanningViewModel', () {
    late RoutePlanningViewModel viewModel;

    setUp(() {
      viewModel = RoutePlanningViewModel(
        LocalRoutePlanningRepository(LocalRoutePlanningService()),
      );
    });

    test('loads seeded multi-stop route and calculates distance & ETA',
        () async {
      await viewModel.loadRoute();

      expect(viewModel.totalStops, 4);
      expect(viewModel.deliveredCount, 1);
      expect(viewModel.totalDistanceKm, greaterThan(1.0));
      expect(viewModel.estimatedMinutes, greaterThan(20));
    });

    test('adds, reorders, updates status, optimizes, and removes stops',
        () async {
      await viewModel.loadRoute();

      expect(viewModel.legDistancesKm.length, 4);
      expect(viewModel.legDistancesKm.first, 0.0);
      expect(viewModel.bearingFromPrevious(0), isNull);
      expect(viewModel.bearingFromPrevious(1), isNotNull);

      final initialDistance = viewModel.totalDistanceKm;
      final result = await viewModel.optimizeStopOrder();
      expect(viewModel.stops.first.locationName, 'Central Depot A');
      expect(viewModel.totalDistanceKm, lessThanOrEqualTo(initialDistance));
      expect(viewModel.lastOptimization, isNotNull);
      expect(result.orderedStops.length, 4);

      final priorityResult = await viewModel.optimizeStopOrder(
        strategy: OptimizationStrategy.priorityFirst,
      );
      expect(priorityResult.orderedStops[1].priority, StopPriority.critical);

      final added = await viewModel.addStop(
        locationName: 'Medical Hub East',
        address: 'Civic Health Annex',
        latitude: 13.0588,
        longitude: 80.2580,
        supplySummary: 'Emergency oxygen canisters',
      );
      expect(added, isTrue);
      expect(viewModel.totalStops, 5);
      expect(viewModel.lastOptimization, isNull);

      final lastId = viewModel.stops.last.id;
      await viewModel.updateStopStatus(lastId, StopStatus.delivered);
      expect(viewModel.deliveredCount, 2);

      await viewModel.moveStop(4, 1);
      expect(viewModel.stops[1].id, lastId);

      await viewModel.removeStop(lastId);
      expect(viewModel.totalStops, 4);
    });
  });
}
