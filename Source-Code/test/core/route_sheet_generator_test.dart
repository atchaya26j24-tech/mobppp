import 'package:dropora/core/utils/route_optimizer.dart';
import 'package:dropora/core/utils/route_sheet_generator.dart';
import 'package:dropora/data/models/delivery_route.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RouteSheetGenerator', () {
    const meta = DeliveryRouteMeta(
      id: 'route-1',
      title: 'Central Relief Loop A',
      driverName: 'Karthik Subramanian',
      vehicleCode: 'TN-01-REL-204',
    );

    const stops = [
      DeliveryStop(
        id: 's1',
        locationName: 'Central Depot A',
        address: 'Industrial Estate, Rd 1',
        latitude: 13.0674,
        longitude: 80.2376,
        supplySummary: 'Load "water" crates',
        status: StopStatus.delivered,
      ),
      DeliveryStop(
        id: 's2',
        locationName: 'Ward 4 Hall',
        address: 'Central Zone',
        latitude: 13.0827,
        longitude: 80.2707,
        supplySummary: '12 bottled water crates',
        status: StopStatus.pending,
        priority: StopPriority.critical,
      ),
    ];

    test('generates manifest entries, cumulative distances, and plain text', () {
      final sheet = RouteSheetGenerator.generate(
        meta: meta,
        stops: stops,
        strategy: OptimizationStrategy.smartTwoOpt,
        generatedAt: DateTime(2026, 12, 28, 14, 50),
      );

      expect(sheet.sheetId, 'RS-20261228-ROUTE1');
      expect(sheet.formattedTimestamp, '2026-12-28 14:50');
      expect(sheet.totalStops, 2);
      expect(sheet.deliveredCount, 1);
      expect(sheet.remainingCount, 1);
      expect(sheet.entries.length, 2);
      expect(sheet.entries.first.legLabel, 'Origin');
      expect(sheet.entries.last.legDistanceKm, greaterThan(0));
      expect(
        sheet.entries.last.cumulativeDistanceKm,
        closeTo(sheet.totalDistanceKm, 1e-9),
      );
      expect(sheet.entries.last.bearing, isNotNull);

      final text = sheet.toPlainText();
      expect(text, contains('DROPORA RELIEF DELIVERY ROUTE SHEET'));
      expect(text, contains('RS-20261228-ROUTE1'));
      expect(text, contains('Ward 4 Hall [Pending | Critical]'));
    });

    test('exports RFC-4180 escaped CSV', () {
      final sheet = RouteSheetGenerator.generate(
        meta: meta,
        stops: stops,
        generatedAt: DateTime(2026, 12, 28, 14, 50),
      );

      final csv = sheet.toCsv();
      final lines = csv.split('\n');
      expect(lines.length, 3);
      expect(lines.first, startsWith('Stop,Location,Address,Coordinates'));
      expect(lines[1], contains('"Industrial Estate, Rd 1"'));
      expect(lines[1], contains('"Load ""water"" crates"'));
    });
  });
}
