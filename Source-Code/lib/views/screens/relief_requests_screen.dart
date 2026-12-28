import 'package:dropora/core/theme/app_colors.dart';
import 'package:dropora/core/theme/app_spacing.dart';
import 'package:dropora/data/models/relief_request.dart';
import 'package:dropora/data/models/user_role.dart';
import 'package:dropora/viewmodels/auth_viewmodel.dart';
import 'package:dropora/viewmodels/relief_request_viewmodel.dart';
import 'package:dropora/views/widgets/create_relief_request_sheet.dart';
import 'package:dropora/views/widgets/empty_state_view.dart';
import 'package:dropora/views/widgets/metric_stat_card.dart';
import 'package:dropora/views/widgets/relief_request_card.dart';
import 'package:dropora/views/widgets/section_header.dart';
import 'package:material_ui/material_ui.dart';

class ReliefRequestsScreen extends StatelessWidget {
  const ReliefRequestsScreen({
    super.key,
    required this.viewModel,
    this.authViewModel,
    this.showAppBar = true,
  });

  final ReliefRequestViewModel viewModel;
  final AuthViewModel? authViewModel;
  final bool showAppBar;

  Future<void> _openCreateSheet(BuildContext context) async {
    final input = await CreateReliefRequestSheet.show(context);
    if (input == null) return;
    final requesterName =
        authViewModel?.currentUser?.fullName ?? 'Community Member';
    await viewModel.createRequest(
      title: input.title,
      description: input.description,
      location: input.location,
      requesterName: requesterName,
      beneficiariesCount: input.beneficiariesCount,
      category: input.category,
      urgency: input.urgency,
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
        final canCreate = role.canCreateItems;
        final canManage = role.canDeleteItems;
        final filtered = viewModel.filteredRequests;

        if (viewModel.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            96,
          ),
          children: [
            Row(
              children: [
                Expanded(
                  child: MetricStatCard(
                    label: 'Pending',
                    value: '${viewModel.pendingCount}',
                    icon: Icons.hourglass_bottom_outlined,
                    accentColor: AppColors.warning,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: MetricStatCard(
                    label: 'Active',
                    value: '${viewModel.inProgressCount}',
                    icon: Icons.local_shipping_outlined,
                    accentColor: scheme.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: MetricStatCard(
                    label: 'People',
                    value: '${viewModel.totalBeneficiaries}',
                    icon: Icons.groups_outlined,
                    accentColor: AppColors.success,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            SectionHeader(
              title: 'Relief requests',
              subtitle: canManage
                  ? 'Admin review: update status or remove requests'
                  : canCreate
                      ? 'Submit and track urgent community needs'
                      : 'Read-only Guest preview',
              actionLabel: canCreate ? 'New request' : null,
              onActionPressed:
                  canCreate ? () => _openCreateSheet(context) : null,
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              onChanged: viewModel.setSearchQuery,
              decoration: const InputDecoration(
                hintText: 'Search by need, location, or category...',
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
                ...ReliefStatus.values.map((status) {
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
                icon: Icons.volunteer_activism_outlined,
                title: 'No relief requests found',
                description: viewModel.totalCount == 0
                    ? 'Create the first relief request to coordinate aid.'
                    : 'Try clearing your search or status filter.',
                actionLabel:
                    viewModel.totalCount == 0 && canCreate
                        ? 'New request'
                        : 'Clear filters',
                onActionPressed: viewModel.totalCount == 0 && canCreate
                    ? () => _openCreateSheet(context)
                    : viewModel.clearFilters,
              )
            else
              ...filtered.map(
                (request) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: ReliefRequestCard(
                    request: request,
                    canManage: canManage,
                    onUpdateStatus: canManage
                        ? (status) =>
                            viewModel.updateStatus(request.id, status)
                        : null,
                    onDelete: canManage
                        ? () => viewModel.deleteRequest(request.id)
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
      appBar: AppBar(title: const Text('Relief Requests')),
      body: content,
    );
  }
}
