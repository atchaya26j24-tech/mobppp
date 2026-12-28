import 'package:dropora/core/theme/app_colors.dart';
import 'package:dropora/core/theme/app_spacing.dart';
import 'package:dropora/data/models/sync_record.dart';
import 'package:dropora/data/models/user_role.dart';
import 'package:dropora/viewmodels/auth_viewmodel.dart';
import 'package:dropora/viewmodels/offline_sync_viewmodel.dart';
import 'package:dropora/views/widgets/empty_state_view.dart';
import 'package:dropora/views/widgets/metric_stat_card.dart';
import 'package:dropora/views/widgets/primary_button.dart';
import 'package:dropora/views/widgets/section_header.dart';
import 'package:dropora/views/widgets/status_badge.dart';
import 'package:material_ui/material_ui.dart';

class OfflineSyncScreen extends StatelessWidget {
  const OfflineSyncScreen({
    super.key,
    required this.viewModel,
    this.authViewModel,
  });

  final OfflineSyncViewModel viewModel;
  final AuthViewModel? authViewModel;

  BadgeTone _statusTone(SyncItemStatus status) {
    return switch (status) {
      SyncItemStatus.synced => BadgeTone.success,
      SyncItemStatus.pending => BadgeTone.warning,
      SyncItemStatus.syncing => BadgeTone.info,
      SyncItemStatus.failed => BadgeTone.error,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final listenable = Listenable.merge([viewModel, ?authViewModel]);

    return ListenableBuilder(
      listenable: listenable,
      builder: (context, _) {
        final role = authViewModel?.currentRole ?? UserRole.member;
        final canEdit = role.canCreateItems;
        final canDelete = role.canDeleteItems;
        final filtered = viewModel.filteredItems;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Offline Storage & Sync'),
            actions: [
              if (canEdit)
                IconButton(
                  tooltip: 'Sync now',
                  icon: const Icon(Icons.sync),
                  onPressed: viewModel.isSyncing ? null : viewModel.syncNow,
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
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(AppSpacing.sm),
                                  decoration: BoxDecoration(
                                    color: viewModel.isOnline
                                        ? AppColors.successSoft
                                        : AppColors.warningSoft,
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.md),
                                  ),
                                  child: Icon(
                                    viewModel.isOnline
                                        ? Icons.cloud_done_outlined
                                        : Icons.cloud_off_outlined,
                                    color: viewModel.isOnline
                                        ? AppColors.success
                                        : AppColors.warning,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        viewModel.isOnline
                                            ? 'Online & ready'
                                            : 'Working offline',
                                        style: theme.textTheme.titleMedium,
                                      ),
                                      Text(
                                        'Last synced: ${viewModel.lastSyncedLabel}',
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                                Switch(
                                  value: viewModel.isOnline,
                                  onChanged: viewModel.setOnline,
                                ),
                              ],
                            ),
                            if (viewModel.statusMessage != null) ...[
                              const SizedBox(height: AppSpacing.md),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(AppSpacing.sm),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? const Color(0xFF1E293B)
                                      : scheme.surfaceContainer,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.sm),
                                ),
                                child: Text(
                                  viewModel.statusMessage!,
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ),
                            ],
                            if (canEdit) ...[
                              const SizedBox(height: AppSpacing.md),
                              PrimaryButton(
                                label: 'Sync Now',
                                icon: Icons.sync,
                                fullWidth: true,
                                isLoading: viewModel.isSyncing,
                                onPressed: viewModel.syncNow,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: MetricStatCard(
                            label: 'Pending',
                            value: '${viewModel.pendingCount}',
                            icon: Icons.schedule_outlined,
                            accentColor: AppColors.warning,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: MetricStatCard(
                            label: 'Synced',
                            value: '${viewModel.syncedCount}',
                            icon: Icons.cloud_done_outlined,
                            accentColor: AppColors.success,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: MetricStatCard(
                            label: 'Failed',
                            value: '${viewModel.failedCount}',
                            icon: Icons.error_outline,
                            accentColor: AppColors.error,
                          ),
                        ),
                      ],
                    ),
                    if (canEdit) ...[
                      const SizedBox(height: AppSpacing.lg),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => viewModel.enqueueChange(
                              entityType: 'ReliefRequest',
                              entityId: 'rel-local-${viewModel.totalCount + 1}',
                              operation: SyncOperationType.create,
                              summary:
                                  'Offline supply update queued at local cache',
                            ),
                            icon: const Icon(Icons.add_circle_outline, size: 18),
                            label: const Text('Queue Change'),
                          ),
                          if (viewModel.failedCount > 0)
                            OutlinedButton.icon(
                              onPressed: viewModel.retryFailed,
                              icon: const Icon(Icons.replay, size: 18),
                              label: const Text('Retry Failed'),
                            ),
                          if (viewModel.syncedCount > 0)
                            OutlinedButton.icon(
                              onPressed: viewModel.clearSynced,
                              icon: const Icon(Icons.cleaning_services_outlined,
                                  size: 18),
                              label: const Text('Clear Synced'),
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    SectionHeader(
                      title: 'Sync queue',
                      subtitle: canDelete
                          ? 'Admin access: inspect, retry, or purge local records'
                          : canEdit
                              ? 'Local changes persist across app restarts'
                              : 'Read-only Guest preview',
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
                        ...SyncItemStatus.values
                            .where((s) => s != SyncItemStatus.syncing)
                            .map((status) {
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
                        icon: Icons.cloud_done_outlined,
                        title: 'Sync queue is clear',
                        description: viewModel.totalCount == 0
                            ? 'No pending offline changes cached locally.'
                            : 'No items match the selected status filter.',
                        actionLabel:
                            viewModel.statusFilter != null ? 'Show all' : null,
                        onActionPressed: viewModel.statusFilter != null
                            ? () => viewModel.setStatusFilter(null)
                            : null,
                      )
                    else
                      ...filtered.map(
                        (item) => Padding(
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
                                          '${item.entityType} • ${item.entityId}',
                                          style: theme.textTheme.titleMedium,
                                        ),
                                      ),
                                      StatusBadge(
                                        label: item.status.label,
                                        tone: _statusTone(item.status),
                                      ),
                                      if (canDelete)
                                        IconButton(
                                          tooltip: 'Remove sync record',
                                          visualDensity: VisualDensity.compact,
                                          icon: Icon(
                                            Icons.delete_outline,
                                            size: 18,
                                            color: scheme.error,
                                          ),
                                          onPressed: () =>
                                              viewModel.removeItem(item.id),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    item.summary,
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Wrap(
                                    spacing: AppSpacing.sm,
                                    runSpacing: AppSpacing.xs,
                                    children: [
                                      StatusBadge(
                                        label: item.operation.label,
                                        tone: BadgeTone.info,
                                      ),
                                      StatusBadge(
                                        label: item.formattedCreatedAt,
                                        tone: BadgeTone.neutral,
                                      ),
                                      if (item.retryCount > 0)
                                        StatusBadge(
                                          label: 'Retries: ${item.retryCount}',
                                          tone: BadgeTone.warning,
                                        ),
                                    ],
                                  ),
                                  if (item.lastError != null) ...[
                                    const SizedBox(height: AppSpacing.sm),
                                    Text(
                                      item.lastError!,
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        color: scheme.error,
                                      ),
                                    ),
                                  ],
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
