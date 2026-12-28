import 'package:dropora/core/theme/app_colors.dart';
import 'package:dropora/core/theme/app_spacing.dart';
import 'package:dropora/data/models/device_location.dart';
import 'package:dropora/viewmodels/location_viewmodel.dart';
import 'package:dropora/views/widgets/primary_button.dart';
import 'package:dropora/views/widgets/section_header.dart';
import 'package:dropora/views/widgets/status_badge.dart';
import 'package:material_ui/material_ui.dart';

class LocationSettingsScreen extends StatelessWidget {
  const LocationSettingsScreen({
    super.key,
    required this.viewModel,
  });

  final LocationViewModel viewModel;

  BadgeTone _badgeTone(LocationAccessState state) {
    return switch (state) {
      LocationAccessState.granted => BadgeTone.success,
      LocationAccessState.serviceDisabled => BadgeTone.warning,
      LocationAccessState.permissionDenied => BadgeTone.info,
      LocationAccessState.permissionDeniedForever => BadgeTone.error,
      LocationAccessState.unknown => BadgeTone.neutral,
    };
  }

  IconData _stateIcon(LocationAccessState state) {
    return switch (state) {
      LocationAccessState.granted => Icons.gps_fixed,
      LocationAccessState.serviceDisabled => Icons.location_disabled_outlined,
      LocationAccessState.permissionDenied => Icons.location_searching_outlined,
      LocationAccessState.permissionDeniedForever => Icons.block_outlined,
      LocationAccessState.unknown => Icons.gps_not_fixed,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('GPS & Location')),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          final state = viewModel.accessState;
          final location = viewModel.currentLocation;

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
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
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: scheme.primaryContainer,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.md),
                            ),
                            child: Icon(
                              _stateIcon(state),
                              color: scheme.onPrimaryContainer,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Device GPS Status',
                                  style: theme.textTheme.titleMedium,
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                StatusBadge(
                                  label: state.label,
                                  tone: _badgeTone(state),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(state.description, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (viewModel.errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color:
                        isDark ? const Color(0xFF7F1D1D) : AppColors.errorSoft,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Text(
                    viewModel.errorMessage!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color:
                          isDark ? const Color(0xFFFCA5A5) : AppColors.error,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              if (viewModel.statusMessage != null &&
                  viewModel.errorMessage == null) ...[
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color:
                        isDark ? const Color(0xFF14532D) : AppColors.successSoft,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Text(
                    viewModel.statusMessage!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color:
                          isDark ? const Color(0xFF86EFAC) : AppColors.success,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              const SectionHeader(
                title: 'Current coordinates',
                subtitle: 'Last recorded GPS reading from this device',
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    children: [
                      _CoordinateRow(
                        label: 'Coordinates',
                        value: location?.coordinatesLabel ?? 'No fix yet',
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _CoordinateRow(
                        label: 'Accuracy',
                        value: location?.accuracyLabel ?? 'N/A',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                label: state == LocationAccessState.granted
                    ? 'Refresh GPS location'
                    : 'Enable location & locate',
                icon: Icons.my_location_outlined,
                fullWidth: true,
                isLoading: viewModel.isLoading,
                onPressed: viewModel.requestPermissionAndLocate,
              ),
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(
                label: 'Check GPS status',
                icon: Icons.refresh,
                variant: ButtonVariant.outlined,
                fullWidth: true,
                onPressed: viewModel.isLoading ? null : viewModel.checkStatus,
              ),
              if (state == LocationAccessState.serviceDisabled) ...[
                const SizedBox(height: AppSpacing.md),
                PrimaryButton(
                  label: 'Open location settings',
                  icon: Icons.settings_outlined,
                  variant: ButtonVariant.outlined,
                  fullWidth: true,
                  onPressed: viewModel.openLocationSettings,
                ),
              ],
              if (state == LocationAccessState.permissionDeniedForever) ...[
                const SizedBox(height: AppSpacing.md),
                PrimaryButton(
                  label: 'Open app settings',
                  icon: Icons.app_settings_alt_outlined,
                  variant: ButtonVariant.outlined,
                  fullWidth: true,
                  onPressed: viewModel.openAppSettings,
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _CoordinateRow extends StatelessWidget {
  const _CoordinateRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
        Text(value, style: theme.textTheme.titleMedium),
      ],
    );
  }
}
