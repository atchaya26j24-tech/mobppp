import 'package:dropora/data/models/relief_location.dart';
import 'package:dropora/data/repositories/relief_location_repository.dart';
import 'package:flutter/foundation.dart';

class ReliefMapViewModel extends ChangeNotifier {
  ReliefMapViewModel(this._repository);

  final ReliefLocationRepository _repository;

  List<ReliefLocation> _locations = <ReliefLocation>[];
  bool _isLoading = false;
  ReliefSiteType? _typeFilter;
  String? _selectedLocationId;
  int _nextId = 1;

  static const double defaultLatitude = 13.0725;
  static const double defaultLongitude = 80.2550;

  List<ReliefLocation> get locations =>
      List<ReliefLocation>.unmodifiable(_locations);
  bool get isLoading => _isLoading;
  ReliefSiteType? get typeFilter => _typeFilter;

  int get totalCount => _locations.length;
  int countByType(ReliefSiteType type) =>
      _locations.where((loc) => loc.type == type).length;

  List<ReliefLocation> get filteredLocations {
    if (_typeFilter == null) return locations;
    return List<ReliefLocation>.unmodifiable(
      _locations.where((loc) => loc.type == _typeFilter),
    );
  }

  ReliefLocation? get selectedLocation {
    final visible = filteredLocations;
    if (visible.isEmpty) return null;
    if (_selectedLocationId == null) return visible.first;
    for (final loc in visible) {
      if (loc.id == _selectedLocationId) return loc;
    }
    return visible.first;
  }

  Future<void> loadLocations() async {
    _isLoading = true;
    notifyListeners();
    try {
      _locations = List<ReliefLocation>.of(await _repository.getLocations());
      if (_locations.isNotEmpty && _selectedLocationId == null) {
        _selectedLocationId = _locations.first.id;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setTypeFilter(ReliefSiteType? type) {
    if (_typeFilter == type) return;
    _typeFilter = type;
    final visible = filteredLocations;
    if (visible.isNotEmpty &&
        !visible.any((loc) => loc.id == _selectedLocationId)) {
      _selectedLocationId = visible.first.id;
    }
    notifyListeners();
  }

  void selectLocation(String id) {
    if (_selectedLocationId == id) return;
    _selectedLocationId = id;
    notifyListeners();
  }

  Future<bool> addLocation({
    required String name,
    required ReliefSiteType type,
    required double latitude,
    required double longitude,
    required String address,
    required String summary,
    String statusLabel = 'Active',
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) return false;

    final next = ReliefLocation(
      id: 'loc-${DateTime.now().microsecondsSinceEpoch}-${_nextId++}',
      name: trimmedName,
      type: type,
      latitude: latitude,
      longitude: longitude,
      address: address.trim().isEmpty ? 'Field pin' : address.trim(),
      summary: summary.trim(),
      statusLabel: statusLabel,
    );

    _locations = <ReliefLocation>[next, ..._locations];
    _selectedLocationId = next.id;
    await _repository.saveAll(_locations);
    notifyListeners();
    return true;
  }
}
