import 'package:dropora/data/models/relief_location.dart';
import 'package:dropora/data/services/relief_location_service.dart';

abstract interface class ReliefLocationRepository {
  Future<List<ReliefLocation>> getLocations();
  Future<void> saveAll(List<ReliefLocation> locations);
}

class LocalReliefLocationRepository implements ReliefLocationRepository {
  LocalReliefLocationRepository(this._service);

  final ReliefLocationService _service;

  @override
  Future<List<ReliefLocation>> getLocations() => _service.fetchLocations();

  @override
  Future<void> saveAll(List<ReliefLocation> locations) =>
      _service.saveLocations(locations);
}
