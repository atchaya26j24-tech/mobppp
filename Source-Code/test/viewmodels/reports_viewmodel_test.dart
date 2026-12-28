import 'package:dropora/data/models/analytics_report.dart';
import 'package:dropora/data/models/relief_request.dart';
import 'package:dropora/data/repositories/reports_repository.dart';
import 'package:dropora/data/services/reports_service.dart';
import 'package:dropora/viewmodels/reports_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ReportsViewModel', () {
    late ReportsViewModel viewModel;

    setUp(() {
      viewModel = ReportsViewModel(
        const LocalReportsRepository(LocalReportsService()),
      );
    });

    test('loads history and computes accurate analytics metrics', () async {
      await viewModel.loadReports();

      final summary = viewModel.summary;
      expect(summary.totalDeliveries, 6);
      expect(summary.completedCount, 4);
      expect(summary.delayedCount, 1);
      expect(summary.cancelledCount, 1);
      expect(summary.totalUnitsDelivered, 175);
      expect(summary.onTimePercent, 80);
      expect(summary.avgDurationMinutes, 45);
      expect(summary.categoryBreakdowns.first.category, ReliefCategory.water);
      expect(summary.categoryBreakdowns.first.units, 72);
    });

    test('filters history and exports plain text and CSV', () async {
      await viewModel.loadReports();

      viewModel.setStatusFilter(DeliveryHistoryStatus.delayed);
      expect(viewModel.filteredRecords.length, 1);
      expect(viewModel.filteredRecords.first.trackingCode, 'DRP-2037');

      viewModel.clearFilters();
      viewModel.setSearchQuery('North Shelter');
      expect(viewModel.filteredRecords.length, 1);
      expect(viewModel.filteredRecords.first.trackingCode, 'DRP-2039');

      final summary = viewModel.summary;
      final text = summary.toPlainText(viewModel.filteredRecords);
      expect(text, contains('DROPORA REPORTS & ANALYTICS SUMMARY'));
      expect(text, contains('DRP-2039'));

      final csv = summary.toCsv(viewModel.filteredRecords);
      final lines = csv.split('\n');
      expect(lines.length, 2);
      expect(
        lines.first,
        'TrackingCode,Date,Destination,Driver,Category,Units,DurationMinutes,Status',
      );
      expect(lines[1], contains('DRP-2039'));
    });
  });
}
