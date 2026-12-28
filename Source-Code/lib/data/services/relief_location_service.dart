import 'package:dropora/data/models/relief_location.dart';

abstract interface class ReliefLocationService {
  Future<List<ReliefLocation>> fetchLocations();
  Future<void> saveLocations(List<ReliefLocation> locations);
}

class LocalReliefLocationService implements ReliefLocationService {
  LocalReliefLocationService({bool seedSamples = true})
      : _locations = seedSamples
            ? List<ReliefLocation>.of(_initialSamples)
            : <ReliefLocation>[];

  static const List<ReliefLocation> _initialSamples = [
    ReliefLocation(
      id: 'loc-1',
      name: 'Ward 4 Community Hall',
      type: ReliefSiteType.request,
      latitude: 13.0827,
      longitude: 80.2707,
      address: 'Ward 4, Central Zone',
      summary: 'Critical drinking water request for 45 displaced people.',
      statusLabel: 'Critical',
    ),
    ReliefLocation(
      id: 'loc-2',
      name: 'Central Depot A',
      type: ReliefSiteType.depot,
      latitude: 13.0674,
      longitude: 80.2376,
      address: 'Industrial Estate Rd',
      summary: 'Main staging depot holding water crates and dry rations.',
      statusLabel: 'Low stock',
    ),
    ReliefLocation(
      id: 'loc-3',
      name: 'East River Relief Camp',
      type: ReliefSiteType.shelter,
      latitude: 13.0475,
      longitude: 80.2824,
      address: 'East River Bank Sector 2',
      summary: 'Active shelter supporting 30 families with medical desk.',
      statusLabel: 'Open',
    ),
    ReliefLocation(
      id: 'loc-4',
      name: 'North Shelter Annex',
      type: ReliefSiteType.shelter,
      latitude: 13.1067,
      longitude: 80.2206,
      address: 'North Avenue Block C',
      summary: 'Overflow shelter with 60 residents; food packs delivered.',
      statusLabel: 'Open',
    ),
    ReliefLocation(
      id: 'loc-5',
      name: 'Medical Hub East',
      type: ReliefSiteType.team,
      latitude: 13.0588,
      longitude: 80.2580,
      address: 'Civic Health Annex',
      summary: 'Volunteer response base coordinating triage & trauma kits.',
      statusLabel: 'On duty',
    ),
  ];

  final List<ReliefLocation> _locations;

  @override
  Future<List<ReliefLocation>> fetchLocations() async {
    return List<ReliefLocation>.unmodifiable(_locations);
  }

  @override
  Future<void> saveLocations(List<ReliefLocation> locations) async {
    _locations
      ..clear()
      ..addAll(locations);
  }
}
