import 'package:material_ui/material_ui.dart';

enum ReliefSiteType {
  request,
  depot,
  shelter,
  team;

  String get label => switch (this) {
        ReliefSiteType.request => 'Requests',
        ReliefSiteType.depot => 'Depots',
        ReliefSiteType.shelter => 'Shelters',
        ReliefSiteType.team => 'Teams',
      };

  String get singularLabel => switch (this) {
        ReliefSiteType.request => 'Relief Request',
        ReliefSiteType.depot => 'Supply Depot',
        ReliefSiteType.shelter => 'Shelter',
        ReliefSiteType.team => 'Volunteer Hub',
      };

  IconData get icon => switch (this) {
        ReliefSiteType.request => Icons.warning_amber_outlined,
        ReliefSiteType.depot => Icons.inventory_2_outlined,
        ReliefSiteType.shelter => Icons.home_work_outlined,
        ReliefSiteType.team => Icons.groups_outlined,
      };
}

@immutable
class ReliefLocation {
  const ReliefLocation({
    required this.id,
    required this.name,
    required this.type,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.summary,
    this.statusLabel = 'Active',
  });

  final String id;
  final String name;
  final ReliefSiteType type;
  final double latitude;
  final double longitude;
  final String address;
  final String summary;
  final String statusLabel;

  String get coordinatesLabel =>
      '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';
}
