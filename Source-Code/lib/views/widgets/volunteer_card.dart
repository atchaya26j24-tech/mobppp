import 'package:dropora/core/theme/app_spacing.dart';
import 'package:dropora/data/models/volunteer.dart';
import 'package:dropora/views/widgets/status_badge.dart';
import 'package:material_ui/material_ui.dart';

class VolunteerCard extends StatelessWidget {
  const VolunteerCard({
    super.key,
    required this.volunteer,
    this.canEdit = false,
    this.canManage = false,
    this.onUpdateStatus,
    this.onLogMission,
    this.onDelete,
  });

  final Volunteer volunteer;
  final bool canEdit;
  final bool canManage;
  final ValueChanged<VolunteerStatus>? onUpdateStatus;
  final VoidCallback? onLogMission;
  final VoidCallback? onDelete;

  BadgeTone _statusTone(VolunteerStatus status) {
    return switch (status) {
      VolunteerStatus.available => BadgeTone.success,
      VolunteerStatus.assigned => BadgeTone.info,
      VolunteerStatus.offline => BadgeTone.neutral,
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
                CircleAvatar(
                  radius: 22,
                  backgroundColor: scheme.primaryContainer,
                  foregroundColor: scheme.onPrimaryContainer,
                  child: Text(
                    volunteer.initials,
                    style: theme.textTheme.labelLarge,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        volunteer.fullName,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        volunteer.assignedZone,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                if (canManage && onDelete != null)
                  IconButton(
                    tooltip: 'Remove volunteer',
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
                  label: volunteer.status.label,
                  tone: _statusTone(volunteer.status),
                ),
                StatusBadge(
                  label: volunteer.skill.label,
                  tone: BadgeTone.neutral,
                ),
                StatusBadge(
                  label: '${volunteer.completedMissions} missions',
                  tone: BadgeTone.info,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(volunteer.phone, style: theme.textTheme.labelSmall),
            if (canEdit && onUpdateStatus != null) ...[
              const SizedBox(height: AppSpacing.md),
              const Divider(height: 1),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  if (volunteer.status != VolunteerStatus.available)
                    TextButton(
                      onPressed: () =>
                          onUpdateStatus!(VolunteerStatus.available),
                      child: const Text('Mark Available'),
                    ),
                  if (volunteer.status != VolunteerStatus.assigned)
                    TextButton(
                      onPressed: () =>
                          onUpdateStatus!(VolunteerStatus.assigned),
                      child: const Text('Assign'),
                    ),
                  if (canManage && onLogMission != null)
                    TextButton.icon(
                      onPressed: onLogMission,
                      icon: const Icon(Icons.task_alt_outlined, size: 18),
                      label: const Text('Log Mission'),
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
