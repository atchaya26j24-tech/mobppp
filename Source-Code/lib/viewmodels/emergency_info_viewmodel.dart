import 'package:dropora/data/models/emergency_info.dart';
import 'package:dropora/data/repositories/emergency_info_repository.dart';
import 'package:flutter/foundation.dart';

class EmergencyInfoViewModel extends ChangeNotifier {
  EmergencyInfoViewModel(this._repository);

  final EmergencyInfoRepository _repository;

  List<EmergencyContact> _contacts = const <EmergencyContact>[];
  List<SafetyGuideline> _guidelines = const <SafetyGuideline>[];
  final Set<String> _completedStepKeys = <String>{};
  bool _isLoading = false;
  EmergencyCategory? _categoryFilter;
  String _searchQuery = '';

  List<EmergencyContact> get contacts => _contacts;
  List<SafetyGuideline> get guidelines => _guidelines;
  bool get isLoading => _isLoading;
  EmergencyCategory? get categoryFilter => _categoryFilter;
  String get searchQuery => _searchQuery;

  int get totalSteps =>
      _guidelines.fold(0, (sum, guideline) => sum + guideline.steps.length);
  int get completedStepCount => _completedStepKeys.length;
  double get readinessProgress =>
      totalSteps == 0 ? 0.0 : completedStepCount / totalSteps;

  List<EmergencyContact> get filteredContacts {
    final query = _searchQuery.trim().toLowerCase();
    return List<EmergencyContact>.unmodifiable(
      _contacts.where((contact) {
        if (_categoryFilter != null && contact.category != _categoryFilter) {
          return false;
        }
        if (query.isEmpty) return true;
        return contact.name.toLowerCase().contains(query) ||
            contact.phone.toLowerCase().contains(query) ||
            contact.description.toLowerCase().contains(query) ||
            contact.category.label.toLowerCase().contains(query);
      }),
    );
  }

  List<SafetyGuideline> get filteredGuidelines {
    final query = _searchQuery.trim().toLowerCase();
    return List<SafetyGuideline>.unmodifiable(
      _guidelines.where((guideline) {
        if (_categoryFilter != null && guideline.category != _categoryFilter) {
          return false;
        }
        if (query.isEmpty) return true;
        return guideline.title.toLowerCase().contains(query) ||
            guideline.summary.toLowerCase().contains(query) ||
            guideline.category.label.toLowerCase().contains(query) ||
            guideline.steps.any((s) => s.toLowerCase().contains(query));
      }),
    );
  }

  Future<void> loadEmergencyInfo() async {
    _isLoading = true;
    notifyListeners();
    try {
      _contacts = List<EmergencyContact>.unmodifiable(
        await _repository.getContacts(),
      );
      _guidelines = List<SafetyGuideline>.unmodifiable(
        await _repository.getGuidelines(),
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _stepKey(String guidelineId, int stepIndex) =>
      '$guidelineId::$stepIndex';

  bool isStepCompleted(String guidelineId, int stepIndex) =>
      _completedStepKeys.contains(_stepKey(guidelineId, stepIndex));

  void toggleStep(String guidelineId, int stepIndex) {
    final key = _stepKey(guidelineId, stepIndex);
    if (_completedStepKeys.contains(key)) {
      _completedStepKeys.remove(key);
    } else {
      _completedStepKeys.add(key);
    }
    notifyListeners();
  }

  void resetChecklist() {
    if (_completedStepKeys.isEmpty) return;
    _completedStepKeys.clear();
    notifyListeners();
  }

  void setCategoryFilter(EmergencyCategory? category) {
    if (_categoryFilter == category) return;
    _categoryFilter = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void clearFilters() {
    if (_categoryFilter == null && _searchQuery.isEmpty) return;
    _categoryFilter = null;
    _searchQuery = '';
    notifyListeners();
  }
}
