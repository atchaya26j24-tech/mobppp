import 'dart:typed_data';

import 'package:dropora/data/models/route_sheet.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Generates printable A4 PDF bytes for a [DeliveryRouteSheet].
class RouteSheetPdfGenerator {
  RouteSheetPdfGenerator._();

  static String fileNameFor(DeliveryRouteSheet sheet) {
    final safeId = sheet.sheetId.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    return '$safeId.pdf';
  }

  static Future<Uint8List> buildPdf(DeliveryRouteSheet sheet) async {
    final document = pw.Document(
      title: 'Dropora Route Sheet ${sheet.sheetId}',
      author: 'Dropora',
      subject: sheet.routeTitle,
    );

    const primaryColor = PdfColor.fromInt(0xFF3154D6);
    const mutedColor = PdfColor.fromInt(0xFF4B5563);
    const borderColor = PdfColor.fromInt(0xFFD5DCE8);
    const headerBg = PdfColor.fromInt(0xFFECEFF6);

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        header: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'DROPORA RELIEF DELIVERY ROUTE SHEET',
                      style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      sheet.routeTitle,
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: pw.BoxDecoration(
                    color: headerBg,
                    borderRadius: pw.BorderRadius.circular(4),
                  ),
                  child: pw.Text(
                    sheet.sheetId,
                    style: pw.TextStyle(
                      fontSize: 9,
                      fontWeight: pw.FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 8),
            pw.Divider(color: borderColor, thickness: 1),
            pw.SizedBox(height: 8),
          ],
        ),
        footer: (context) => pw.Container(
          alignment: pw.Alignment.centerRight,
          margin: const pw.EdgeInsets.only(top: 12),
          child: pw.Text(
            'Generated ${sheet.formattedTimestamp}  |  Page ${context.pageNumber} of ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 8, color: mutedColor),
          ),
        ),
        build: (context) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: borderColor),
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  children: [
                    pw.Expanded(
                      child: _metaItem('Driver', sheet.driverName),
                    ),
                    pw.Expanded(
                      child: _metaItem('Vehicle', sheet.vehicleCode),
                    ),
                    pw.Expanded(
                      child: _metaItem('Strategy', sheet.strategyLabel),
                    ),
                  ],
                ),
                pw.SizedBox(height: 8),
                pw.Row(
                  children: [
                    pw.Expanded(
                      child: _metaItem(
                        'Stops',
                        '${sheet.totalStops} (${sheet.deliveredCount} done, ${sheet.remainingCount} left)',
                      ),
                    ),
                    pw.Expanded(
                      child: _metaItem('Total Distance', sheet.totalDistanceLabel),
                    ),
                    pw.Expanded(
                      child: _metaItem(
                        'Estimated Time',
                        '${sheet.estimatedMinutes} min',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),
          pw.Text(
            'Delivery Stops Manifest',
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            headers: const [
              '#',
              'Location',
              'Status',
              'Priority',
              'Leg',
              'Total',
              'Supplies',
            ],
            data: sheet.entries
                .map(
                  (entry) => [
                    entry.stopNumber.toString(),
                    '${entry.locationName}\n${entry.address}',
                    entry.statusLabel,
                    entry.priorityLabel,
                    entry.legLabel,
                    entry.cumulativeLabel,
                    entry.supplySummary,
                  ],
                )
                .toList(),
            headerStyle: pw.TextStyle(
              fontSize: 8.5,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
            headerDecoration: const pw.BoxDecoration(color: primaryColor),
            cellStyle: const pw.TextStyle(fontSize: 8),
            cellAlignment: pw.Alignment.centerLeft,
            cellPadding: const pw.EdgeInsets.all(5),
            border: pw.TableBorder.all(color: borderColor, width: 0.5),
            columnWidths: const {
              0: pw.FixedColumnWidth(20),
              1: pw.FlexColumnWidth(2.2),
              2: pw.FixedColumnWidth(52),
              3: pw.FixedColumnWidth(46),
              4: pw.FixedColumnWidth(58),
              5: pw.FixedColumnWidth(44),
              6: pw.FlexColumnWidth(2.0),
            },
          ),
          pw.SizedBox(height: 14),
          pw.Text(
            'Driver signature: ____________________________    Date: ______________',
            style: const pw.TextStyle(fontSize: 9, color: mutedColor),
          ),
        ],
      ),
    );

    return document.save();
  }

  static pw.Widget _metaItem(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          label.toUpperCase(),
          style: pw.TextStyle(
            fontSize: 7,
            fontWeight: pw.FontWeight.bold,
            color: const PdfColor.fromInt(0xFF4B5563),
          ),
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: 9.5,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
