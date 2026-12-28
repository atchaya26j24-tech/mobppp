import 'package:dropora/data/models/relief_request.dart';
import 'package:dropora/data/models/volunteer.dart';
import 'package:dropora/data/repositories/volunteer_repository.dart';
import 'package:dropora/data/services/volunteer_service.dart';
import 'package:dropora/viewmodels/volunteer_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('VolunteerViewModel', () {
    late VolunteerViewModel viewModel;

    setUp(() {
      viewModel = VolunteerViewModel(
        LocalVolunteerRepository(LocalVolunteerService()),
      );
    });

    test('loads seeded volunteers and computes summary metrics', () async {
      await viewModel.loadVolunteers();

      expect(viewModel.totalCount, 4);
      expect(viewModel.availableCount, 2);
      expect(viewModel.assignedCount, 1);
      expect(viewModel.offlineCount, 1);
      expect(viewModel.totalMissions, 32);
    });

    test('adds, updates status, logs mission, filters, and deletes volunteers',
        () async {
      await viewModel.loadVolunteers();

      final invalid = await viewModel.addVolunteer(
        fullName: '',
        phone: '999',
        skill: ReliefCategory.food,
        assignedZone: 'Zone A',
      );
      expect(invalid, isFalse);

      final added = await viewModel.addVolunteer(
        fullName: 'Rohan Mehta',
        phone: '+91 98000 12345',
        skill: ReliefCategory.rescue,
        assignedZone: 'South Hub',
      );
      expect(added, isTrue);
      expect(viewModel.totalCount, 5);
      expect(viewModel.availableCount, 3);

      final id = viewModel.volunteers.first.id;
      await viewModel.updateStatus(id, VolunteerStatus.assigned);
      expect(viewModel.assignedCount, 2);

      await viewModel.logCompletedMission(id);
      expect(viewModel.volunteers.first.completedMissions, 1);
      expect(viewModel.totalMissions, 33);

      viewModel.setStatusFilter(VolunteerStatus.assigned);
      expect(viewModel.filteredVolunteers.length, 2);

      viewModel.clearFilters();
      viewModel.setSearchQuery('rohan');
      expect(viewModel.filteredVolunteers.length, 1);

      await viewModel.deleteVolunteer(id);
      expect(viewModel.totalCount, 4);
    });
  });
}
