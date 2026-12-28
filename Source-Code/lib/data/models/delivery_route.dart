import 'package:material_ui/material_ui.dart';

enum StopStatus {
  pending,
  enRoute,
  delivered,
  skipped;

  String get label => switch (this) {
        StopStatus.pending => 'Pending',
        StopStatus.enRoute => 'En route',
        StopStatus.delivered => 'Delivered',
        StopStatus.skipped => 'Skipped',
      };
}

enum StopPriority {
  normal,
  high,
  critical;

  String get label => switch (this) {
        StopPriority.normal => 'Normal',
        StopPriority.high => 'High',
        StopPriority.critical => 'Critical',
      };

  int get rank => switch (this) {
        StopPriority.normal => 0,
        StopPriority.high => 1,
        StopPriority.critical => 2,
      };
}

@immutable
class DeliveryStop {
  const DeliveryStop({
    required this.id,
    required this.locationName,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.supplySummary,
    this.status = StopStatus.pending,
    this.priority = StopPriority.normal,
  });

  final String id;
  final String locationName;
  final String address;
  final double latitude;
  final double longitude;
  final String supplySummary;
  final StopStatus status;
  final StopPriority priority;

  String get coordinatesLabel =>
      '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';

  DeliveryStop copyWith({
    String? id,
    String? locationName,
    String? address,
    double? latitude,
    double? longitude,
    String? supplySummary,
    StopStatus? status,
    StopPriority? priority,
  }) {
    return DeliveryStop(
      id: id ?? this.id,
      locationName: locationName ?? this.locationName,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      supplySummary: supplySummary ?? this.supplySummary,
      status: status ?? this.status,
      priority: priority ?? this.priority,
    );
  }
}

@immutable
class DeliveryRouteMeta {
  const DeliveryRouteMeta({
    required this.id,
    required this.title,
    required this.driverName,
    required this.vehicleCode,
  });

  final String id;
  final String title;
  final String driverName;
  final String vehicleCode;
}
