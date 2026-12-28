import 'package:material_ui/material_ui.dart';

enum LocationAccessState {
  unknown,
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  granted;

  String get label => switch (this) {
        LocationAccessState.unknown => 'Not checked',
        LocationAccessState.serviceDisabled => 'GPS Off',
        LocationAccessState.permissionDenied => 'Permission Needed',
        LocationAccessState.permissionDeniedForever => 'Blocked',
        LocationAccessState.granted => 'Active',
      };

  String get description => switch (this) {
        LocationAccessState.unknown =>
          'Check GPS availability to center relief maps on your position.',
        LocationAccessState.serviceDisabled =>
          'Device location services (GPS) are turned off.',
        LocationAccessState.permissionDenied =>
          'Location permission has not been granted yet.',
        LocationAccessState.permissionDeniedForever =>
          'Location permission is permanently denied. Enable it in app settings.',
        LocationAccessState.granted =>
          'Location access granted and ready for live GPS fixes.',
      };
}

@immutable
class DeviceLocation {
  const DeviceLocation({
    required this.latitude,
    required this.longitude,
    this.accuracyMeters = 0,
    this.recordedAt,
  });

  final double latitude;
  final double longitude;
  final double accuracyMeters;
  final DateTime? recordedAt;

  String get coordinatesLabel =>
      '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';

  String get accuracyLabel =>
      accuracyMeters > 0 ? '±${accuracyMeters.toStringAsFixed(0)} m' : 'N/A';
}
