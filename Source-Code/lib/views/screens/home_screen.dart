import 'package:dropora/core/constants/app_constants.dart';
import 'package:dropora/core/localization/app_localizations.dart';
import 'package:dropora/core/routes/app_routes.dart';
import 'package:dropora/core/theme/app_colors.dart';
import 'package:dropora/core/theme/app_spacing.dart';
import 'package:dropora/data/models/user_role.dart';
import 'package:dropora/viewmodels/auth_viewmodel.dart';
import 'package:dropora/viewmodels/delivery_tracking_viewmodel.dart';
import 'package:dropora/viewmodels/emergency_info_viewmodel.dart';
import 'package:dropora/viewmodels/home_viewmodel.dart';
import 'package:dropora/viewmodels/inventory_viewmodel.dart';
import 'package:dropora/viewmodels/offline_sync_viewmodel.dart';
import 'package:dropora/viewmodels/profile_viewmodel.dart';
import 'package:dropora/viewmodels/relief_map_viewmodel.dart';
import 'package:dropora/viewmodels/relief_request_viewmodel.dart';
import 'package:dropora/viewmodels/reports_viewmodel.dart';
import 'package:dropora/viewmodels/settings_viewmodel.dart';
import 'package:dropora/viewmodels/volunteer_viewmodel.dart';
import 'package:dropora/views/screens/inventory_screen.dart';
import 'package:dropora/views/screens/profile_screen.dart';
import 'package:dropora/views/screens/relief_requests_screen.dart';
import 'package:dropora/views/widgets/add_item_sheet.dart';
import 'package:dropora/views/widgets/app_text_field.dart';
import 'package:dropora/views/widgets/drop_item_card.dart';
import 'package:dropora/views/widgets/dropora_logo.dart';
import 'package:dropora/views/widgets/empty_state_view.dart';
import 'package:dropora/views/widgets/metric_stat_card.dart';
import 'package:dropora/views/widgets/primary_button.dart';
import 'package:dropora/views/widgets/section_header.dart';
import 'package:dropora/views/widgets/status_badge.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.viewModel,
    this.authViewModel,
    this.profileViewModel,
    this.reliefRequestViewModel,
    this.inventoryViewModel,
    this.volunteerViewModel,
    this.reliefMapViewModel,
    this.deliveryTrackingViewModel,
    this.emergencyInfoViewModel,
    this.reportsViewModel,
    this.offlineSyncViewModel,
    this.settingsViewModel,
  });

  final HomeViewModel viewModel;
  final AuthViewModel? authViewModel;
  final ProfileViewModel? profileViewModel;
  final ReliefRequestViewModel? reliefRequestViewModel;
  final InventoryViewModel? inventoryViewModel;
  final VolunteerViewModel? volunteerViewModel;
  final ReliefMapViewModel? reliefMapViewModel;
  final DeliveryTrackingViewModel? deliveryTrackingViewModel;
  final EmergencyInfoViewModel? emergencyInfoViewModel;
  final ReportsViewModel? reportsViewModel;
  final OfflineSyncViewModel? offlineSyncViewModel;
  final SettingsViewModel? settingsViewModel;

  BadgeTone _roleTone(UserRole role) {
    return switch (role) {
      UserRole.admin => BadgeTone.warning,
      UserRole.member => BadgeTone.success,
      UserRole.guest => BadgeTone.neutral,
    };
  }

  Future<void> _openAddItemSheet(BuildContext context) async {
    final result = await AddItemSheet.show(context);
    if (result == null) return;
    await viewModel.addItem(
      title: result.title,
      description: result.description,
      category: result.category,
      priority: result.priority,
    );
  }

  String _greetingName() {
    final name = authViewModel?.currentUser?.fullName.trim();
    if (name == null || name.isEmpty) return 'Guest';
    return name.split(RegExp(r'\s+')).first;
  }

  @override
  Widget build(BuildContext context) {
    final listenable = authViewModel != null
        ? Listenable.merge([viewModel, authViewModel!])
        : viewModel;

    return ListenableBuilder(
      listenable: listenable,
      builder: (context, _) {
        final role = authViewModel?.currentRole ?? UserRole.member;
        final canCreate = role.canCreateItems;
        final canDelete = role.canDeleteItems;

        final l10n = AppLocalizations.of(context);
        final tabs = <({Widget body, NavigationDestination destination})>[
          (
            body: _buildDashboardTab(context, role, canCreate, canDelete),
            destination: NavigationDestination(
              icon: const Icon(Icons.dashboard_outlined),
              selectedIcon: const Icon(Icons.dashboard),
              label: l10n.navHome,
            ),
          ),
          if (reliefRequestViewModel != null)
            (
              body: ReliefRequestsScreen(
                viewModel: reliefRequestViewModel!,
                authViewModel: authViewModel,
                showAppBar: false,
              ),
              destination: NavigationDestination(
                icon: const Icon(Icons.volunteer_activism_outlined),
                selectedIcon: const Icon(Icons.volunteer_activism),
                label: l10n.navRelief,
              ),
            ),
          if (inventoryViewModel != null)
            (
              body: InventoryScreen(
                viewModel: inventoryViewModel!,
                authViewModel: authViewModel,
                showAppBar: false,
              ),
              destination: NavigationDestination(
                icon: const Icon(Icons.inventory_2_outlined),
                selectedIcon: const Icon(Icons.inventory_2),
                label: l10n.navInventory,
              ),
            ),
          (
            body: _buildWorkspaceTab(context),
            destination: NavigationDestination(
              icon: const Icon(Icons.palette_outlined),
              selectedIcon: const Icon(Icons.palette),
              label: l10n.navUiKit,
            ),
          ),
          if (profileViewModel != null)
            (
              body: ProfileScreen(
                viewModel: profileViewModel!,
                showAppBar: false,
              ),
              destination: NavigationDestination(
                icon: const Icon(Icons.person_outline),
                selectedIcon: const Icon(Icons.person),
                label: l10n.navProfile,
              ),
            ),
        ];
        final activeIndex = viewModel.selectedTabIndex.clamp(0, tabs.length - 1);

        return Scaffold(
          appBar: AppBar(
            title: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                DroporaLogo(size: 28),
                SizedBox(width: AppSpacing.sm),
                Text(AppConstants.appName),
              ],
            ),
            actions: [
              if (emergencyInfoViewModel != null)
                IconButton(
                  tooltip: 'Emergency info',
                  icon: const Icon(Icons.health_and_safety_outlined),
                  onPressed: () {
                    Navigator.of(context).pushNamed(AppRoutes.emergencyInfo);
                  },
                ),
              if (reliefMapViewModel != null)
                IconButton(
                  tooltip: 'Relief map',
                  icon: const Icon(Icons.map_outlined),
                  onPressed: () {
                    Navigator.of(context).pushNamed(AppRoutes.map);
                  },
                ),
              if (volunteerViewModel != null)
                IconButton(
                  tooltip: 'Volunteers',
                  icon: const Icon(Icons.groups_outlined),
                  onPressed: () {
                    Navigator.of(context).pushNamed(AppRoutes.volunteers);
                  },
                ),
              Padding(
                padding: EdgeInsets.only(
                  right: authViewModel != null ? AppSpacing.xs : AppSpacing.lg,
                ),
                child: Center(
                  child: StatusBadge(
                    label: authViewModel != null ? role.label : 'M3 Theme',
                    tone: authViewModel != null
                        ? _roleTone(role)
                        : BadgeTone.info,
                  ),
                ),
              ),
              if (authViewModel != null)
                IconButton(
                  tooltip: authViewModel!.isAuthenticated
                      ? 'Sign out'
                      : 'Sign in',
                  icon: Icon(
                    authViewModel!.isAuthenticated
                        ? Icons.logout_rounded
                        : Icons.login_rounded,
                  ),
                  onPressed: () async {
                    await authViewModel!.signOut();
                    if (context.mounted) {
                      Navigator.of(context).pushNamedAndRemoveUntil(
                        AppRoutes.login,
                        (route) => false,
                      );
                    }
                  },
                ),
            ],
          ),
          body: viewModel.isLoading
              ? const Center(child: CircularProgressIndicator())
              : tabs[activeIndex].body,
          floatingActionButton: activeIndex == 0 && canCreate
              ? FloatingActionButton(
                  onPressed: () => _openAddItemSheet(context),
                  tooltip: 'Add item',
                  child: const Icon(Icons.add),
                )
              : null,
          bottomNavigationBar: NavigationBar(
            selectedIndex: activeIndex,
            onDestinationSelected: viewModel.selectTab,
            destinations: tabs.map((tab) => tab.destination).toList(),
          ),
        );
      },
    );
  }

  Widget _buildDashboardTab(
    BuildContext context,
    UserRole role,
    bool canCreate,
    bool canDelete,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final filtered = viewModel.filteredItems;
    final percent = (viewModel.completionRate * 100).round();

    return ListView(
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.welcomeGreeting(_greetingName()),
                            style: theme.textTheme.headlineMedium,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            role.description,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    StatusBadge(
                      label: '$percent%',
                      tone: percent == 100 && viewModel.totalCount > 0
                          ? BadgeTone.success
                          : BadgeTone.info,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Workspace progress',
                      style: theme.textTheme.labelLarge,
                    ),
                    Text(
                      '${viewModel.completedCount} of ${viewModel.totalCount} done',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: LinearProgressIndicator(
                    minHeight: 8,
                    value: viewModel.completionRate,
                    backgroundColor: scheme.surfaceContainer,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(
              child: MetricStatCard(
                label: 'Total',
                value: '${viewModel.totalCount}',
                icon: Icons.layers_outlined,
                accentColor: scheme.primary,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: MetricStatCard(
                label: 'Active',
                value: '${viewModel.activeCount}',
                icon: Icons.timelapse_outlined,
                accentColor: AppColors.warning,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: MetricStatCard(
                label: 'Done',
                value: '${viewModel.completedCount}',
                icon: Icons.check_circle_outline,
                accentColor: AppColors.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        if (volunteerViewModel != null) ...[
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: scheme.primaryContainer,
                foregroundColor: scheme.onPrimaryContainer,
                child: const Icon(Icons.groups_outlined),
              ),
              title: Text(
                'Volunteer team',
                style: theme.textTheme.titleMedium,
              ),
              subtitle: Text(
                '${volunteerViewModel!.availableCount} available • ${volunteerViewModel!.assignedCount} assigned',
                style: theme.textTheme.bodyMedium,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).pushNamed(AppRoutes.volunteers);
              },
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (deliveryTrackingViewModel != null) ...[
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: scheme.secondaryContainer,
                foregroundColor: scheme.onSecondaryContainer,
                child: const Icon(Icons.local_shipping_outlined),
              ),
              title: Text(
                'Delivery tracking',
                style: theme.textTheme.titleMedium,
              ),
              subtitle: Text(
                '${deliveryTrackingViewModel!.activeCount} active • ${deliveryTrackingViewModel!.delayedCount} delayed',
                style: theme.textTheme.bodyMedium,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).pushNamed(AppRoutes.deliveryTracking);
              },
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (emergencyInfoViewModel != null) ...[
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.errorSoft,
                foregroundColor: AppColors.error,
                child: const Icon(Icons.health_and_safety_outlined),
              ),
              title: Text(
                'Emergency & safety',
                style: theme.textTheme.titleMedium,
              ),
              subtitle: Text(
                '${emergencyInfoViewModel!.contacts.length} hotlines • ${emergencyInfoViewModel!.guidelines.length} safety guides',
                style: theme.textTheme.bodyMedium,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).pushNamed(AppRoutes.emergencyInfo);
              },
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (reportsViewModel != null) ...[
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: scheme.primaryContainer,
                foregroundColor: scheme.onPrimaryContainer,
                child: const Icon(Icons.bar_chart_outlined),
              ),
              title: Text(
                'Reports & analytics',
                style: theme.textTheme.titleMedium,
              ),
              subtitle: Text(
                '${reportsViewModel!.summary.onTimePercent}% on-time • ${reportsViewModel!.summary.totalUnitsDelivered} units delivered',
                style: theme.textTheme.bodyMedium,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).pushNamed(AppRoutes.reports);
              },
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (offlineSyncViewModel != null) ...[
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: offlineSyncViewModel!.isOnline
                    ? AppColors.successSoft
                    : AppColors.warningSoft,
                foregroundColor: offlineSyncViewModel!.isOnline
                    ? AppColors.success
                    : AppColors.warning,
                child: Icon(
                  offlineSyncViewModel!.isOnline
                      ? Icons.cloud_done_outlined
                      : Icons.cloud_off_outlined,
                ),
              ),
              title: Text(
                'Offline storage & sync',
                style: theme.textTheme.titleMedium,
              ),
              subtitle: Text(
                '${offlineSyncViewModel!.unsyncedCount} queued • ${offlineSyncViewModel!.isOnline ? 'Online' : 'Offline'}',
                style: theme.textTheme.bodyMedium,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).pushNamed(AppRoutes.offlineSync);
              },
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (settingsViewModel != null) ...[
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: scheme.secondaryContainer,
                foregroundColor: scheme.onSecondaryContainer,
                child: const Icon(Icons.translate_outlined),
              ),
              title: Text(
                l10n.languageAndAccessibility,
                style: theme.textTheme.titleMedium,
              ),
              subtitle: Text(
                '${settingsViewModel!.locale.languageCode == 'ta' ? 'தமிழ்' : 'English'} • ${(settingsViewModel!.textScaleFactor * 100).round()}% text${settingsViewModel!.highContrast ? ' • High contrast' : ''}',
                style: theme.textTheme.bodyMedium,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context)
                    .pushNamed(AppRoutes.accessibilitySettings);
              },
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        SectionHeader(
          title: 'Workspace items',
          subtitle: canCreate
              ? 'Search, filter, and track your drops'
              : 'Read-only Guest preview',
          actionLabel:
              canDelete && viewModel.completedCount > 0 ? 'Clear done' : null,
          onActionPressed: canDelete && viewModel.completedCount > 0
              ? () => viewModel.clearCompleted()
              : null,
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          onChanged: viewModel.setSearchQuery,
          decoration: const InputDecoration(
            hintText: 'Search by title, note, or category...',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          children: ItemFilter.values.map((filter) {
            return ChoiceChip(
              label: Text(filter.label),
              selected: viewModel.activeFilter == filter,
              onSelected: (_) => viewModel.setFilter(filter),
            );
          }).toList(),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (viewModel.totalCount == 0)
          EmptyStateView(
            icon: Icons.layers_outlined,
            title: 'Ready to build',
            description: canCreate
                ? 'Dropora MVVM architecture ready.\nTap + to add an item.'
                : 'Read-only Guest mode.\nSwitch role in Profile to add items.',
            actionLabel: canCreate ? 'Add item' : null,
            onActionPressed:
                canCreate ? () => _openAddItemSheet(context) : null,
          )
        else if (filtered.isEmpty)
          EmptyStateView(
            icon: Icons.filter_list_off_outlined,
            title: 'No matching items',
            description: 'Try adjusting your search or status filter.',
            actionLabel: 'Clear filters',
            onActionPressed: viewModel.clearFilters,
          )
        else
          ...filtered.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: DropItemCard(
                item: item,
                onToggle: () => viewModel.toggleItem(item.id),
                onDelete: canDelete ? () => viewModel.deleteItem(item.id) : null,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildWorkspaceTab(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        const SectionHeader(
          title: 'Typography',
          subtitle: 'Shared Dropora Material 3 text scale',
        ),
        const SizedBox(height: AppSpacing.md),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Headline Medium', style: textTheme.headlineMedium),
                const SizedBox(height: AppSpacing.xs),
                Text('Title Large', style: textTheme.titleLarge),
                const SizedBox(height: AppSpacing.xs),
                Text('Title Medium', style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text('Body Large — primary readable copy.',
                    style: textTheme.bodyLarge),
                const SizedBox(height: AppSpacing.xs),
                Text('Body Medium — supporting secondary copy.',
                    style: textTheme.bodyMedium),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        const SectionHeader(
          title: 'Status badges',
          subtitle: 'Semantic feedback pills',
        ),
        const SizedBox(height: AppSpacing.md),
        const Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            StatusBadge(label: 'Neutral', tone: BadgeTone.neutral),
            StatusBadge(label: 'Info', tone: BadgeTone.info),
            StatusBadge(label: 'Success', tone: BadgeTone.success),
            StatusBadge(label: 'Warning', tone: BadgeTone.warning),
            StatusBadge(label: 'Error', tone: BadgeTone.error),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        const SectionHeader(
          title: 'Inputs & buttons',
          subtitle: 'Reusable form controls',
        ),
        const SizedBox(height: AppSpacing.md),
        const AppTextField(
          label: 'Workspace note',
          hintText: 'Write a quick note...',
          prefixIcon: Icons.edit_outlined,
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(
              child: PrimaryButton(
                label: 'Primary',
                icon: Icons.check,
                onPressed: () {},
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: PrimaryButton(
                label: 'Outlined',
                variant: ButtonVariant.outlined,
                onPressed: () {},
              ),
            ),
          ],
        ),
      ],
    );
  }
}
