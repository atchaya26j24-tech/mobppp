import 'package:dropora/data/models/relief_request.dart';
import 'package:dropora/data/models/volunteer.dart';
import 'package:dropora/data/repositories/volunteer_repository.dart';
import 'package:flutter/foundation.dart';

class VolunteerViewModel extends ChangeNotifier {
  VolunteerViewModel(this._repository);

  final VolunteerRepository _repository;

  List<Volunteer> _volunteers = <Volunteer>[];
  bool _isLoading = false;
  VolunteerStatus? _statusFilter;
  String _searchQuery = '';
  int _nextId = 1;

  List<Volunteer> get volunteers => List<Volunteer>.unmodifiable(_volunteers);
  bool get isLoading => _isLoading;
  VolunteerStatus? get statusFilter => _statusFilter;
  String get searchQuery => _searchQuery;

  int get totalCount => _volunteers.length;
  int get availableCount =>
      _volunteers.where((v) => v.status == VolunteerStatus.available).length;
  int get assignedCount =>
      _volunteers.where((v) => v.status == VolunteerStatus.assigned).length;
  int get offlineCount =>
      _volunteers.where((v) => v.status == VolunteerStatus.offline).length;
  int get totalMissions =>
      _volunteers.fold(0, (sum, v) => sum + v.completedMissions);

  List<Volunteer> get filteredVolunteers {
    final query = _searchQuery.trim().toLowerCase();
    final filtered = _volunteers.where((volunteer) {
      if (_statusFilter != null && volunteer.status != _statusFilter) {
        return false;
      }
      if (query.isEmpty) return true;
      return volunteer.fullName.toLowerCase().contains(query) ||
          volunteer.assignedZone.toLowerCase().contains(query) ||
          volunteer.phone.toLowerCase().contains(query) ||
          volunteer.skill.label.toLowerCase().contains(query);
    });
    return List<Volunteer>.unmodifiable(filtered);
  }

  Future<void> loadVolunteers() async {
    _isLoading = true;
    notifyListeners();
    try {
      _volunteers = List<Volunteer>.of(await _repository.getVolunteers());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addVolunteer({
    required String fullName,
    required String phone,
    required ReliefCategory skill,
    required String assignedZone,
    VolunteerStatus status = VolunteerStatus.available,
  }) async {
    final trimmedName = fullName.trim();
    final trimmedPhone = phone.trim();
    final trimmedZone = assignedZone.trim();
    if (trimmedName.isEmpty || trimmedPhone.isEmpty || trimmedZone.isEmpty) {
      return false;
    }

    final next = Volunteer(
      id: 'vol-${DateTime.now().microsecondsSinceEpoch}-${_nextId++}',
      fullName: trimmedName,
      phone: trimmedPhone,
      skill: skill,
      assignedZone: trimmedZone,
      status: status,
    );

    _volunteers = <Volunteer>[next, ..._volunteers];
    await _repository.saveAll(_volunteers);
    notifyListeners();
    return true;
  }

  Future<void> updateStatus(String id, VolunteerStatus nextStatus) async {
    _volunteers = _volunteers
        .map(
          (v) => v.id == id ? v.copyWith(status: nextStatus) : v,
        )
        .toList();
    await _repository.saveAll(_volunteers);
    notifyListeners();
  }

  Future<void> logCompletedMission(String id) async {
    _volunteers = _volunteers
        .map(
          (v) => v.id == id
              ? v.copyWith(completedMissions: v.completedMissions + 1)
              : v,
        )
        .toList();
    await _repository.saveAll(_volunteers);
    notifyListeners();
  }

  Future<void> deleteVolunteer(String id) async {
    _volunteers = _volunteers.where((v) => v.id != id).toList();
    await _repository.saveAll(_volunteers);
    notifyListeners();
  }

  void setStatusFilter(VolunteerStatus? status) {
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
