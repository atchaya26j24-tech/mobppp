import 'package:dropora/data/models/relief_request.dart';
import 'package:material_ui/material_ui.dart';

enum VolunteerStatus {
  available,
  assigned,
  offline;

  String get label => switch (this) {
        VolunteerStatus.available => 'Available',
        VolunteerStatus.assigned => 'Assigned',
        VolunteerStatus.offline => 'Offline',
      };
}

@immutable
class Volunteer {
  const Volunteer({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.skill,
    required this.assignedZone,
    this.status = VolunteerStatus.available,
    this.completedMissions = 0,
  });

  final String id;
  final String fullName;
  final String phone;
  final ReliefCategory skill;
  final String assignedZone;
  final VolunteerStatus status;
  final int completedMissions;

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'V';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Volunteer copyWith({
    String? id,
    String? fullName,
    String? phone,
    ReliefCategory? skill,
    String? assignedZone,
    VolunteerStatus? status,
    int? completedMissions,
  }) {
    return Volunteer(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      skill: skill ?? this.skill,
      assignedZone: assignedZone ?? this.assignedZone,
      status: status ?? this.status,
      completedMissions: completedMissions ?? this.completedMissions,
    );
  }
}
