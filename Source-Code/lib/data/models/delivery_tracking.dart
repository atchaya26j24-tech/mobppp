import 'package:material_ui/material_ui.dart';

enum TrackingStage {
  dispatched,
  inTransit,
  arrived,
  delivered,
  delayed;

  String get label => switch (this) {
        TrackingStage.dispatched => 'Dispatched',
        TrackingStage.inTransit => 'In Transit',
        TrackingStage.arrived => 'Arrived',
        TrackingStage.delivered => 'Delivered',
        TrackingStage.delayed => 'Delayed',
      };

  int get stepIndex => switch (this) {
        TrackingStage.dispatched => 0,
        TrackingStage.inTransit => 1,
        TrackingStage.delayed => 1,
        TrackingStage.arrived => 2,
        TrackingStage.delivered => 3,
      };

  double get progress => (stepIndex + 1) / 4.0;
}

@immutable
class DeliveryEvent {
  const DeliveryEvent({
    required this.id,
    required this.stage,
    required this.note,
    required this.timestamp,
    required this.actorName,
  });

  final String id;
  final TrackingStage stage;
  final String note;
  final DateTime timestamp;
  final String actorName;

  String get formattedTime {
    final hh = timestamp.hour.toString().padLeft(2, '0');
    final mm = timestamp.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }
}

@immutable
class DeliveryShipment {
  const DeliveryShipment({
    required this.id,
    required this.trackingCode,
    required this.routeTitle,
    required this.destination,
    required this.recipientName,
    required this.driverName,
    required this.vehicleCode,
    required this.supplySummary,
    required this.currentStage,
    required this.estimatedArrival,
    required this.events,
  });

  final String id;
  final String trackingCode;
  final String routeTitle;
  final String destination;
  final String recipientName;
  final String driverName;
  final String vehicleCode;
  final String supplySummary;
  final TrackingStage currentStage;
  final DateTime estimatedArrival;
  final List<DeliveryEvent> events;

  bool get isDelivered => currentStage == TrackingStage.delivered;
  bool get isDelayed => currentStage == TrackingStage.delayed;
  double get progress => currentStage.progress;

  String get formattedEta {
    final hh = estimatedArrival.hour.toString().padLeft(2, '0');
    final mm = estimatedArrival.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  DeliveryShipment copyWith({
    String? id,
    String? trackingCode,
    String? routeTitle,
    String? destination,
    String? recipientName,
    String? driverName,
    String? vehicleCode,
    String? supplySummary,
    TrackingStage? currentStage,
    DateTime? estimatedArrival,
    List<DeliveryEvent>? events,
  }) {
    return DeliveryShipment(
      id: id ?? this.id,
      trackingCode: trackingCode ?? this.trackingCode,
      routeTitle: routeTitle ?? this.routeTitle,
      destination: destination ?? this.destination,
      recipientName: recipientName ?? this.recipientName,
      driverName: driverName ?? this.driverName,
      vehicleCode: vehicleCode ?? this.vehicleCode,
      supplySummary: supplySummary ?? this.supplySummary,
      currentStage: currentStage ?? this.currentStage,
      estimatedArrival: estimatedArrival ?? this.estimatedArrival,
      events: events ?? this.events,
    );
  }
}
