import 'package:material_ui/material_ui.dart';

enum EmergencyCategory {
  medical,
  fire,
  flood,
  shelter,
  helpline;

  String get label => switch (this) {
        EmergencyCategory.medical => 'Medical',
        EmergencyCategory.fire => 'Fire',
        EmergencyCategory.flood => 'Flood',
        EmergencyCategory.shelter => 'Shelter',
        EmergencyCategory.helpline => 'Helpline',
      };

  IconData get icon => switch (this) {
        EmergencyCategory.medical => Icons.medical_services_outlined,
        EmergencyCategory.fire => Icons.local_fire_department_outlined,
        EmergencyCategory.flood => Icons.flood_outlined,
        EmergencyCategory.shelter => Icons.home_work_outlined,
        EmergencyCategory.helpline => Icons.support_agent_outlined,
      };
}

@immutable
class EmergencyContact {
  const EmergencyContact({
    required this.id,
    required this.name,
    required this.phone,
    required this.category,
    required this.description,
    this.is24x7 = true,
  });

  final String id;
  final String name;
  final String phone;
  final EmergencyCategory category;
  final String description;
  final bool is24x7;
}

@immutable
class SafetyGuideline {
  const SafetyGuideline({
    required this.id,
    required this.title,
    required this.category,
    required this.summary,
    required this.steps,
    this.isCritical = false,
  });

  final String id;
  final String title;
  final EmergencyCategory category;
  final String summary;
  final List<String> steps;
  final bool isCritical;
}
