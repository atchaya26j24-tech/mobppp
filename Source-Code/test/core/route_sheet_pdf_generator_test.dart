import 'dart:convert';

import 'package:dropora/core/utils/route_optimizer.dart';
import 'package:dropora/core/utils/route_sheet_generator.dart';
import 'package:dropora/core/utils/route_sheet_pdf_generator.dart';
import 'package:dropora/data/models/delivery_route.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('RouteSheetPdfGenerator creates valid non-empty PDF bytes', () async {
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
        address: 'Industrial Estate Rd',
        latitude: 13.0674,
        longitude: 80.2376,
        supplySummary: 'Water crates and rations',
        status: StopStatus.delivered,
      ),
      DeliveryStop(
        id: 's2',
        locationName: 'Ward 4 Community Hall',
        address: 'Central Zone',
        latitude: 13.0827,
        longitude: 80.2707,
        supplySummary: '12 bottled water crates',
        status: StopStatus.pending,
        priority: StopPriority.critical,
      ),
    ];

    final sheet = RouteSheetGenerator.generate(
      meta: meta,
      stops: stops,
      strategy: OptimizationStrategy.smartTwoOpt,
      generatedAt: DateTime(2026, 12, 28, 14, 55),
    );

    final fileName = RouteSheetPdfGenerator.fileNameFor(sheet);
    expect(fileName, 'RS-20261228-ROUTE1.pdf');

    final bytes = await RouteSheetPdfGenerator.buildPdf(sheet);
    expect(bytes.length, greaterThan(500));

    final header = ascii.decode(bytes.sublist(0, 5));
    expect(header, '%PDF-');
  });
}
