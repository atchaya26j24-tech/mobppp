import 'package:dropora/data/models/analytics_report.dart';
import 'package:dropora/data/services/reports_service.dart';

abstract interface class ReportsRepository {
  Future<List<DeliveryHistoryRecord>> getHistory();
}

class LocalReportsRepository implements ReportsRepository {
  const LocalReportsRepository(this._service);

  final ReportsService _service;

  @override
  Future<List<DeliveryHistoryRecord>> getHistory() => _service.fetchHistory();
}
