import 'package:dropora/data/models/analytics_report.dart';
import 'package:dropora/data/models/relief_request.dart';

abstract interface class ReportsService {
  Future<List<DeliveryHistoryRecord>> fetchHistory();
}

class LocalReportsService implements ReportsService {
  const LocalReportsService();

  static final List<DeliveryHistoryRecord> _records = [
    DeliveryHistoryRecord(
      id: 'hist-1',
      trackingCode: 'DRP-2039',
      destination: 'North Shelter Annex',
      driverName: 'Meera Krishnan',
      category: ReliefCategory.food,
      unitsDelivered: 60,
      durationMinutes: 38,
      status: DeliveryHistoryStatus.completed,
      recordedAt: DateTime(2026, 12, 28, 11, 22),
    ),
    DeliveryHistoryRecord(
      id: 'hist-2',
      trackingCode: 'DRP-2038',
      destination: 'Ward 4 Community Hall',
      driverName: 'Karthik Subramanian',
      category: ReliefCategory.water,
      unitsDelivered: 40,
      durationMinutes: 44,
      status: DeliveryHistoryStatus.completed,
      recordedAt: DateTime(2026, 12, 28, 9, 45),
    ),
    DeliveryHistoryRecord(
      id: 'hist-3',
      trackingCode: 'DRP-2037',
      destination: 'East River Relief Camp',
      driverName: 'Ananya Rao',
      category: ReliefCategory.medical,
      unitsDelivered: 18,
      durationMinutes: 62,
      status: DeliveryHistoryStatus.delayed,
      recordedAt: DateTime(2026, 12, 27, 17, 15),
    ),
    DeliveryHistoryRecord(
      id: 'hist-4',
      trackingCode: 'DRP-2036',
      destination: 'South Harbor Shelter',
      driverName: 'Vikram Dev',
      category: ReliefCategory.shelter,
      unitsDelivered: 25,
      durationMinutes: 51,
      status: DeliveryHistoryStatus.completed,
      recordedAt: DateTime(2026, 12, 27, 14, 10),
    ),
    DeliveryHistoryRecord(
      id: 'hist-5',
      trackingCode: 'DRP-2035',
      destination: 'Central Depot A',
      driverName: 'Karthik Subramanian',
      category: ReliefCategory.water,
      unitsDelivered: 32,
      durationMinutes: 29,
      status: DeliveryHistoryStatus.completed,
      recordedAt: DateTime(2026, 12, 26, 16, 40),
    ),
    DeliveryHistoryRecord(
      id: 'hist-6',
      trackingCode: 'DRP-2034',
      destination: 'West Bridge Checkpoint',
      driverName: 'Vikram Dev',
      category: ReliefCategory.clothing,
      unitsDelivered: 0,
      durationMinutes: 0,
      status: DeliveryHistoryStatus.cancelled,
      recordedAt: DateTime(2026, 12, 26, 11, 5),
    ),
  ];

  @override
  Future<List<DeliveryHistoryRecord>> fetchHistory() async =>
      List<DeliveryHistoryRecord>.unmodifiable(_records);
}
