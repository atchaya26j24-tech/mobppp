import 'package:dropora/data/models/onboarding_page_data.dart';
import 'package:material_ui/material_ui.dart';

class OnboardingViewModel extends ChangeNotifier {
  OnboardingViewModel({List<OnboardingPageData>? pages})
      : pages = pages ?? _defaultPages;

  static const List<OnboardingPageData> _defaultPages = [
    OnboardingPageData(
      badge: 'Offline First',
      title: 'Capture ideas anywhere',
      description:
          'Save notes, tasks, and quick drops locally so your workspace stays ready even without a connection.',
      icon: Icons.bolt_outlined,
    ),
    OnboardingPageData(
      badge: 'Clean MVVM',
      title: 'Organized by design',
      description:
          'Built with a modular structure and shared Material 3 components for fast, predictable updates.',
      icon: Icons.layers_outlined,
    ),
    OnboardingPageData(
      badge: 'Light & Dark',
      title: 'Crafted for every screen',
      description:
          'Adaptive typography, accessible colors, and smooth controls tuned for mobile and web.',
      icon: Icons.palette_outlined,
    ),
  ];

  final List<OnboardingPageData> pages;
  int _currentPage = 0;

  int get currentPage => _currentPage;
  int get totalPages => pages.length;
  bool get isFirstPage => _currentPage == 0;
  bool get isLastPage => _currentPage >= pages.length - 1;

  void setPage(int index) {
    if (index < 0 || index >= pages.length || index == _currentPage) return;
    _currentPage = index;
    notifyListeners();
  }

  void nextPage() {
    if (isLastPage) return;
    _currentPage += 1;
    notifyListeners();
  }

  void previousPage() {
    if (isFirstPage) return;
    _currentPage -= 1;
    notifyListeners();
  }
}
