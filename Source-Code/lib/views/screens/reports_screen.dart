import 'package:dropora/core/theme/app_colors.dart';
import 'package:dropora/core/theme/app_spacing.dart';
import 'package:dropora/data/models/analytics_report.dart';
import 'package:dropora/viewmodels/reports_viewmodel.dart';
import 'package:dropora/views/widgets/empty_state_view.dart';
import 'package:dropora/views/widgets/metric_stat_card.dart';
import 'package:dropora/views/widgets/primary_button.dart';
import 'package:dropora/views/widgets/section_header.dart';
import 'package:dropora/views/widgets/status_badge.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({
    super.key,
    required this.viewModel,
  });

  final ReportsViewModel viewModel;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final TextEditingController _searchController = TextEditingController();

  ReportsViewModel get viewModel => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _searchController.text = viewModel.searchQuery;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _searchController.clear();
    viewModel.clearFilters();
  }

  BadgeTone _statusTone(DeliveryHistoryStatus status) {
    return switch (status) {
      DeliveryHistoryStatus.completed => BadgeTone.success,
      DeliveryHistoryStatus.delayed => BadgeTone.warning,
      DeliveryHistoryStatus.cancelled => BadgeTone.error,
    };
  }

  Future<void> _copyText(
    BuildContext context, {
    required String content,
    required String label,
  }) async {
    await Clipboard.setData(ClipboardData(text: content));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text('Copied $label to clipboard.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final summary = viewModel.summary;
        final filtered = viewModel.filteredRecords;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Reports & Analytics'),
            actions: [
              IconButton(
                tooltip: 'Copy report',
                icon: const Icon(Icons.copy_outlined),
                onPressed: () => _copyText(
                  context,
                  content: summary.toPlainText(filtered),
                  label: 'report summary',
                ),
              ),
            ],
          ),
          body: viewModel.isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    AppSpacing.xxl,
                  ),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: MetricStatCard(
                            label: 'Deliveries',
                            value: '${summary.totalDeliveries}',
                            icon: Icons.local_shipping_outlined,
                            accentColor: scheme.primary,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: MetricStatCard(
                            label: 'On-time',
                            value: '${summary.onTimePercent}%',
                            icon: Icons.verified_outlined,
                            accentColor: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: MetricStatCard(
                            label: 'Units delivered',
                            value: '${summary.totalUnitsDelivered}',
                            icon: Icons.inventory_2_outlined,
                            accentColor: AppColors.secondary,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: MetricStatCard(
                            label: 'Avg duration',
                            value: '${summary.avgDurationMinutes}m',
                            icon: Icons.schedule_outlined,
                            accentColor: AppColors.warning,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: PrimaryButton(
                            label: 'Copy Summary',
                            icon: Icons.description_outlined,
                            onPressed: () => _copyText(
                              context,
                              content: summary.toPlainText(filtered),
                              label: 'report summary',
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: PrimaryButton(
                            label: 'Copy CSV',
                            icon: Icons.table_chart_outlined,
                            variant: ButtonVariant.outlined,
                            onPressed: () => _copyText(
                              context,
                              content: summary.toCsv(filtered),
                              label: 'history CSV',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    const SectionHeader(
                      title: 'Units by category',
                      subtitle: 'Distribution across completed & delayed drops',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: summary.categoryBreakdowns.isEmpty
                            ? Text(
                                'No delivered units recorded yet.',
                                style: theme.textTheme.bodyMedium,
                              )
                            : Column(
                                children: summary.categoryBreakdowns
                                    .map(
                                      (item) => Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: AppSpacing.md,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Icon(
                                                  item.category.icon,
                                                  size: 18,
                                                  color: scheme.primary,
                                                ),
                                                const SizedBox(
                                                  width: AppSpacing.sm,
                                                ),
                                                Expanded(
                                                  child: Text(
                                                    item.category.label,
                                                    style: theme
                                                        .textTheme.labelLarge,
                                                  ),
                                                ),
                                                Text(
                                                  '${item.units} units (${(item.share * 100).round()}%)',
                                                  style: theme
                                                      .textTheme.bodyMedium,
                                                ),
                                              ],
                                            ),
                                            const SizedBox(
                                              height: AppSpacing.xs,
                                            ),
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                AppRadius.pill,
                                              ),
                                              child: LinearProgressIndicator(
                                                minHeight: 8,
                                                value: item.share,
                                                backgroundColor:
                                                    scheme.surfaceContainer,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    const SectionHeader(
                      title: 'Delivery history',
                      subtitle: 'Filter past relief dispatches and outcomes',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: _searchController,
                      onChanged: viewModel.setSearchQuery,
                      decoration: const InputDecoration(
                        hintText: 'Search by code, destination, or driver...',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        ChoiceChip(
                          label: const Text('All'),
                          selected: viewModel.statusFilter == null,
                          onSelected: (_) => viewModel.setStatusFilter(null),
                        ),
                        ...DeliveryHistoryStatus.values.map((status) {
                          return ChoiceChip(
                            label: Text(status.label),
                            selected: viewModel.statusFilter == status,
                            onSelected: (_) =>
                                viewModel.setStatusFilter(status),
                          );
                        }),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (filtered.isEmpty)
                      EmptyStateView(
                        icon: Icons.bar_chart_outlined,
                        title: 'No history records found',
                        description:
                            'Try clearing your search or status filter.',
                        actionLabel: 'Clear filters',
                        onActionPressed: _clearFilters,
                      )
                    else
                      ...filtered.map(
                        (record) => Padding(
                          padding:
                              const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${record.trackingCode} • ${record.destination}',
                                          style: theme.textTheme.titleMedium,
                                        ),
                                      ),
                                      StatusBadge(
                                        label: record.status.label,
                                        tone: _statusTone(record.status),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    'Driver: ${record.driverName} • ${record.formattedDate}',
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Wrap(
                                    spacing: AppSpacing.sm,
                                    runSpacing: AppSpacing.xs,
                                    children: [
                                      StatusBadge(
                                        label: record.category.label,
                                        tone: BadgeTone.neutral,
                                      ),
                                      StatusBadge(
                                        label: '${record.unitsDelivered} units',
                                        tone: BadgeTone.info,
                                      ),
                                      if (record.durationMinutes > 0)
                                        StatusBadge(
                                          label:
                                              '${record.durationMinutes} min',
                                          tone: BadgeTone.neutral,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
        );
      },
    );
  }
}
