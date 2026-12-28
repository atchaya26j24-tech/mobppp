import 'package:dropora/data/models/emergency_info.dart';
import 'package:dropora/data/services/emergency_info_service.dart';

abstract interface class EmergencyInfoRepository {
  Future<List<EmergencyContact>> getContacts();
  Future<List<SafetyGuideline>> getGuidelines();
}

class LocalEmergencyInfoRepository implements EmergencyInfoRepository {
  const LocalEmergencyInfoRepository(this._service);

  final EmergencyInfoService _service;

  @override
  Future<List<EmergencyContact>> getContacts() => _service.fetchContacts();

  @override
  Future<List<SafetyGuideline>> getGuidelines() => _service.fetchGuidelines();
}
