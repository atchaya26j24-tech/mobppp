import 'package:material_ui/material_ui.dart';

enum ReliefCategory {
  food,
  water,
  medical,
  shelter,
  clothing,
  rescue;

  String get label => switch (this) {
        ReliefCategory.food => 'Food',
        ReliefCategory.water => 'Water',
        ReliefCategory.medical => 'Medical',
        ReliefCategory.shelter => 'Shelter',
        ReliefCategory.clothing => 'Clothing',
        ReliefCategory.rescue => 'Rescue',
      };

  IconData get icon => switch (this) {
        ReliefCategory.food => Icons.restaurant_outlined,
        ReliefCategory.water => Icons.water_drop_outlined,
        ReliefCategory.medical => Icons.medical_services_outlined,
        ReliefCategory.shelter => Icons.home_work_outlined,
        ReliefCategory.clothing => Icons.checkroom_outlined,
        ReliefCategory.rescue => Icons.health_and_safety_outlined,
      };
}

enum ReliefUrgency {
  low,
  medium,
  high,
  critical;

  String get label => switch (this) {
        ReliefUrgency.low => 'Low',
        ReliefUrgency.medium => 'Medium',
        ReliefUrgency.high => 'High',
        ReliefUrgency.critical => 'Critical',
      };
}

enum ReliefStatus {
  pending,
  inProgress,
  fulfilled,
  rejected;

  String get label => switch (this) {
        ReliefStatus.pending => 'Pending',
        ReliefStatus.inProgress => 'In Progress',
        ReliefStatus.fulfilled => 'Fulfilled',
        ReliefStatus.rejected => 'Rejected',
      };
}

@immutable
class ReliefRequest {
  const ReliefRequest({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.requesterName,
    required this.beneficiariesCount,
    required this.category,
    required this.urgency,
    this.status = ReliefStatus.pending,
    this.createdAt,
  });

  final String id;
  final String title;
  final String description;
  final String location;
  final String requesterName;
  final int beneficiariesCount;
  final ReliefCategory category;
  final ReliefUrgency urgency;
  final ReliefStatus status;
  final DateTime? createdAt;

  ReliefRequest copyWith({
    String? id,
    String? title,
    String? description,
    String? location,
    String? requesterName,
    int? beneficiariesCount,
    ReliefCategory? category,
    ReliefUrgency? urgency,
    ReliefStatus? status,
    DateTime? createdAt,
  }) {
    return ReliefRequest(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      location: location ?? this.location,
      requesterName: requesterName ?? this.requesterName,
      beneficiariesCount: beneficiariesCount ?? this.beneficiariesCount,
      category: category ?? this.category,
      urgency: urgency ?? this.urgency,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
