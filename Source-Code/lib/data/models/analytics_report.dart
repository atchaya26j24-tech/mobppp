import 'package:dropora/data/models/relief_request.dart';
import 'package:material_ui/material_ui.dart';

enum DeliveryHistoryStatus {
  completed,
  delayed,
  cancelled;

  String get label => switch (this) {
        DeliveryHistoryStatus.completed => 'Completed',
        DeliveryHistoryStatus.delayed => 'Delayed',
        DeliveryHistoryStatus.cancelled => 'Cancelled',
      };
}

@immutable
class DeliveryHistoryRecord {
  const DeliveryHistoryRecord({
    required this.id,
    required this.trackingCode,
    required this.destination,
    required this.driverName,
    required this.category,
    required this.unitsDelivered,
    required this.durationMinutes,
    required this.status,
    required this.recordedAt,
  });

  final String id;
  final String trackingCode;
  final String destination;
  final String driverName;
  final ReliefCategory category;
  final int unitsDelivered;
  final int durationMinutes;
  final DeliveryHistoryStatus status;
  final DateTime recordedAt;

  String get formattedDate {
    final y = recordedAt.year.toString().padLeft(4, '0');
    final m = recordedAt.month.toString().padLeft(2, '0');
    final d = recordedAt.day.toString().padLeft(2, '0');
    final hh = recordedAt.hour.toString().padLeft(2, '0');
    final mm = recordedAt.minute.toString().padLeft(2, '0');
    return '$y-$m-$d $hh:$mm';
  }
}

@immutable
class CategoryBreakdown {
  const CategoryBreakdown({
    required this.category,
    required this.units,
    required this.deliveries,
    required this.share,
  });

  final ReliefCategory category;
  final int units;
  final int deliveries;
  final double share;
}

@immutable
class AnalyticsSummary {
  const AnalyticsSummary({
    required this.totalDeliveries,
    required this.completedCount,
    required this.delayedCount,
    required this.cancelledCount,
    required this.totalUnitsDelivered,
    required this.avgDurationMinutes,
    required this.onTimeRate,
    required this.categoryBreakdowns,
  });

  final int totalDeliveries;
  final int completedCount;
  final int delayedCount;
  final int cancelledCount;
  final int totalUnitsDelivered;
  final int avgDurationMinutes;
  final double onTimeRate;
  final List<CategoryBreakdown> categoryBreakdowns;

  int get onTimePercent => (onTimeRate * 100).round();

  String toPlainText(List<DeliveryHistoryRecord> records) {
    final buffer = StringBuffer()
      ..writeln('DROPORA REPORTS & ANALYTICS SUMMARY')
      ..writeln('===================================')
      ..writeln('Total Deliveries : $totalDeliveries')
      ..writeln('Completed        : $completedCount')
      ..writeln('Delayed          : $delayedCount')
      ..writeln('Cancelled        : $cancelledCount')
      ..writeln('On-Time Rate     : $onTimePercent%')
      ..writeln('Units Delivered  : $totalUnitsDelivered')
      ..writeln('Avg Duration     : $avgDurationMinutes min')
      ..writeln()
      ..writeln('DELIVERY HISTORY');

    for (final record in records) {
      buffer.writeln(
        '- ${record.trackingCode} | ${record.formattedDate} | ${record.destination} | '
        '${record.category.label} (${record.unitsDelivered} units) | ${record.status.label}',
      );
    }

    return buffer.toString().trimRight();
  }

  String toCsv(List<DeliveryHistoryRecord> records) {
    final buffer = StringBuffer()
      ..writeln(
        'TrackingCode,Date,Destination,Driver,Category,Units,DurationMinutes,Status',
      );
    for (final record in records) {
      buffer.writeln(
        [
          _escape(record.trackingCode),
          _escape(record.formattedDate),
          _escape(record.destination),
          _escape(record.driverName),
          _escape(record.category.label),
          record.unitsDelivered.toString(),
          record.durationMinutes.toString(),
          _escape(record.status.label),
        ].join(','),
      );
    }
    return buffer.toString().trimRight();
  }

  static String _escape(String value) {
    final escaped = value.replaceAll('"', '""');
    if (escaped.contains(',') ||
        escaped.contains('"') ||
        escaped.contains('\n')) {
      return '"$escaped"';
    }
    return escaped;
  }
}
