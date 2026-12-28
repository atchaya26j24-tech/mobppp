import 'package:dropora/data/models/relief_request.dart';
import 'package:dropora/data/services/relief_request_service.dart';

abstract interface class ReliefRequestRepository {
  Future<List<ReliefRequest>> getRequests();
  Future<void> saveAll(List<ReliefRequest> requests);
}

class LocalReliefRequestRepository implements ReliefRequestRepository {
  LocalReliefRequestRepository(this._service);

  final ReliefRequestService _service;

  @override
  Future<List<ReliefRequest>> getRequests() => _service.fetchRequests();

  @override
  Future<void> saveAll(List<ReliefRequest> requests) =>
      _service.saveRequests(requests);
}
