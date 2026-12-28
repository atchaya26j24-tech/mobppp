import 'package:dropora/data/models/emergency_info.dart';
import 'package:dropora/data/repositories/emergency_info_repository.dart';
import 'package:dropora/data/services/emergency_info_service.dart';
import 'package:dropora/viewmodels/emergency_info_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EmergencyInfoViewModel', () {
    late EmergencyInfoViewModel viewModel;

    setUp(() {
      viewModel = EmergencyInfoViewModel(
        const LocalEmergencyInfoRepository(LocalEmergencyInfoService()),
      );
    });

    test('loads contacts and safety guidelines with readiness progress',
        () async {
      await viewModel.loadEmergencyInfo();

      expect(viewModel.contacts.length, 5);
      expect(viewModel.guidelines.length, 4);
      expect(viewModel.totalSteps, 16);
      expect(viewModel.completedStepCount, 0);
      expect(viewModel.readinessProgress, 0.0);

      viewModel.toggleStep('sg-1', 0);
      expect(viewModel.isStepCompleted('sg-1', 0), isTrue);
      expect(viewModel.completedStepCount, 1);
      expect(viewModel.readinessProgress, closeTo(1 / 16, 1e-9));

      viewModel.toggleStep('sg-1', 0);
      expect(viewModel.completedStepCount, 0);

      viewModel.toggleStep('sg-2', 1);
      viewModel.resetChecklist();
      expect(viewModel.completedStepCount, 0);
    });

    test('filters hotlines and guidelines by category and search query',
        () async {
      await viewModel.loadEmergencyInfo();

      viewModel.setCategoryFilter(EmergencyCategory.fire);
      expect(viewModel.filteredContacts.length, 1);
      expect(viewModel.filteredContacts.first.phone, '101');
      expect(viewModel.filteredGuidelines.length, 1);
      expect(viewModel.filteredGuidelines.first.id, 'sg-3');

      viewModel.clearFilters();
      viewModel.setSearchQuery('flood');
      expect(viewModel.filteredContacts.first.phone, '1070');
      expect(viewModel.filteredGuidelines.first.id, 'sg-1');

      viewModel.setSearchQuery('no-such-item-xyz');
      expect(viewModel.filteredContacts, isEmpty);
      expect(viewModel.filteredGuidelines, isEmpty);
    });
  });
}
