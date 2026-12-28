import 'package:dropora/data/models/analytics_report.dart';
import 'package:dropora/data/models/relief_request.dart';
import 'package:dropora/data/repositories/reports_repository.dart';
import 'package:flutter/foundation.dart';

class ReportsViewModel extends ChangeNotifier {
  ReportsViewModel(this._repository);

  final ReportsRepository _repository;

  List<DeliveryHistoryRecord> _records = const <DeliveryHistoryRecord>[];
  bool _isLoading = false;
  DeliveryHistoryStatus? _statusFilter;
  String _searchQuery = '';

  List<DeliveryHistoryRecord> get records => _records;
  bool get isLoading => _isLoading;
  DeliveryHistoryStatus? get statusFilter => _statusFilter;
  String get searchQuery => _searchQuery;

  List<DeliveryHistoryRecord> get filteredRecords {
    final query = _searchQuery.trim().toLowerCase();
    return List<DeliveryHistoryRecord>.unmodifiable(
      _records.where((record) {
        if (_statusFilter != null && record.status != _statusFilter) {
          return false;
        }
        if (query.isEmpty) return true;
        return record.trackingCode.toLowerCase().contains(query) ||
            record.destination.toLowerCase().contains(query) ||
            record.driverName.toLowerCase().contains(query) ||
            record.category.label.toLowerCase().contains(query);
      }),
    );
  }

  AnalyticsSummary get summary => computeSummary(_records);

  AnalyticsSummary computeSummary(List<DeliveryHistoryRecord> source) {
    final total = source.length;
    var completed = 0;
    var delayed = 0;
    var cancelled = 0;
    var totalUnits = 0;
    var durationSum = 0;
    var timedCount = 0;
    final unitsByCategory = <ReliefCategory, int>{};
    final countByCategory = <ReliefCategory, int>{};

    for (final record in source) {
      switch (record.status) {
        case DeliveryHistoryStatus.completed:
          completed++;
        case DeliveryHistoryStatus.delayed:
          delayed++;
        case DeliveryHistoryStatus.cancelled:
          cancelled++;
      }
      totalUnits += record.unitsDelivered;
      if (record.durationMinutes > 0) {
        durationSum += record.durationMinutes;
        timedCount++;
      }
      if (record.unitsDelivered > 0) {
        unitsByCategory[record.category] =
            (unitsByCategory[record.category] ?? 0) + record.unitsDelivered;
        countByCategory[record.category] =
            (countByCategory[record.category] ?? 0) + 1;
      }
    }

    final activeTotal = completed + delayed;
    final onTimeRate = activeTotal == 0 ? 0.0 : completed / activeTotal;
    final avgDuration = timedCount == 0 ? 0 : (durationSum / timedCount).round();

    final breakdowns = unitsByCategory.entries
        .map(
          (entry) => CategoryBreakdown(
            category: entry.key,
            units: entry.value,
            deliveries: countByCategory[entry.key] ?? 0,
            share: totalUnits == 0 ? 0.0 : entry.value / totalUnits,
          ),
        )
        .toList()
      ..sort((a, b) => b.units.compareTo(a.units));

    return AnalyticsSummary(
      totalDeliveries: total,
      completedCount: completed,
      delayedCount: delayed,
      cancelledCount: cancelled,
      totalUnitsDelivered: totalUnits,
      avgDurationMinutes: avgDuration,
      onTimeRate: onTimeRate,
      categoryBreakdowns: List<CategoryBreakdown>.unmodifiable(breakdowns),
    );
  }

  Future<void> loadReports() async {
    _isLoading = true;
    notifyListeners();
    try {
      _records = List<DeliveryHistoryRecord>.unmodifiable(
        await _repository.getHistory(),
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setStatusFilter(DeliveryHistoryStatus? status) {
    if (_statusFilter == status) return;
    _statusFilter = status;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void clearFilters() {
    if (_statusFilter == null && _searchQuery.isEmpty) return;
    _statusFilter = null;
    _searchQuery = '';
    notifyListeners();
  }
}
