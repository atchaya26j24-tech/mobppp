import 'package:dropora/viewmodels/onboarding_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('OnboardingViewModel', () {
    late OnboardingViewModel viewModel;

    setUp(() {
      viewModel = OnboardingViewModel();
    });

    test('navigates forward and backward within bounds', () {
      expect(viewModel.currentPage, 0);
      expect(viewModel.isFirstPage, isTrue);
      expect(viewModel.isLastPage, isFalse);

      viewModel.previousPage();
      expect(viewModel.currentPage, 0);

      viewModel.nextPage();
      expect(viewModel.currentPage, 1);

      viewModel.nextPage();
      expect(viewModel.currentPage, 2);
      expect(viewModel.isLastPage, isTrue);

      viewModel.nextPage();
      expect(viewModel.currentPage, 2);
    });

    test('ignores out-of-range indices', () {
      viewModel.setPage(-1);
      expect(viewModel.currentPage, 0);

      viewModel.setPage(99);
      expect(viewModel.currentPage, 0);
    });
  });
}
