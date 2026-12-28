import 'package:dropora/core/theme/app_colors.dart';
import 'package:dropora/core/theme/app_spacing.dart';
import 'package:dropora/data/models/delivery_tracking.dart';
import 'package:dropora/data/models/user_role.dart';
import 'package:dropora/viewmodels/auth_viewmodel.dart';
import 'package:dropora/viewmodels/delivery_tracking_viewmodel.dart';
import 'package:dropora/views/widgets/create_shipment_sheet.dart';
import 'package:dropora/views/widgets/delivery_tracking_card.dart';
import 'package:dropora/views/widgets/empty_state_view.dart';
import 'package:dropora/views/widgets/metric_stat_card.dart';
import 'package:dropora/views/widgets/section_header.dart';
import 'package:material_ui/material_ui.dart';

class DeliveryTrackingScreen extends StatelessWidget {
  const DeliveryTrackingScreen({
    super.key,
    required this.viewModel,
    this.authViewModel,
  });

  final DeliveryTrackingViewModel viewModel;
  final AuthViewModel? authViewModel;

  Future<void> _openCreateSheet(BuildContext context) async {
    final input = await CreateShipmentSheet.show(context);
    if (input == null) return;
    await viewModel.createShipment(
      destination: input.destination,
      recipientName: input.recipientName,
      driverName: input.driverName,
      vehicleCode: input.vehicleCode,
      supplySummary: input.supplySummary,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final listenable = Listenable.merge([viewModel, ?authViewModel]);

    return ListenableBuilder(
      listenable: listenable,
      builder: (context, _) {
        final role = authViewModel?.currentRole ?? UserRole.member;
        final canUpdate = role.canCreateItems;
        final canDelete = role.canDeleteItems;
        final filtered = viewModel.filteredShipments;
        final actorName =
            authViewModel?.currentUser?.fullName ?? 'Operations Team';

        return Scaffold(
          appBar: AppBar(
            title: const Text('Delivery Tracking'),
          ),
          floatingActionButton: canUpdate
              ? FloatingActionButton.extended(
                  onPressed: () => _openCreateSheet(context),
                  icon: const Icon(Icons.local_shipping_outlined),
                  label: const Text('Dispatch'),
                )
              : null,
          body: viewModel.isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    96,
                  ),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: MetricStatCard(
                            label: 'Active',
                            value: '${viewModel.activeCount}',
                            icon: Icons.local_shipping_outlined,
                            accentColor: scheme.primary,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: MetricStatCard(
                            label: 'Delivered',
                            value: '${viewModel.deliveredCount}',
                            icon: Icons.check_circle_outline,
                            accentColor: AppColors.success,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: MetricStatCard(
                            label: 'Delayed',
                            value: '${viewModel.delayedCount}',
                            icon: Icons.warning_amber_outlined,
                            accentColor: AppColors.error,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    SectionHeader(
                      title: 'Live dispatches',
                      subtitle: canDelete
                          ? 'Admin access: update delivery status or delete'
                          : canUpdate
                              ? 'Update delivery milestones and inspect timelines'
                              : 'Read-only Guest preview',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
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
                          selected: viewModel.stageFilter == null,
                          onSelected: (_) => viewModel.setStageFilter(null),
                        ),
                        ...TrackingStage.values.map((stage) {
                          return ChoiceChip(
                            label: Text(stage.label),
                            selected: viewModel.stageFilter == stage,
                            onSelected: (_) => viewModel.setStageFilter(stage),
                          );
                        }),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (filtered.isEmpty)
                      EmptyStateView(
                        icon: Icons.local_shipping_outlined,
                        title: 'No shipments found',
                        description: viewModel.totalCount == 0
                            ? 'Dispatch a shipment to begin tracking deliveries.'
                            : 'Try adjusting your search or status filter.',
                        actionLabel: viewModel.totalCount == 0 && canUpdate
                            ? 'Dispatch'
                            : 'Clear filters',
                        onActionPressed: viewModel.totalCount == 0 && canUpdate
                            ? () => _openCreateSheet(context)
                            : viewModel.clearFilters,
                      )
                    else
                      ...filtered.map(
                        (shipment) => Padding(
                          padding:
                              const EdgeInsets.only(bottom: AppSpacing.md),
                          child: DeliveryTrackingCard(
                            shipment: shipment,
                            canUpdate: canUpdate,
                            canDelete: canDelete,
                            onUpdateStage: canUpdate
                                ? (nextStage) => viewModel.updateStage(
                                      shipment.id,
                                      nextStage,
                                      actorName: actorName,
                                    )
                                : null,
                            onDelete: canDelete
                                ? () => viewModel.deleteShipment(shipment.id)
                                : null,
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
