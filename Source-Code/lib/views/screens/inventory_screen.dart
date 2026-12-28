import 'package:dropora/core/theme/app_colors.dart';
import 'package:dropora/core/theme/app_spacing.dart';
import 'package:dropora/data/models/relief_request.dart';
import 'package:dropora/data/models/user_role.dart';
import 'package:dropora/viewmodels/auth_viewmodel.dart';
import 'package:dropora/viewmodels/inventory_viewmodel.dart';
import 'package:dropora/views/widgets/add_inventory_item_sheet.dart';
import 'package:dropora/views/widgets/empty_state_view.dart';
import 'package:dropora/views/widgets/inventory_item_card.dart';
import 'package:dropora/views/widgets/metric_stat_card.dart';
import 'package:dropora/views/widgets/section_header.dart';
import 'package:material_ui/material_ui.dart';

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({
    super.key,
    required this.viewModel,
    this.authViewModel,
    this.showAppBar = true,
  });

  final InventoryViewModel viewModel;
  final AuthViewModel? authViewModel;
  final bool showAppBar;

  Future<void> _openAddSheet(BuildContext context) async {
    final input = await AddInventoryItemSheet.show(context);
    if (input == null) return;
    await viewModel.addItem(
      name: input.name,
      category: input.category,
      quantity: input.quantity,
      unit: input.unit,
      reorderThreshold: input.reorderThreshold,
      location: input.location,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final listenable = authViewModel != null
        ? Listenable.merge([viewModel, authViewModel!])
        : viewModel;

    final content = ListenableBuilder(
      listenable: listenable,
      builder: (context, _) {
        final role = authViewModel?.currentRole ?? UserRole.member;
        final canAdjust = role.canCreateItems;
        final canDelete = role.canDeleteItems;
        final filtered = viewModel.filteredItems;

        if (viewModel.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        return ListView(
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
                    label: 'Supplies',
                    value: '${viewModel.totalSkus}',
                    icon: Icons.inventory_2_outlined,
                    accentColor: scheme.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: MetricStatCard(
                    label: 'Units',
                    value: '${viewModel.totalUnits}',
                    icon: Icons.widgets_outlined,
                    accentColor: AppColors.success,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: MetricStatCard(
                    label: 'Alerts',
                    value: '${viewModel.alertCount}',
                    icon: Icons.warning_amber_outlined,
                    accentColor: AppColors.error,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            SectionHeader(
              title: 'Resource inventory',
              subtitle: canDelete
                  ? 'Admin access: adjust stock or remove supplies'
                  : canAdjust
                      ? 'Track levels and update stock quantities'
                      : 'Read-only Guest preview',
              actionLabel: canAdjust ? 'New supply' : null,
              onActionPressed:
                  canAdjust ? () => _openAddSheet(context) : null,
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              onChanged: viewModel.setSearchQuery,
              decoration: const InputDecoration(
                hintText: 'Search by supply, depot, or category...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                FilterChip(
                  label: const Text('Low stock'),
                  selected: viewModel.lowStockOnly,
                  onSelected: (_) => viewModel.toggleLowStockOnly(),
                ),
                ChoiceChip(
                  label: const Text('All'),
                  selected: viewModel.categoryFilter == null,
                  onSelected: (_) => viewModel.setCategoryFilter(null),
                ),
                ...ReliefCategory.values.map((category) {
                  return ChoiceChip(
                    label: Text(category.label),
                    selected: viewModel.categoryFilter == category,
                    onSelected: (_) => viewModel.setCategoryFilter(category),
                  );
                }),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            if (filtered.isEmpty)
              EmptyStateView(
                icon: Icons.inventory_2_outlined,
                title: 'No supplies found',
                description: viewModel.totalSkus == 0
                    ? 'Add your first relief supply to start tracking stock.'
                    : 'Try clearing your search or category filter.',
                actionLabel:
                    viewModel.totalSkus == 0 && canAdjust
                        ? 'New supply'
                        : 'Clear filters',
                onActionPressed: viewModel.totalSkus == 0 && canAdjust
                    ? () => _openAddSheet(context)
                    : viewModel.clearFilters,
              )
            else
              ...filtered.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: InventoryItemCard(
                    item: item,
                    canAdjust: canAdjust,
                    canDelete: canDelete,
                    onIncrement: canAdjust
                        ? () => viewModel.adjustQuantity(item.id, 1)
                        : null,
                    onDecrement: canAdjust
                        ? () => viewModel.adjustQuantity(item.id, -1)
                        : null,
                    onDelete: canDelete
                        ? () => viewModel.deleteItem(item.id)
                        : null,
                  ),
                ),
              ),
          ],
        );
      },
    );

    if (!showAppBar) return content;

    return Scaffold(
      appBar: AppBar(title: const Text('Relief Inventory')),
      body: content,
    );
  }
}
