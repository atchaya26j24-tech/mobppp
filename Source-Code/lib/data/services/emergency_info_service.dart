import 'package:dropora/data/models/emergency_info.dart';

abstract interface class EmergencyInfoService {
  Future<List<EmergencyContact>> fetchContacts();
  Future<List<SafetyGuideline>> fetchGuidelines();
}

class LocalEmergencyInfoService implements EmergencyInfoService {
  const LocalEmergencyInfoService();

  static const List<EmergencyContact> _contacts = [
    EmergencyContact(
      id: 'em-1',
      name: 'National Emergency Response',
      phone: '112',
      category: EmergencyCategory.helpline,
      description: 'Single emergency number for police, fire, and rescue.',
    ),
    EmergencyContact(
      id: 'em-2',
      name: 'Ambulance & Medical Aid',
      phone: '108',
      category: EmergencyCategory.medical,
      description: 'Emergency medical transport and triage dispatch.',
    ),
    EmergencyContact(
      id: 'em-3',
      name: 'Fire & Rescue Services',
      phone: '101',
      category: EmergencyCategory.fire,
      description: 'Fire suppression and structural rescue operations.',
    ),
    EmergencyContact(
      id: 'em-4',
      name: 'Disaster Management Control',
      phone: '1070',
      category: EmergencyCategory.flood,
      description: 'State emergency operations center and flood alerts.',
    ),
    EmergencyContact(
      id: 'em-5',
      name: 'Dropora Dispatch Desk',
      phone: '+91 44 2500 1122',
      category: EmergencyCategory.shelter,
      description: 'Field coordination for depots, routes, and shelters.',
    ),
  ];

  static const List<SafetyGuideline> _guidelines = [
    SafetyGuideline(
      id: 'sg-1',
      title: 'Flood & Waterlogging Safety',
      category: EmergencyCategory.flood,
      summary: 'Immediate actions when water levels rise around relief zones.',
      isCritical: true,
      steps: [
        'Move people and dry rations to elevated floors immediately.',
        'Avoid walking or driving through moving floodwater.',
        'Turn off main electrical breakers if water enters the building.',
        'Use only sealed or boiled drinking water and ORS packets.',
      ],
    ),
    SafetyGuideline(
      id: 'sg-2',
      title: 'Basic First Aid & Triage',
      category: EmergencyCategory.medical,
      summary: 'Stabilize minor injuries while awaiting medical transport.',
      isCritical: true,
      steps: [
        'Check scene safety and wear disposable gloves before care.',
        'Apply firm, clean pressure to control active bleeding.',
        'Keep injured individuals warm, calm, and hydrated if alert.',
        'Log symptoms and handoff time for arriving ambulance teams.',
      ],
    ),
    SafetyGuideline(
      id: 'sg-3',
      title: 'Fire Evacuation Protocol',
      category: EmergencyCategory.fire,
      summary: 'Rapid evacuation steps for depots and community shelters.',
      isCritical: true,
      steps: [
        'Raise the alarm and call Fire & Rescue (101) right away.',
        'Evacuate via the nearest marked exit; never use elevators.',
        'Stay low beneath smoke and cover mouth with a damp cloth.',
        'Complete a headcount at the designated assembly point.',
      ],
    ),
    SafetyGuideline(
      id: 'sg-4',
      title: 'Shelter Hygiene & Supply Care',
      category: EmergencyCategory.shelter,
      summary: 'Daily practices that prevent illness in crowded shelters.',
      steps: [
        'Separate clean water storage from sanitation and waste areas.',
        'Wash hands with soap or sanitizer before handling food packs.',
        'Store medicines in dry, labeled containers out of direct sun.',
        'Report any fever or waterborne symptoms to the medical desk.',
      ],
    ),
  ];

  @override
  Future<List<EmergencyContact>> fetchContacts() async => _contacts;

  @override
  Future<List<SafetyGuideline>> fetchGuidelines() async => _guidelines;
}
