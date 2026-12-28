import 'package:dropora/core/constants/app_constants.dart';
import 'package:dropora/core/routes/app_routes.dart';
import 'package:dropora/core/theme/app_spacing.dart';
import 'package:dropora/data/models/drop_item.dart';
import 'package:dropora/data/models/user_role.dart';
import 'package:dropora/viewmodels/auth_viewmodel.dart';
import 'package:dropora/viewmodels/home_viewmodel.dart';
import 'package:dropora/viewmodels/profile_viewmodel.dart';
import 'package:dropora/views/screens/profile_screen.dart';
import 'package:dropora/views/widgets/app_text_field.dart';
import 'package:dropora/views/widgets/drop_item_card.dart';
import 'package:dropora/views/widgets/dropora_logo.dart';
import 'package:dropora/views/widgets/empty_state_view.dart';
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
  });

  final HomeViewModel viewModel;
  final AuthViewModel? authViewModel;
  final ProfileViewModel? profileViewModel;

  BadgeTone _roleTone(UserRole role) {
    return switch (role) {
      UserRole.admin => BadgeTone.warning,
      UserRole.member => BadgeTone.success,
      UserRole.guest => BadgeTone.neutral,
    };
  }

  @override
  Widget build(BuildContext context) {
    final listenable = authViewModel != null
        ? Listenable.merge([viewModel, authViewModel!])
        : viewModel;

    return ListenableBuilder(
      listenable: listenable,
      builder: (context, _) {
        final items = viewModel.items;
        final role = authViewModel?.currentRole ?? UserRole.member;
        final canCreate = role.canCreateItems;
        final canDelete = role.canDeleteItems;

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
              : switch (viewModel.selectedTabIndex) {
                  0 => _buildHomeTab(items, canCreate, canDelete),
                  1 => _buildWorkspaceTab(context),
                  _ => profileViewModel != null
                      ? ProfileScreen(
                          viewModel: profileViewModel!,
                          showAppBar: false,
                        )
                      : const Center(
                          child: Text('Profile view unavailable.'),
                        ),
                },
          floatingActionButton: viewModel.selectedTabIndex == 0 && canCreate
              ? FloatingActionButton(
                  onPressed: () => _addSampleItem(items.length + 1),
                  tooltip: 'Add item',
                  child: const Icon(Icons.add),
                )
              : null,
          bottomNavigationBar: NavigationBar(
            selectedIndex: viewModel.selectedTabIndex,
            onDestinationSelected: viewModel.selectTab,
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home',
              ),
              const NavigationDestination(
                icon: Icon(Icons.palette_outlined),
                selectedIcon: Icon(Icons.palette),
                label: 'UI Kit',
              ),
              if (profileViewModel != null)
                const NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'Profile',
                ),
            ],
          ),
        );
      },
    );
  }

  void _addSampleItem(int nextNumber) {
    viewModel.addItem(
      title: 'Item $nextNumber',
      description: 'Created via HomeViewModel',
    );
  }

  Widget _buildHomeTab(List<DropItem> items, bool canCreate, bool canDelete) {
    if (items.isEmpty) {
      return EmptyStateView(
        icon: Icons.layers_outlined,
        title: 'Ready to build',
        description: canCreate
            ? 'Dropora MVVM architecture ready.\nTap + to add an item.'
            : 'Read-only Guest mode.\nSwitch role in Profile to add items.',
        actionLabel: canCreate ? 'Add sample item' : null,
        onActionPressed: canCreate ? () => _addSampleItem(1) : null,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: items.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) {
        if (index == 0) {
          final doneCount = items.where((item) => item.isCompleted).length;
          return SectionHeader(
            title: 'Workspace items',
            subtitle: '$doneCount of ${items.length} completed',
          );
        }
        final item = items[index - 1];
        return DropItemCard(
          item: item,
          onToggle: () => viewModel.toggleItem(item.id),
          onDelete: canDelete ? () => viewModel.deleteItem(item.id) : null,
        );
      },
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
