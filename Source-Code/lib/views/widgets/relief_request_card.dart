import 'package:dropora/core/theme/app_spacing.dart';
import 'package:dropora/data/models/relief_request.dart';
import 'package:dropora/views/widgets/status_badge.dart';
import 'package:material_ui/material_ui.dart';

class ReliefRequestCard extends StatelessWidget {
  const ReliefRequestCard({
    super.key,
    required this.request,
    this.canManage = false,
    this.onUpdateStatus,
    this.onDelete,
  });

  final ReliefRequest request;
  final bool canManage;
  final ValueChanged<ReliefStatus>? onUpdateStatus;
  final VoidCallback? onDelete;

  BadgeTone _statusTone(ReliefStatus status) {
    return switch (status) {
      ReliefStatus.pending => BadgeTone.warning,
      ReliefStatus.inProgress => BadgeTone.info,
      ReliefStatus.fulfilled => BadgeTone.success,
      ReliefStatus.rejected => BadgeTone.error,
    };
  }

  BadgeTone _urgencyTone(ReliefUrgency urgency) {
    return switch (urgency) {
      ReliefUrgency.critical => BadgeTone.error,
      ReliefUrgency.high => BadgeTone.warning,
      ReliefUrgency.medium => BadgeTone.info,
      ReliefUrgency.low => BadgeTone.neutral,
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
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(
                    request.category.icon,
                    color: scheme.onPrimaryContainer,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(request.title, style: theme.textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${request.location} • ${request.beneficiariesCount} people',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                if (canManage && onDelete != null)
                  IconButton(
                    tooltip: 'Delete request',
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
            if (request.description.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Text(request.description, style: theme.textTheme.bodyLarge),
            ],
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                StatusBadge(
                  label: request.status.label,
                  tone: _statusTone(request.status),
                ),
                StatusBadge(
                  label: '${request.urgency.label} urgency',
                  tone: _urgencyTone(request.urgency),
                ),
                StatusBadge(
                  label: request.category.label,
                  tone: BadgeTone.neutral,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Requested by ${request.requesterName}',
              style: theme.textTheme.labelSmall,
            ),
            if (canManage && onUpdateStatus != null) ...[
              const SizedBox(height: AppSpacing.md),
              const Divider(height: 1),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  if (request.status == ReliefStatus.pending)
                    TextButton.icon(
                      onPressed: () =>
                          onUpdateStatus!(ReliefStatus.inProgress),
                      icon: const Icon(Icons.play_arrow_outlined, size: 18),
                      label: const Text('Start'),
                    ),
                  if (request.status == ReliefStatus.pending ||
                      request.status == ReliefStatus.inProgress)
                    TextButton.icon(
                      onPressed: () => onUpdateStatus!(ReliefStatus.fulfilled),
                      icon: const Icon(Icons.check_circle_outline, size: 18),
                      label: const Text('Fulfill'),
                    ),
                  if (request.status == ReliefStatus.pending)
                    TextButton.icon(
                      onPressed: () => onUpdateStatus!(ReliefStatus.rejected),
                      icon: const Icon(Icons.close, size: 18),
                      label: const Text('Reject'),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
