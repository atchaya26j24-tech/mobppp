import 'package:dropora/data/models/relief_request.dart';
import 'package:dropora/data/models/volunteer.dart';

abstract interface class VolunteerService {
  Future<List<Volunteer>> fetchVolunteers();
  Future<void> saveVolunteers(List<Volunteer> volunteers);
}

class LocalVolunteerService implements VolunteerService {
  LocalVolunteerService({bool seedSamples = true})
      : _volunteers = seedSamples
            ? List<Volunteer>.of(_initialSamples)
            : <Volunteer>[];

  static final List<Volunteer> _initialSamples = [
    const Volunteer(
      id: 'vol-1',
      fullName: 'Ananya Rao',
      phone: '+91 98400 11223',
      skill: ReliefCategory.medical,
      assignedZone: 'East River Relief Camp',
      status: VolunteerStatus.assigned,
      completedMissions: 7,
    ),
    const Volunteer(
      id: 'vol-2',
      fullName: 'Karthik Subramanian',
      phone: '+91 98400 44556',
      skill: ReliefCategory.water,
      assignedZone: 'Central Depot A',
      status: VolunteerStatus.available,
      completedMissions: 4,
    ),
    const Volunteer(
      id: 'vol-3',
      fullName: 'Meera Krishnan',
      phone: '+91 98400 77889',
      skill: ReliefCategory.food,
      assignedZone: 'North Shelter Annex',
      status: VolunteerStatus.available,
      completedMissions: 9,
    ),
    const Volunteer(
      id: 'vol-4',
      fullName: 'Vikram Dev',
      phone: '+91 98400 99001',
      skill: ReliefCategory.rescue,
      assignedZone: 'Ward 4 Community Hall',
      status: VolunteerStatus.offline,
      completedMissions: 12,
    ),
  ];

  final List<Volunteer> _volunteers;

  @override
  Future<List<Volunteer>> fetchVolunteers() async {
    return List<Volunteer>.unmodifiable(_volunteers);
  }

  @override
  Future<void> saveVolunteers(List<Volunteer> volunteers) async {
    _volunteers
      ..clear()
      ..addAll(volunteers);
  }
}
