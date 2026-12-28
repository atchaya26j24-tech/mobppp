import 'package:dropora/data/models/relief_request.dart';
import 'package:dropora/data/repositories/relief_request_repository.dart';
import 'package:flutter/foundation.dart';

class ReliefRequestViewModel extends ChangeNotifier {
  ReliefRequestViewModel(this._repository);

  final ReliefRequestRepository _repository;

  List<ReliefRequest> _requests = <ReliefRequest>[];
  bool _isLoading = false;
  ReliefStatus? _statusFilter;
  String _searchQuery = '';
  int _nextId = 1;

  List<ReliefRequest> get requests =>
      List<ReliefRequest>.unmodifiable(_requests);
  bool get isLoading => _isLoading;
  ReliefStatus? get statusFilter => _statusFilter;
  String get searchQuery => _searchQuery;

  int get totalCount => _requests.length;
  int get pendingCount =>
      _requests.where((r) => r.status == ReliefStatus.pending).length;
  int get inProgressCount =>
      _requests.where((r) => r.status == ReliefStatus.inProgress).length;
  int get fulfilledCount =>
      _requests.where((r) => r.status == ReliefStatus.fulfilled).length;
  int get totalBeneficiaries =>
      _requests.fold(0, (sum, r) => sum + r.beneficiariesCount);

  List<ReliefRequest> get filteredRequests {
    final query = _searchQuery.trim().toLowerCase();
    final filtered = _requests.where((request) {
      if (_statusFilter != null && request.status != _statusFilter) {
        return false;
      }
      if (query.isEmpty) return true;
      return request.title.toLowerCase().contains(query) ||
          request.description.toLowerCase().contains(query) ||
          request.location.toLowerCase().contains(query) ||
          request.requesterName.toLowerCase().contains(query) ||
          request.category.label.toLowerCase().contains(query);
    });
    return List<ReliefRequest>.unmodifiable(filtered);
  }

  Future<void> loadRequests() async {
    _isLoading = true;
    notifyListeners();
    try {
      _requests = List<ReliefRequest>.of(await _repository.getRequests());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createRequest({
    required String title,
    required String description,
    required String location,
    required String requesterName,
    required int beneficiariesCount,
    required ReliefCategory category,
    required ReliefUrgency urgency,
  }) async {
    final trimmedTitle = title.trim();
    final trimmedLocation = location.trim();
    if (trimmedTitle.isEmpty ||
        trimmedLocation.isEmpty ||
        beneficiariesCount <= 0) {
      return false;
    }

    final next = ReliefRequest(
      id: 'rel-${DateTime.now().microsecondsSinceEpoch}-${_nextId++}',
      title: trimmedTitle,
      description: description.trim(),
      location: trimmedLocation,
      requesterName: requesterName.trim().isEmpty
          ? 'Community Member'
          : requesterName.trim(),
      beneficiariesCount: beneficiariesCount,
      category: category,
      urgency: urgency,
      status: ReliefStatus.pending,
      createdAt: DateTime.now(),
    );

    _requests = <ReliefRequest>[next, ..._requests];
    await _repository.saveAll(_requests);
    notifyListeners();
    return true;
  }

  Future<void> updateStatus(String id, ReliefStatus nextStatus) async {
    _requests = _requests
        .map(
          (request) =>
              request.id == id ? request.copyWith(status: nextStatus) : request,
        )
        .toList();
    await _repository.saveAll(_requests);
    notifyListeners();
  }

  Future<void> deleteRequest(String id) async {
    _requests = _requests.where((request) => request.id != id).toList();
    await _repository.saveAll(_requests);
    notifyListeners();
  }

  void setStatusFilter(ReliefStatus? status) {
    if (_statusFilter == status) return;
    _statusFilter = status;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void clearFilters() {
    if (_statusFilter == null && _searchQuery.isEmpty) return;
    _statusFilter = null;
    _searchQuery = '';
    notifyListeners();
  }
}
