import 'package:dropora/core/theme/app_colors.dart';
import 'package:dropora/core/theme/app_spacing.dart';
import 'package:dropora/data/models/user_role.dart';
import 'package:dropora/data/models/volunteer.dart';
import 'package:dropora/viewmodels/auth_viewmodel.dart';
import 'package:dropora/viewmodels/volunteer_viewmodel.dart';
import 'package:dropora/views/widgets/add_volunteer_sheet.dart';
import 'package:dropora/views/widgets/empty_state_view.dart';
import 'package:dropora/views/widgets/metric_stat_card.dart';
import 'package:dropora/views/widgets/section_header.dart';
import 'package:dropora/views/widgets/volunteer_card.dart';
import 'package:material_ui/material_ui.dart';

class VolunteersScreen extends StatelessWidget {
  const VolunteersScreen({
    super.key,
    required this.viewModel,
    this.authViewModel,
    this.showAppBar = true,
  });

  final VolunteerViewModel viewModel;
  final AuthViewModel? authViewModel;
  final bool showAppBar;

  Future<void> _openAddSheet(BuildContext context) async {
    final input = await AddVolunteerSheet.show(context);
    if (input == null) return;
    await viewModel.addVolunteer(
      fullName: input.fullName,
      phone: input.phone,
      skill: input.skill,
      assignedZone: input.assignedZone,
      status: input.status,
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
        final canEdit = role.canCreateItems;
        final canManage = role.canDeleteItems;
        final filtered = viewModel.filteredVolunteers;

        if (viewModel.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          children: [
            Row(
              children: [
                Expanded(
                  child: MetricStatCard(
                    label: 'Total',
                    value: '${viewModel.totalCount}',
                    icon: Icons.groups_outlined,
                    accentColor: scheme.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: MetricStatCard(
                    label: 'Available',
                    value: '${viewModel.availableCount}',
                    icon: Icons.check_circle_outline,
                    accentColor: AppColors.success,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: MetricStatCard(
                    label: 'Assigned',
                    value: '${viewModel.assignedCount}',
                    icon: Icons.assignment_ind_outlined,
                    accentColor: AppColors.warning,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            SectionHeader(
              title: 'Volunteer roster',
              subtitle: canManage
                  ? 'Admin access: assign, log missions, or remove'
                  : canEdit
                      ? 'Track availability and relief zone assignments'
                      : 'Read-only Guest preview',
              actionLabel: canEdit ? 'New volunteer' : null,
              onActionPressed: canEdit ? () => _openAddSheet(context) : null,
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              onChanged: viewModel.setSearchQuery,
              decoration: const InputDecoration(
                hintText: 'Search by name, skill, or relief zone...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: viewModel.statusFilter == null,
                  onSelected: (_) => viewModel.setStatusFilter(null),
                ),
                ...VolunteerStatus.values.map((status) {
                  return ChoiceChip(
                    label: Text(status.label),
                    selected: viewModel.statusFilter == status,
                    onSelected: (_) => viewModel.setStatusFilter(status),
                  );
                }),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            if (filtered.isEmpty)
              EmptyStateView(
                icon: Icons.groups_outlined,
                title: 'No volunteers found',
                description: viewModel.totalCount == 0
                    ? 'Add your first volunteer to start coordinating teams.'
                    : 'Try clearing your search or status filter.',
                actionLabel: viewModel.totalCount == 0 && canEdit
                    ? 'New volunteer'
                    : 'Clear filters',
                onActionPressed: viewModel.totalCount == 0 && canEdit
                    ? () => _openAddSheet(context)
                    : viewModel.clearFilters,
              )
            else
              ...filtered.map(
                (volunteer) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: VolunteerCard(
                    volunteer: volunteer,
                    canEdit: canEdit,
                    canManage: canManage,
                    onUpdateStatus: canEdit
                        ? (status) =>
                            viewModel.updateStatus(volunteer.id, status)
                        : null,
                    onLogMission: canManage
                        ? () => viewModel.logCompletedMission(volunteer.id)
                        : null,
                    onDelete: canManage
                        ? () => viewModel.deleteVolunteer(volunteer.id)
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
      appBar: AppBar(title: const Text('Volunteers')),
      body: content,
    );
  }
}
