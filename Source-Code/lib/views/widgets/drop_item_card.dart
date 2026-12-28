import 'package:dropora/core/theme/app_spacing.dart';
import 'package:dropora/data/models/drop_item.dart';
import 'package:dropora/views/widgets/status_badge.dart';
import 'package:material_ui/material_ui.dart';

class DropItemCard extends StatelessWidget {
  const DropItemCard({
    super.key,
    required this.item,
    required this.onToggle,
    this.onDelete,
  });

  final DropItem item;
  final VoidCallback onToggle;
  final VoidCallback? onDelete;

  BadgeTone _priorityTone(ItemPriority priority) {
    return switch (priority) {
      ItemPriority.high => BadgeTone.error,
      ItemPriority.medium => BadgeTone.warning,
      ItemPriority.low => BadgeTone.neutral,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                item.isCompleted
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                color: item.isCompleted
                    ? scheme.secondary
                    : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              decoration: item.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: item.isCompleted
                                  ? scheme.onSurfaceVariant
                                  : scheme.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        StatusBadge(
                          label: item.isCompleted ? 'Done' : 'Active',
                          tone: item.isCompleted
                              ? BadgeTone.success
                              : BadgeTone.info,
                        ),
                        if (onDelete != null) ...[
                          const SizedBox(width: AppSpacing.xs),
                          IconButton(
                            tooltip: 'Delete item',
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              Icons.delete_outline,
                              size: 20,
                              color: scheme.error,
                            ),
                            onPressed: onDelete,
                          ),
                        ],
                      ],
                    ),
                    if (item.description.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        item.description,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        StatusBadge(
                          label: item.category,
                          tone: BadgeTone.neutral,
                        ),
                        StatusBadge(
                          label: '${item.priority.label} priority',
                          tone: _priorityTone(item.priority),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
