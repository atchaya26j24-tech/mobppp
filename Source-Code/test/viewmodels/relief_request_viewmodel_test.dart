import 'package:dropora/data/models/relief_request.dart';
import 'package:dropora/data/repositories/relief_request_repository.dart';
import 'package:dropora/data/services/relief_request_service.dart';
import 'package:dropora/viewmodels/relief_request_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ReliefRequestViewModel', () {
    late ReliefRequestViewModel viewModel;

    setUp(() {
      viewModel = ReliefRequestViewModel(
        LocalReliefRequestRepository(LocalReliefRequestService()),
      );
    });

    test('loads seeded requests and computes summary metrics', () async {
      await viewModel.loadRequests();

      expect(viewModel.totalCount, 3);
      expect(viewModel.pendingCount, 1);
      expect(viewModel.inProgressCount, 1);
      expect(viewModel.fulfilledCount, 1);
      expect(viewModel.totalBeneficiaries, 135);
    });

    test('creates, filters, updates status, and deletes relief requests',
        () async {
      await viewModel.loadRequests();

      final invalid = await viewModel.createRequest(
        title: '',
        description: 'missing title',
        location: 'Zone A',
        requesterName: 'Tester',
        beneficiariesCount: 5,
        category: ReliefCategory.food,
        urgency: ReliefUrgency.low,
      );
      expect(invalid, isFalse);

      final created = await viewModel.createRequest(
        title: 'Emergency blankets',
        description: 'Warm blankets for night shelter',
        location: 'Sector 9 School',
        requesterName: 'Atchaya',
        beneficiariesCount: 25,
        category: ReliefCategory.shelter,
        urgency: ReliefUrgency.high,
      );
      expect(created, isTrue);
      expect(viewModel.totalCount, 4);
      expect(viewModel.totalBeneficiaries, 160);

      viewModel.setSearchQuery('blankets');
      expect(viewModel.filteredRequests.length, 1);

      final newId = viewModel.filteredRequests.first.id;
      viewModel.clearFilters();

      await viewModel.updateStatus(newId, ReliefStatus.inProgress);
      expect(viewModel.inProgressCount, 2);

      await viewModel.updateStatus(newId, ReliefStatus.fulfilled);
      expect(viewModel.fulfilledCount, 2);

      await viewModel.deleteRequest(newId);
      expect(viewModel.totalCount, 3);
    });
  });
}
