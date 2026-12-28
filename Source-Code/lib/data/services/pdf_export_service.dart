import 'dart:typed_data';

import 'package:printing/printing.dart';

/// Contract for downloading/printing and sharing generated PDF documents.
abstract interface class PdfExportService {
  Future<bool> downloadPdf({
    required Uint8List bytes,
    required String fileName,
  });

  Future<bool> sharePdf({
    required Uint8List bytes,
    required String fileName,
  });
}

/// Cross-platform implementation backed by the `printing` plugin.
class PrintingPdfExportService implements PdfExportService {
  const PrintingPdfExportService();

  @override
  Future<bool> downloadPdf({
    required Uint8List bytes,
    required String fileName,
  }) async {
    return Printing.layoutPdf(
      name: fileName,
      onLayout: (_) async => bytes,
    );
  }

  @override
  Future<bool> sharePdf({
    required Uint8List bytes,
    required String fileName,
  }) async {
    return Printing.sharePdf(
      bytes: bytes,
      filename: fileName,
    );
  }
}
