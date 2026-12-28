import 'package:dropora/core/theme/app_colors.dart';
import 'package:dropora/core/theme/app_spacing.dart';
import 'package:dropora/core/utils/route_sheet_pdf_generator.dart';
import 'package:dropora/data/models/route_sheet.dart';
import 'package:dropora/data/services/pdf_export_service.dart';
import 'package:dropora/viewmodels/route_planning_viewmodel.dart';
import 'package:dropora/views/widgets/metric_stat_card.dart';
import 'package:dropora/views/widgets/primary_button.dart';
import 'package:dropora/views/widgets/section_header.dart';
import 'package:dropora/views/widgets/status_badge.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

enum RouteSheetFormat { plainText, csv }

class RouteSheetScreen extends StatefulWidget {
  const RouteSheetScreen({
    super.key,
    required this.viewModel,
    this.pdfExportService = const PrintingPdfExportService(),
  });

  final RoutePlanningViewModel viewModel;
  final PdfExportService pdfExportService;

  @override
  State<RouteSheetScreen> createState() => _RouteSheetScreenState();
}

class _RouteSheetScreenState extends State<RouteSheetScreen> {
  RouteSheetFormat _format = RouteSheetFormat.plainText;
  bool _isExportingPdf = false;
  bool _isSharingPdf = false;

  String _exportPayload(DeliveryRouteSheet sheet) {
    return switch (_format) {
      RouteSheetFormat.plainText => sheet.toPlainText(),
      RouteSheetFormat.csv => sheet.toCsv(),
    };
  }

