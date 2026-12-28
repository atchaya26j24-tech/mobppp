import 'package:dropora/core/utils/geo_distance.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class RouteSheetEntry {
  const RouteSheetEntry({
    required this.stopNumber,
    required this.locationName,
    required this.address,
    required this.coordinatesLabel,
    required this.supplySummary,
    required this.statusLabel,
    required this.priorityLabel,
    required this.legDistanceKm,
    required this.cumulativeDistanceKm,
    this.bearing,
  });

  final int stopNumber;
  final String locationName;
  final String address;
  final String coordinatesLabel;
  final String supplySummary;
  final String statusLabel;
  final String priorityLabel;
  final double legDistanceKm;
  final double cumulativeDistanceKm;
  final String? bearing;

  String get legLabel {
    if (stopNumber == 1) return 'Origin';
    final dist = GeoDistance.formatDistance(legDistanceKm);
    return bearing != null ? '+$dist ($bearing)' : '+$dist';
  }

  String get cumulativeLabel => GeoDistance.formatDistance(cumulativeDistanceKm);
}

@immutable
class DeliveryRouteSheet {
  const DeliveryRouteSheet({
    required this.sheetId,
    required this.generatedAt,
    required this.routeTitle,
    required this.driverName,
    required this.vehicleCode,
    required this.strategyLabel,
    required this.totalStops,
    required this.deliveredCount,
    required this.remainingCount,
    required this.totalDistanceKm,
    required this.estimatedMinutes,
    required this.entries,
  });

  final String sheetId;
  final DateTime generatedAt;
  final String routeTitle;
  final String driverName;
  final String vehicleCode;
  final String strategyLabel;
  final int totalStops;
  final int deliveredCount;
  final int remainingCount;
  final double totalDistanceKm;
  final int estimatedMinutes;
  final List<RouteSheetEntry> entries;

  String get totalDistanceLabel => GeoDistance.formatDistance(totalDistanceKm);

  String get formattedTimestamp {
    final y = generatedAt.year.toString().padLeft(4, '0');
    final m = generatedAt.month.toString().padLeft(2, '0');
    final d = generatedAt.day.toString().padLeft(2, '0');
    final hh = generatedAt.hour.toString().padLeft(2, '0');
    final mm = generatedAt.minute.toString().padLeft(2, '0');
    return '$y-$m-$d $hh:$mm';
  }

  /// Generates a clean plain-text manifest suitable for sharing or printing.
  String toPlainText() {
    final buffer = StringBuffer()
      ..writeln('DROPORA RELIEF DELIVERY ROUTE SHEET')
      ..writeln('==================================')
      ..writeln('Sheet ID : $sheetId')
      ..writeln('Generated: $formattedTimestamp')
      ..writeln('Route    : $routeTitle')
      ..writeln('Driver   : $driverName')
      ..writeln('Vehicle  : $vehicleCode')
      ..writeln('Strategy : $strategyLabel')
      ..writeln(
        'Summary  : $totalStops stops ($deliveredCount delivered, $remainingCount remaining)',
      )
      ..writeln('Distance : $totalDistanceLabel | ETA: $estimatedMinutes min')
      ..writeln()
      ..writeln('STOPS');

    for (final entry in entries) {
      buffer
        ..writeln(
          '${entry.stopNumber}. ${entry.locationName} [${entry.statusLabel} | ${entry.priorityLabel}]',
        )
        ..writeln('   Address : ${entry.address}')
        ..writeln('   Coords  : ${entry.coordinatesLabel}')
        ..writeln(
          '   Leg     : ${entry.legLabel} | Cumulative: ${entry.cumulativeLabel}',
        )
        ..writeln('   Supplies: ${entry.supplySummary}')
        ..writeln();
    }

    return buffer.toString().trimRight();
  }

  /// Generates an RFC-4180 CSV export of all delivery stops.
  String toCsv() {
    final buffer = StringBuffer()
      ..writeln(
        'Stop,Location,Address,Coordinates,Status,Priority,LegDistanceKm,CumulativeDistanceKm,Bearing,Supplies',
      );

    for (final entry in entries) {
      buffer.writeln(
        [
          entry.stopNumber.toString(),
          _csvField(entry.locationName),
          _csvField(entry.address),
          _csvField(entry.coordinatesLabel),
          _csvField(entry.statusLabel),
          _csvField(entry.priorityLabel),
          entry.legDistanceKm.toStringAsFixed(2),
          entry.cumulativeDistanceKm.toStringAsFixed(2),
          _csvField(entry.bearing ?? ''),
          _csvField(entry.supplySummary),
        ].join(','),
      );
    }

    return buffer.toString().trimRight();
  }

  static String _csvField(String value) {
    final escaped = value.replaceAll('"', '""');
    if (escaped.contains(',') ||
        escaped.contains('"') ||
        escaped.contains('\n')) {
      return '"$escaped"';
    }
    return escaped;
  }
}
