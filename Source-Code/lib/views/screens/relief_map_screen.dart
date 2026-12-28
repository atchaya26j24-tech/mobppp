import 'package:dropora/core/config/google_maps_config.dart';
import 'package:dropora/core/routes/app_routes.dart';
import 'package:dropora/core/theme/app_colors.dart';
import 'package:dropora/core/theme/app_spacing.dart';
import 'package:dropora/data/models/relief_location.dart';
import 'package:dropora/data/models/user_role.dart';
import 'package:dropora/viewmodels/auth_viewmodel.dart';
import 'package:dropora/viewmodels/location_viewmodel.dart';
import 'package:dropora/viewmodels/relief_map_viewmodel.dart';
import 'package:dropora/views/widgets/status_badge.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

class ReliefMapScreen extends StatelessWidget {
  const ReliefMapScreen({
    super.key,
    required this.viewModel,
    this.authViewModel,
    this.locationViewModel,
    this.useNativeMap,
  });

  final ReliefMapViewModel viewModel;
  final AuthViewModel? authViewModel;
  final LocationViewModel? locationViewModel;
  final bool? useNativeMap;

  Color _markerColor(ReliefSiteType type) {
    return switch (type) {
      ReliefSiteType.request => AppColors.error,
      ReliefSiteType.depot => AppColors.primary,
      ReliefSiteType.shelter => AppColors.success,
      ReliefSiteType.team => AppColors.warning,
    };
  }

  double _markerHue(ReliefSiteType type) {
    return switch (type) {
      ReliefSiteType.request => BitmapDescriptor.hueRed,
      ReliefSiteType.depot => BitmapDescriptor.hueAzure,
      ReliefSiteType.shelter => BitmapDescriptor.hueGreen,
      ReliefSiteType.team => BitmapDescriptor.hueOrange,
    };
  }

  BadgeTone _badgeTone(ReliefSiteType type) {
    return switch (type) {
      ReliefSiteType.request => BadgeTone.error,
      ReliefSiteType.depot => BadgeTone.info,
      ReliefSiteType.shelter => BadgeTone.success,
      ReliefSiteType.team => BadgeTone.warning,
    };
  }