  Future<void> _copyExport(DeliveryRouteSheet sheet) async {
    final payload = _exportPayload(sheet);
    await Clipboard.setData(ClipboardData(text: payload));
    if (!mounted) return;
    final label = _format == RouteSheetFormat.csv ? 'CSV' : 'route sheet';
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text('Copied $label to clipboard.')),
      );
  }

  Future<void> _downloadPdf(DeliveryRouteSheet sheet) async {
    if (_isExportingPdf || _isSharingPdf) return;
    setState(() => _isExportingPdf = true);
    try {
      final bytes = await RouteSheetPdfGenerator.buildPdf(sheet);
      final fileName = RouteSheetPdfGenerator.fileNameFor(sheet);
      final ok = await widget.pdfExportService.downloadPdf(
        bytes: bytes,
        fileName: fileName,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              ok ? 'PDF ready: $fileName' : 'PDF download was cancelled.',
            ),
          ),
        );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to generate PDF: $error')),
      );
    } finally {
      if (mounted) setState(() => _isExportingPdf = false);
    }
  }

  Future<void> _sharePdf(DeliveryRouteSheet sheet) async {
    if (_isExportingPdf || _isSharingPdf) return;
    setState(() => _isSharingPdf = true);
    try {
      final bytes = await RouteSheetPdfGenerator.buildPdf(sheet);
      final fileName = RouteSheetPdfGenerator.fileNameFor(sheet);
      final ok = await widget.pdfExportService.sharePdf(
        bytes: bytes,
        fileName: fileName,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              ok ? 'Shared $fileName' : 'PDF share was cancelled.',
            ),
          ),
        );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to share PDF: $error')),
      );
    } finally {
      if (mounted) setState(() => _isSharingPdf = false);
    }
  }

  BadgeTone _statusTone(String statusLabel) {
    return switch (statusLabel) {
      'Delivered' => BadgeTone.success,
      'En route' => BadgeTone.info,
      'Pending' => BadgeTone.warning,
      _ => BadgeTone.neutral,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final sheet = widget.viewModel.buildRouteSheet();
        final exportText = _exportPayload(sheet);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Delivery Route Sheet'),
            actions: [
              IconButton(
                tooltip: 'Share PDF',
                icon: const Icon(Icons.share_outlined),
                onPressed: _isSharingPdf || _isExportingPdf
                    ? null
                    : () => _sharePdf(sheet),
              ),
              IconButton(
                tooltip: 'Copy export',
                icon: const Icon(Icons.copy_outlined),
                onPressed: () => _copyExport(sheet),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.xxl,
            ),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  sheet.routeTitle,
                                  style: theme.textTheme.titleLarge,
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  '${sheet.sheetId} • ${sheet.formattedTimestamp}',
                                  style: theme.textTheme.labelSmall,
                                ),
                              ],
                            ),
                          ),
                          StatusBadge(
                            label: sheet.strategyLabel,
                            tone: BadgeTone.info,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Driver: ${sheet.driverName}',
                        style: theme.textTheme.bodyMedium,
                      ),
                      Text(
                        'Vehicle: ${sheet.vehicleCode}',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: MetricStatCard(
                      label: 'Stops',
                      value: '${sheet.totalStops}',
                      icon: Icons.format_list_numbered,
                      accentColor: scheme.primary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: MetricStatCard(
                      label: 'Distance',
                      value: sheet.totalDistanceLabel,
                      icon: Icons.route_outlined,
                      accentColor: AppColors.warning,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: MetricStatCard(
                      label: 'ETA',
                      value: '${sheet.estimatedMinutes}m',
                      icon: Icons.schedule_outlined,
                      accentColor: AppColors.success,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: PrimaryButton(
                      label: 'Download PDF',
                      icon: Icons.picture_as_pdf_outlined,
                      isLoading: _isExportingPdf,
                      onPressed: _isSharingPdf
                          ? null
                          : () => _downloadPdf(sheet),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: PrimaryButton(
                      label: 'Share PDF',
                      icon: Icons.share_outlined,
                      variant: ButtonVariant.outlined,
                      isLoading: _isSharingPdf,
                      onPressed: _isExportingPdf
                          ? null
                          : () => _sharePdf(sheet),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              SectionHeader(
                title: 'Manifest stops',
                subtitle:
                    '${sheet.deliveredCount} delivered • ${sheet.remainingCount} remaining',
              ),
              const SizedBox(height: AppSpacing.md),
              ...sheet.entries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 14,
                                backgroundColor: scheme.primaryContainer,
                                foregroundColor: scheme.onPrimaryContainer,
                                child: Text(
                                  '${entry.stopNumber}',
                                  style: theme.textTheme.labelSmall,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  entry.locationName,
                                  style: theme.textTheme.titleMedium,
                                ),
                              ),
                              StatusBadge(
                                label: entry.statusLabel,
                                tone: _statusTone(entry.statusLabel),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(entry.address, style: theme.textTheme.bodyMedium),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            entry.supplySummary,
                            style: theme.textTheme.bodyLarge,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.xs,
                            children: [
                              StatusBadge(
                                label: entry.legLabel,
                                tone: BadgeTone.info,
                              ),
                              StatusBadge(
                                label: 'Total ${entry.cumulativeLabel}',
                                tone: BadgeTone.neutral,
                              ),
                              StatusBadge(
                                label: entry.priorityLabel,
                                tone: entry.priorityLabel == 'Critical'
                                    ? BadgeTone.error
                                    : entry.priorityLabel == 'High'
                                        ? BadgeTone.warning
                                        : BadgeTone.neutral,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              const SectionHeader(
                title: 'Export preview',
                subtitle: 'Copy as printable text or spreadsheet CSV',
              ),
              const SizedBox(height: AppSpacing.md),
              SegmentedButton<RouteSheetFormat>(
                segments: const [
                  ButtonSegment(
                    value: RouteSheetFormat.plainText,
                    icon: Icon(Icons.description_outlined, size: 18),
                    label: Text('Plain Text'),
                  ),
                  ButtonSegment(
                    value: RouteSheetFormat.csv,
                    icon: Icon(Icons.table_chart_outlined, size: 18),
                    label: Text('CSV'),
                  ),
                ],
                selected: {_format},
                onSelectionChanged: (selection) {
                  setState(() => _format = selection.first);
                },
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SelectableText(
                      exportText,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(
                label: _format == RouteSheetFormat.csv
                    ? 'Copy CSV'
                    : 'Copy Route Sheet',
                icon: Icons.copy_outlined,
                fullWidth: true,
                onPressed: () => _copyExport(sheet),
              ),
            ],
          ),
        );
      },
    );
  }
}
