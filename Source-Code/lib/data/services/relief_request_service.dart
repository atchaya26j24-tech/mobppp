import 'package:dropora/data/models/relief_request.dart';

/// Offline-first data service contract for relief requests.
abstract interface class ReliefRequestService {
  Future<List<ReliefRequest>> fetchRequests();
  Future<void> saveRequests(List<ReliefRequest> requests);
}

/// Local in-memory service seeded with realistic sample relief requests.
class LocalReliefRequestService implements ReliefRequestService {
  LocalReliefRequestService({bool seedSamples = true})
      : _requests = seedSamples
            ? List<ReliefRequest>.of(_initialSamples)
            : <ReliefRequest>[];

  static final List<ReliefRequest> _initialSamples = [
    ReliefRequest(
      id: 'rel-1',
      title: 'Clean drinking water supply',
      description: 'Need bottled water crates for displaced families near the school.',
      location: 'Ward 4 Community Hall',
      requesterName: 'Maya Patel',
      beneficiariesCount: 45,
      category: ReliefCategory.water,
      urgency: ReliefUrgency.critical,
      status: ReliefStatus.pending,
      createdAt: DateTime(2026, 12, 28, 9, 15),
    ),
    ReliefRequest(
      id: 'rel-2',
      title: 'First-aid kits and medicines',
      description: 'Basic bandages, antiseptic, fever tablets, and ORS packets.',
      location: 'East River Relief Camp',
      requesterName: 'Dr. Arun Nair',
      beneficiariesCount: 30,
      category: ReliefCategory.medical,
      urgency: ReliefUrgency.high,
      status: ReliefStatus.inProgress,
      createdAt: DateTime(2026, 12, 28, 8, 40),
    ),
    ReliefRequest(
      id: 'rel-3',
      title: 'Dry food ration packs',
      description: 'Rice, lentils, cooking oil, and infant formula delivered.',
      location: 'North Shelter Annex',
      requesterName: 'Priya Menon',
      beneficiariesCount: 60,
      category: ReliefCategory.food,
      urgency: ReliefUrgency.medium,
      status: ReliefStatus.fulfilled,
      createdAt: DateTime(2026, 12, 27, 17, 20),
    ),
  ];

  final List<ReliefRequest> _requests;

  @override
  Future<List<ReliefRequest>> fetchRequests() async {
    return List<ReliefRequest>.unmodifiable(_requests);
  }

  @override
  Future<void> saveRequests(List<ReliefRequest> requests) async {
    _requests
      ..clear()
      ..addAll(requests);
  }
}
