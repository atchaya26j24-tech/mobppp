import 'package:dropora/core/routes/app_routes.dart';
import 'package:dropora/core/theme/app_colors.dart';
import 'package:dropora/core/theme/app_spacing.dart';
import 'package:dropora/core/utils/geo_distance.dart';
import 'package:dropora/core/utils/route_optimizer.dart';
import 'package:dropora/data/models/delivery_route.dart';
import 'package:dropora/data/models/user_role.dart';
import 'package:dropora/viewmodels/auth_viewmodel.dart';
import 'package:dropora/viewmodels/route_planning_viewmodel.dart';
import 'package:dropora/views/widgets/add_delivery_stop_sheet.dart';
import 'package:dropora/views/widgets/empty_state_view.dart';
import 'package:dropora/views/widgets/metric_stat_card.dart';
import 'package:dropora/views/widgets/section_header.dart';
import 'package:dropora/views/widgets/status_badge.dart';
import 'package:material_ui/material_ui.dart';

class RoutePlanningScreen extends StatelessWidget {
  const RoutePlanningScreen({
    super.key,
    required this.viewModel,
    this.authViewModel,
  });

  final RoutePlanningViewModel viewModel;
  final AuthViewModel? authViewModel;

  BadgeTone _statusTone(StopStatus status) {
    return switch (status) {
      StopStatus.delivered => BadgeTone.success,
      StopStatus.enRoute => BadgeTone.info,
      StopStatus.pending => BadgeTone.warning,
      StopStatus.skipped => BadgeTone.neutral,
    };
  }

  BadgeTone _priorityTone(StopPriority priority) {
    return switch (priority) {
      StopPriority.critical => BadgeTone.error,
      StopPriority.high => BadgeTone.warning,
      StopPriority.normal => BadgeTone.neutral,
    };
  }

