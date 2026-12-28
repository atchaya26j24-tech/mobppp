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

      final initialDistance = viewModel.totalDistanceKm;
      await viewModel.optimizeStopOrder();
      expect(viewModel.stops.first.locationName, 'Central Depot A');
      expect(viewModel.totalDistanceKm, lessThanOrEqualTo(initialDistance));

      final added = await viewModel.addStop(
        locationName: 'Medical Hub East',
        address: 'Civic Health Annex',
        latitude: 13.0588,
        longitude: 80.2580,
        supplySummary: 'Emergency oxygen canisters',
      );
      expect(added, isTrue);
      expect(viewModel.totalStops, 5);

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
