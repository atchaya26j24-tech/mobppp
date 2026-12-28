import 'package:dropora/data/models/relief_location.dart';
import 'package:dropora/data/repositories/relief_location_repository.dart';
import 'package:dropora/data/services/relief_location_service.dart';
import 'package:dropora/viewmodels/relief_map_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ReliefMapViewModel', () {
    late ReliefMapViewModel viewModel;

    setUp(() {
      viewModel = ReliefMapViewModel(
        LocalReliefLocationRepository(LocalReliefLocationService()),
      );
    });

    test('loads seeded sites and filters by site type', () async {
      await viewModel.loadLocations();

      expect(viewModel.totalCount, 5);
      expect(viewModel.countByType(ReliefSiteType.shelter), 2);
      expect(viewModel.selectedLocation?.name, 'Ward 4 Community Hall');

      viewModel.setTypeFilter(ReliefSiteType.depot);
      expect(viewModel.filteredLocations.length, 1);
      expect(viewModel.selectedLocation?.name, 'Central Depot A');
    });

    test('adds a new field pin and selects it', () async {
      await viewModel.loadLocations();

      final invalid = await viewModel.addLocation(
        name: '   ',
        type: ReliefSiteType.request,
        latitude: 13.07,
        longitude: 80.25,
        address: 'Zone X',
        summary: 'ignored',
      );
      expect(invalid, isFalse);

      final added = await viewModel.addLocation(
        name: 'South Bridge Aid Point',
        type: ReliefSiteType.team,
        latitude: 13.05,
        longitude: 80.24,
        address: 'South Bridge',
        summary: 'Temporary triage tent.',
      );
      expect(added, isTrue);
      expect(viewModel.totalCount, 6);
      expect(viewModel.selectedLocation?.name, 'South Bridge Aid Point');
    });
  });
}
