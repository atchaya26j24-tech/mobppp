import 'package:dropora/core/theme/app_spacing.dart';
import 'package:dropora/data/models/inventory_item.dart';
import 'package:dropora/views/widgets/status_badge.dart';
import 'package:material_ui/material_ui.dart';

class InventoryItemCard extends StatelessWidget {
  const InventoryItemCard({
    super.key,
    required this.item,
    this.canAdjust = false,
    this.canDelete = false,
    this.onIncrement,
    this.onDecrement,
    this.onDelete,
  });

  final InventoryItem item;
  final bool canAdjust;
  final bool canDelete;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final VoidCallback? onDelete;

  BadgeTone _stockTone(StockLevel level) {
    return switch (level) {
      StockLevel.outOfStock => BadgeTone.error,
      StockLevel.low => BadgeTone.warning,
      StockLevel.adequate => BadgeTone.success,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(
                    item.category.icon,
                    color: scheme.onSecondaryContainer,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name, style: theme.textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.xs),
                      Text(item.location, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
                if (canDelete && onDelete != null)
                  IconButton(
                    tooltip: 'Delete supply',
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      Icons.delete_outline,
                      size: 20,
                      color: scheme.error,
                    ),
                    onPressed: onDelete,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                StatusBadge(
                  label: item.stockLevel.label,
                  tone: _stockTone(item.stockLevel),
                ),
                StatusBadge(
                  label: item.category.label,
                  tone: BadgeTone.neutral,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${item.quantity} ${item.unit}',
                        style: theme.textTheme.titleLarge,
                      ),
                      Text(
                        'Reorder at ${item.reorderThreshold} ${item.unit}',
                        style: theme.textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
                if (canAdjust) ...[
                  IconButton.outlined(
                    tooltip: 'Decrease quantity',
                    icon: const Icon(Icons.remove, size: 18),
                    onPressed: item.quantity > 0 ? onDecrement : null,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  IconButton.filled(
                    tooltip: 'Increase quantity',
                    icon: const Icon(Icons.add, size: 18),
                    onPressed: onIncrement,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