  Future<void> _showAddPinDialog(BuildContext context) async {
    final result = await showDialog<({String name, String address, ReliefSiteType type})>(
      context: context,
      builder: (_) => const _AddPinDialog(),
    );

    if (result != null && result.name.isNotEmpty) {
      await viewModel.addLocation(
        name: result.name,
        type: result.type,
        latitude:
            ReliefMapViewModel.defaultLatitude + (viewModel.totalCount * 0.004),
        longitude: ReliefMapViewModel.defaultLongitude +
            (viewModel.totalCount * 0.003),
        address: result.address,
        summary: 'Added manually from the Dropora Relief Map.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final nativeMapActive = useNativeMap ?? GoogleMapsConfig.isConfigured;
    final listenable = Listenable.merge([
      viewModel,
      ?authViewModel,
      ?locationViewModel,
    ]);

    return ListenableBuilder(
      listenable: listenable,
      builder: (context, _) {
        final role = authViewModel?.currentRole ?? UserRole.member;
        final canAddPin = role.canCreateItems;
        final visible = viewModel.filteredLocations;
        final selected = viewModel.selectedLocation;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Relief Map'),
            actions: [
              IconButton(
                tooltip: 'Route planner',
                icon: const Icon(Icons.route_outlined),
                onPressed: () {
                  Navigator.of(context).pushNamed(AppRoutes.routePlanner);
                },
              ),
              if (locationViewModel != null)
                IconButton(
                  tooltip: 'GPS & permissions',
                  icon: Icon(
                    locationViewModel!.hasPermission
                        ? Icons.gps_fixed
                        : Icons.gps_not_fixed,
                  ),
                  onPressed: () {
                    Navigator.of(context)
                        .pushNamed(AppRoutes.locationSettings);
                  },
                ),
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.lg),
                child: Center(
                  child: StatusBadge(
                    label: nativeMapActive
                        ? 'Google Maps SDK'
                        : 'Offline Map Preview',
                    tone: nativeMapActive ? BadgeTone.success : BadgeTone.info,
                  ),
                ),
              ),
            ],
          ),
          floatingActionButton: canAddPin
              ? FloatingActionButton.extended(
                  onPressed: () => _showAddPinDialog(context),
                  icon: const Icon(Icons.add_location_alt_outlined),
                  label: const Text('Add pin'),
                )
              : null,
          body: viewModel.isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.sm,
                      ),
                      child: Row(
                        children: [
                          ChoiceChip(
                            label: Text('All (${viewModel.totalCount})'),
                            selected: viewModel.typeFilter == null,
                            onSelected: (_) => viewModel.setTypeFilter(null),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          ...ReliefSiteType.values.map((type) {
                            return Padding(
                              padding:
                                  const EdgeInsets.only(right: AppSpacing.sm),
                              child: ChoiceChip(
                                label: Text(
                                  '${type.label} (${viewModel.countByType(type)})',
                                ),
                                selected: viewModel.typeFilter == type,
                                onSelected: (_) =>
                                    viewModel.setTypeFilter(type),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          child: nativeMapActive
                              ? _buildNativeGoogleMap(visible, selected)
                              : _buildOfflineMapPreview(
                                  context,
                                  visible,
                                  selected,
                                ),
                        ),
                      ),
                    ),
                    if (selected != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.md,
                          AppSpacing.lg,
                          92,
                        ),
                        child: _SelectedSiteCard(
                          location: selected,
                          tone: _badgeTone(selected.type),
                          accentColor: _markerColor(selected.type),
                        ),
                      )
                    else
                      const SizedBox(height: AppSpacing.xl),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildNativeGoogleMap(
    List<ReliefLocation> visible,
    ReliefLocation? selected,
  ) {
    final target = selected != null
        ? LatLng(selected.latitude, selected.longitude)
        : const LatLng(
            ReliefMapViewModel.defaultLatitude,
            ReliefMapViewModel.defaultLongitude,
          );

    final markers = visible.map((location) {
      return Marker(
        markerId: MarkerId(location.id),
        position: LatLng(location.latitude, location.longitude),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          _markerHue(location.type),
        ),
        infoWindow: InfoWindow(
          title: location.name,
          snippet: '${location.type.singularLabel} • ${location.statusLabel}',
        ),
        onTap: () => viewModel.selectLocation(location.id),
      );
    }).toSet();

    return GoogleMap(
      initialCameraPosition: CameraPosition(target: target, zoom: 12.2),
      markers: markers,
      myLocationButtonEnabled: true,
      compassEnabled: true,
      mapToolbarEnabled: true,
    );
  }

  Widget _buildOfflineMapPreview(
    BuildContext context,
    List<ReliefLocation> visible,
    ReliefLocation? selected,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    const minLat = 13.035;
    const maxLat = 13.120;
    const minLng = 80.205;
    const maxLng = 80.305;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        return Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _OfflineMapGridPainter(isDark: isDark),
              ),
            ),
            ...visible.map((location) {
              final nx = ((location.longitude - minLng) / (maxLng - minLng))
                  .clamp(0.10, 0.90);
              final ny = (1.0 - (location.latitude - minLat) / (maxLat - minLat))
                  .clamp(0.14, 0.86);
              final isSelected = selected?.id == location.id;
              final pinColor = _markerColor(location.type);

              return Positioned(
                left: nx * width - (isSelected ? 22 : 17),
                top: ny * height - (isSelected ? 42 : 32),
                child: Semantics(
                  button: true,
                  label: location.name,
                  child: GestureDetector(
                    onTap: () => viewModel.selectLocation(location.id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: EdgeInsets.all(isSelected ? 9 : 7),
                      decoration: BoxDecoration(
                        color: pinColor,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: isSelected ? 3 : 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.22),
                            blurRadius: isSelected ? 10 : 5,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Icon(
                        location.type.icon,
                        size: isSelected ? 20 : 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              );
            }),
            Positioned(
              left: AppSpacing.md,
              bottom: AppSpacing.md,
              right: AppSpacing.md,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Text(
                  'Tap a marker to inspect site details. Add MAPS_API_KEY to enable live Google Maps tiles.',
                  style: theme.textTheme.labelSmall,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AddPinDialog extends StatefulWidget {
  const _AddPinDialog();

  @override
  State<_AddPinDialog> createState() => _AddPinDialogState();
}

class _AddPinDialogState extends State<_AddPinDialog> {
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  ReliefSiteType _selectedType = ReliefSiteType.request;

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add field pin'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Site name',
                hintText: 'e.g. South Bridge Aid Point',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _addressController,
              decoration: const InputDecoration(
                labelText: 'Address / landmark',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: ReliefSiteType.values.map((type) {
                return ChoiceChip(
                  label: Text(type.label),
                  selected: _selectedType == type,
                  onSelected: (_) => setState(() => _selectedType = type),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop((
            name: _nameController.text.trim(),
            address: _addressController.text.trim(),
            type: _selectedType,
          )),
          child: const Text('Add pin'),
        ),
      ],
    );
  }
}

class _SelectedSiteCard extends StatelessWidget {
  const _SelectedSiteCard({
    required this.location,
    required this.tone,
    required this.accentColor,
  });

  final ReliefLocation location;
  final BadgeTone tone;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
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
                    color: accentColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(location.type.icon, color: accentColor, size: 20),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(location.name, style: theme.textTheme.titleMedium),
                      Text(
                        '${location.address} • ${location.coordinatesLabel}',
                        style: theme.textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
                StatusBadge(label: location.statusLabel, tone: tone),
              ],
            ),
            if (location.summary.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(location.summary, style: theme.textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}

class _OfflineMapGridPainter extends CustomPainter {
  const _OfflineMapGridPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..color = isDark ? const Color(0xFF132030) : const Color(0xFFE7EEF6);
    canvas.drawRect(Offset.zero & size, bgPaint);

    final riverPaint = Paint()
      ..color = isDark ? const Color(0xFF1B3A5C) : const Color(0xFFBBD7F4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22
      ..strokeCap = StrokeCap.round;

    final river = Path()
      ..moveTo(size.width * 0.12, 0)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.42,
        size.width * 0.86,
        size.height,
      );
    canvas.drawPath(river, riverPaint);

    final roadPaint = Paint()
      ..color = isDark ? const Color(0xFF233246) : const Color(0xFFD5DFEB)
      ..strokeWidth = 2;

    for (var i = 1; i < 6; i++) {
      final y = size.height * (i / 6);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), roadPaint);
      final x = size.width * (i / 6);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), roadPaint);
    }

    final highwayPaint = Paint()
      ..color = isDark ? const Color(0xFF334963) : Colors.white
      ..strokeWidth = 5;
    canvas.drawLine(
      Offset(0, size.height * 0.48),
      Offset(size.width, size.height * 0.34),
      highwayPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.38, 0),
      Offset(size.width * 0.56, size.height),
      highwayPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _OfflineMapGridPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
