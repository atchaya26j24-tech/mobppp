import 'package:dropora/data/models/volunteer.dart';
import 'package:dropora/data/services/volunteer_service.dart';

abstract interface class VolunteerRepository {
  Future<List<Volunteer>> getVolunteers();
  Future<void> saveAll(List<Volunteer> volunteers);
}

class LocalVolunteerRepository implements VolunteerRepository {
  LocalVolunteerRepository(this._service);

  final VolunteerService _service;

  @override
  Future<List<Volunteer>> getVolunteers() => _service.fetchVolunteers();

  @override
  Future<void> saveAll(List<Volunteer> volunteers) =>
      _service.saveVolunteers(volunteers);
}