  Future<void> _openAddStopSheet(BuildContext context) async {
    final input = await AddDeliveryStopSheet.show(context);
    if (input == null) return;
    await viewModel.addStop(
      locationName: input.locationName,
      address: input.address,
      latitude: input.latitude,
      longitude: input.longitude,
      supplySummary: input.supplySummary,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final listenable = authViewModel != null
        ? Listenable.merge([viewModel, authViewModel!])
        : viewModel;

    return ListenableBuilder(
      listenable: listenable,
      builder: (context, _) {
        final role = authViewModel?.currentRole ?? UserRole.member;
        final canEdit = role.canCreateItems;
        final canDelete = role.canDeleteItems;
        final stops = viewModel.stops;
        final legDistances = viewModel.legDistancesKm;
        final optimization = viewModel.lastOptimization;
        final distanceLabel =
            GeoDistance.formatDistance(viewModel.totalDistanceKm);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Route Planner'),
            actions: [
              IconButton(
                tooltip: 'Route sheet',
                icon: const Icon(Icons.description_outlined),
                onPressed: () {
                  Navigator.of(context).pushNamed(AppRoutes.routeSheet);
                },
              ),
              if (canEdit && stops.length > 2)
                TextButton.icon(
                  onPressed: viewModel.optimizeStopOrder,
                  icon: const Icon(Icons.auto_fix_high_outlined, size: 18),
                  label: const Text('Optimize'),
                ),
            ],
          ),
          floatingActionButton: canEdit
              ? FloatingActionButton.extended(
                  onPressed: () => _openAddStopSheet(context),
                  icon: const Icon(Icons.add_location_alt_outlined),
                  label: const Text('Add stop'),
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        viewModel.meta.title,
                                        style: theme.textTheme.titleLarge,
                                      ),
                                      const SizedBox(height: AppSpacing.xs),
                                      Text(
                                        '${viewModel.meta.driverName} • ${viewModel.meta.vehicleCode}',
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                                StatusBadge(
                                  label: '${viewModel.estimatedMinutes} min',
                                  tone: BadgeTone.info,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(AppRadius.pill),
                              child: LinearProgressIndicator(
                                minHeight: 8,
                                value: viewModel.progress,
                                backgroundColor: scheme.surfaceContainer,
                              ),
                            ),
                            if (canEdit && stops.length > 2) ...[
                              const SizedBox(height: AppSpacing.md),
                              Wrap(
                                spacing: AppSpacing.sm,
                                runSpacing: AppSpacing.xs,
                                children:
                                    OptimizationStrategy.values.map((strategy) {
                                  return ChoiceChip(
                                    label: Text(strategy.label),
                                    selected:
                                        viewModel.selectedStrategy == strategy,
                                    onSelected: (_) {
                                      viewModel.optimizeStopOrder(
                                        strategy: strategy,
                                      );
                                    },
                                  );
                                }).toList(),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    if (optimization != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF14532D)
                              : AppColors.successSoft,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Text(
                          optimization.distanceSavedKm > 0.05
                              ? '${optimization.strategy.label}: saved ${GeoDistance.formatDistance(optimization.distanceSavedKm)} (${optimization.percentSaved.round()}%) vs previous order.'
                              : '${optimization.strategy.label}: route order applied (${GeoDistance.formatDistance(optimization.optimizedDistanceKm)} total).',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: isDark
                                ? const Color(0xFF86EFAC)
                                : AppColors.success,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: MetricStatCard(
                            label: 'Stops',
                            value: '${viewModel.totalStops}',
                            icon: Icons.pin_drop_outlined,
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
                            label: 'Distance',
                            value: distanceLabel,
                            icon: Icons.route_outlined,
                            accentColor: AppColors.warning,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    SectionHeader(
                      title: 'Delivery stops',
                      subtitle: canEdit
                          ? 'Leg distances and bearings computed from previous stop'
                          : 'Read-only Guest preview',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (stops.isEmpty)
                      EmptyStateView(
                        icon: Icons.route_outlined,
                        title: 'No delivery stops yet',
                        description:
                            'Add stops to build a multi-stop relief route.',
                        actionLabel: canEdit ? 'Add stop' : null,
                        onActionPressed:
                            canEdit ? () => _openAddStopSheet(context) : null,
                      )
                    else
                      ...List.generate(stops.length, (index) {
                        final stop = stops[index];
                        final legKm =
                            index < legDistances.length ? legDistances[index] : 0.0;
                        final bearing = viewModel.bearingFromPrevious(index);

                        return Padding(
                          padding:
                              const EdgeInsets.only(bottom: AppSpacing.md),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      CircleAvatar(
                                        radius: 16,
                                        backgroundColor:
                                            scheme.primaryContainer,
                                        foregroundColor:
                                            scheme.onPrimaryContainer,
                                        child: Text(
                                          '${index + 1}',
                                          style: theme.textTheme.labelLarge,
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.md),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              stop.locationName,
                                              style:
                                                  theme.textTheme.titleMedium,
                                            ),
                                            Text(
                                              stop.address,
                                              style:
                                                  theme.textTheme.bodyMedium,
                                            ),
                                          ],
                                        ),
                                      ),
                                      StatusBadge(
                                        label: stop.status.label,
                                        tone: _statusTone(stop.status),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Text(
                                    stop.supplySummary,
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Wrap(
                                    spacing: AppSpacing.sm,
                                    runSpacing: AppSpacing.xs,
                                    children: [
                                      StatusBadge(
                                        label: index == 0
                                            ? 'Origin'
                                            : '+${GeoDistance.formatDistance(legKm)}${bearing != null ? ' • $bearing' : ''}',
                                        tone: BadgeTone.info,
                                      ),
                                      if (stop.priority != StopPriority.normal)
                                        StatusBadge(
                                          label: stop.priority.label,
                                          tone: _priorityTone(stop.priority),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    stop.coordinatesLabel,
                                    style: theme.textTheme.labelSmall,
                                  ),
                                  if (canEdit) ...[
                                    const SizedBox(height: AppSpacing.sm),
                                    const Divider(height: 1),
                                    Wrap(
                                      spacing: AppSpacing.xs,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        IconButton(
                                          tooltip: 'Move up',
                                          visualDensity: VisualDensity.compact,
                                          icon: const Icon(
                                            Icons.arrow_upward,
                                            size: 18,
                                          ),
                                          onPressed: index > 0
                                              ? () => viewModel.moveStop(
                                                    index,
                                                    index - 1,
                                                  )
                                              : null,
                                        ),
                                        IconButton(
                                          tooltip: 'Move down',
                                          visualDensity: VisualDensity.compact,
                                          icon: const Icon(
                                            Icons.arrow_downward,
                                            size: 18,
                                          ),
                                          onPressed: index < stops.length - 1
                                              ? () => viewModel.moveStop(
                                                    index,
                                                    index + 1,
                                                  )
                                              : null,
                                        ),
                                        if (stop.status != StopStatus.delivered)
                                          TextButton(
                                            onPressed: () =>
                                                viewModel.updateStopStatus(
                                              stop.id,
                                              StopStatus.delivered,
                                            ),
                                            child: const Text('Deliver'),
                                          ),
                                        if (stop.status == StopStatus.pending)
                                          TextButton(
                                            onPressed: () =>
                                                viewModel.updateStopStatus(
                                              stop.id,
                                              StopStatus.enRoute,
                                            ),
                                            child: const Text('En route'),
                                          ),
                                        if (canDelete)
                                          IconButton(
                                            tooltip: 'Remove stop',
                                            visualDensity:
                                                VisualDensity.compact,
                                            icon: Icon(
                                              Icons.delete_outline,
                                              size: 18,
                                              color: scheme.error,
                                            ),
                                            onPressed: () =>
                                                viewModel.removeStop(stop.id),
                                          ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                  ],
                ),
        );
      },
    );
  }
}
