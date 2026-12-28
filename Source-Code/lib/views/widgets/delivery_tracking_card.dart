import 'package:dropora/core/theme/app_colors.dart';
import 'package:dropora/core/theme/app_spacing.dart';
import 'package:dropora/data/models/delivery_tracking.dart';
import 'package:dropora/views/widgets/status_badge.dart';
import 'package:material_ui/material_ui.dart';

class DeliveryTrackingCard extends StatefulWidget {
  const DeliveryTrackingCard({
    super.key,
    required this.shipment,
    this.canUpdate = false,
    this.canDelete = false,
    this.onUpdateStage,
    this.onDelete,
  });

  final DeliveryShipment shipment;
  final bool canUpdate;
  final bool canDelete;
  final ValueChanged<TrackingStage>? onUpdateStage;
  final VoidCallback? onDelete;

  @override
  State<DeliveryTrackingCard> createState() => _DeliveryTrackingCardState();
}

class _DeliveryTrackingCardState extends State<DeliveryTrackingCard> {
  bool _showTimeline = false;

  BadgeTone _stageTone(TrackingStage stage) {
    return switch (stage) {
      TrackingStage.delivered => BadgeTone.success,
      TrackingStage.arrived => BadgeTone.info,
      TrackingStage.inTransit => BadgeTone.info,
      TrackingStage.dispatched => BadgeTone.neutral,
      TrackingStage.delayed => BadgeTone.error,
    };
  }

  Color _progressColor(TrackingStage stage, ColorScheme scheme) {
    return switch (stage) {
      TrackingStage.delivered => AppColors.success,
      TrackingStage.delayed => AppColors.error,
      _ => scheme.primary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final shipment = widget.shipment;
    final stage = shipment.currentStage;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppSpacing.sm,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            shipment.trackingCode,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: scheme.primary,
                            ),
                          ),
                          StatusBadge(
                            label: stage.label,
                            tone: _stageTone(stage),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        shipment.destination,
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        shipment.routeTitle,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      shipment.isDelivered ? 'Done' : 'ETA ${shipment.formattedEta}',
                      style: theme.textTheme.labelSmall,
                    ),
                    if (widget.canDelete && widget.onDelete != null)
                      IconButton(
                        tooltip: 'Delete shipment',
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          Icons.delete_outline,
                          size: 20,
                          color: scheme.error,
                        ),
                        onPressed: widget.onDelete,
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: LinearProgressIndicator(
                minHeight: 7,
                value: shipment.progress,
                color: _progressColor(stage, scheme),
                backgroundColor: scheme.surfaceContainer,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(shipment.supplySummary, style: theme.textTheme.bodyLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Driver: ${shipment.driverName} (${shipment.vehicleCode}) • Recipient: ${shipment.recipientName}',
              style: theme.textTheme.labelSmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                TextButton.icon(
                  onPressed: () =>
                      setState(() => _showTimeline = !_showTimeline),
                  icon: Icon(
                    _showTimeline
                        ? Icons.expand_less
                        : Icons.timeline_outlined,
                    size: 18,
                  ),
                  label: Text(
                    _showTimeline
                        ? 'Hide timeline'
                        : 'Timeline (${shipment.events.length})',
                  ),
                ),
              ],
            ),
            if (_showTimeline) ...[
              const SizedBox(height: AppSpacing.xs),
              ...shipment.events.reversed.map(
                (event) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 44,
                        child: Text(
                          event.formattedTime,
                          style: theme.textTheme.labelSmall,
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${event.stage.label} — ${event.actorName}',
                              style: theme.textTheme.labelLarge,
                            ),
                            Text(
                              event.note,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            if (widget.canUpdate &&
                widget.onUpdateStage != null &&
                !shipment.isDelivered) ...[
              const Divider(height: 1),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  if (stage == TrackingStage.dispatched ||
                      stage == TrackingStage.delayed)
                    TextButton(
                      onPressed: () =>
                          widget.onUpdateStage!(TrackingStage.inTransit),
                      child: const Text('In Transit'),
                    ),
                  if (stage == TrackingStage.inTransit ||
                      stage == TrackingStage.delayed)
                    TextButton(
                      onPressed: () =>
                          widget.onUpdateStage!(TrackingStage.arrived),
                      child: const Text('Arrived'),
                    ),
                  TextButton.icon(
                    onPressed: () =>
                        widget.onUpdateStage!(TrackingStage.delivered),
                    icon: const Icon(Icons.check_circle_outline, size: 18),
                    label: const Text('Deliver'),
                  ),
                  if (stage != TrackingStage.delayed)
                    TextButton(
                      onPressed: () =>
                          widget.onUpdateStage!(TrackingStage.delayed),
                      child: const Text('Flag Delayed'),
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
