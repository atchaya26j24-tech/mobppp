import 'package:dropora/core/routes/app_routes.dart';
import 'package:dropora/core/theme/app_colors.dart';
import 'package:dropora/core/theme/app_spacing.dart';
import 'package:dropora/data/models/user_role.dart';
import 'package:dropora/viewmodels/profile_viewmodel.dart';
import 'package:dropora/views/widgets/app_text_field.dart';
import 'package:dropora/views/widgets/primary_button.dart';
import 'package:dropora/views/widgets/section_header.dart';
import 'package:dropora/views/widgets/status_badge.dart';
import 'package:material_ui/material_ui.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.viewModel,
    this.showAppBar = true,
  });

  final ProfileViewModel viewModel;
  final bool showAppBar;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _bioController = TextEditingController();
  String? _syncedUserId;

  @override
  void initState() {
    super.initState();
    _syncControllers();
    widget.viewModel.addListener(_syncControllers);
  }

  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewModel != widget.viewModel) {
      oldWidget.viewModel.removeListener(_syncControllers);
      widget.viewModel.addListener(_syncControllers);
      _syncedUserId = null;
      _syncControllers();
    }
  }

  void _syncControllers() {
    final user = widget.viewModel.user;
    if (user?.id != _syncedUserId) {
      _syncedUserId = user?.id;
      _nameController.text = user?.fullName ?? '';
      _phoneController.text = user?.phone ?? '';
      _bioController.text = user?.bio ?? '';
    }
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_syncControllers);
    _nameController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  BadgeTone _roleTone(UserRole role) {
    return switch (role) {
      UserRole.admin => BadgeTone.warning,
      UserRole.member => BadgeTone.success,
      UserRole.guest => BadgeTone.neutral,
    };
  }

  Future<void> _save() async {
    await widget.viewModel.saveProfile(
      fullName: _nameController.text,
      phone: _phoneController.text,
      bio: _bioController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final body = ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        final user = vm.user;
        final role = vm.role;

        return ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: scheme.primaryContainer,
                      foregroundColor: scheme.onPrimaryContainer,
                      child: Text(
                        user?.initials ?? 'G',
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.fullName ?? 'Guest User',
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            user?.email ?? 'Read-only preview session',
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          StatusBadge(
                            label: role.label,
                            tone: _roleTone(role),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            const SectionHeader(
              title: 'Role & Access Control',
              subtitle: 'Switch roles to preview RBAC permissions',
            ),
            const SizedBox(height: AppSpacing.md),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SegmentedButton<UserRole>(
                      segments: const [
                        ButtonSegment(
                          value: UserRole.guest,
                          label: Text('Guest'),
                        ),
                        ButtonSegment(
                          value: UserRole.member,
                          label: Text('Member'),
                        ),
                        ButtonSegment(
                          value: UserRole.admin,
                          label: Text('Admin'),
                        ),
                      ],
                      selected: {role},
                      onSelectionChanged: (selection) {
                        vm.switchRole(selection.first);
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(role.description, style: theme.textTheme.bodyMedium),
                    const SizedBox(height: AppSpacing.lg),
                    _PermissionRow(
                      label: 'Create workspace items',
                      allowed: vm.canCreateItems,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _PermissionRow(
                      label: 'Edit profile details',
                      allowed: vm.canEditProfile,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _PermissionRow(
                      label: 'Delete workspace items',
                      allowed: vm.canDeleteItems,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _PermissionRow(
                      label: 'Manage workspace roles',
                      allowed: vm.canManageRoles,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            const SectionHeader(
              title: 'Profile details',
              subtitle: 'Update your account information',
            ),
            const SizedBox(height: AppSpacing.md),
            if (vm.errorMessage != null) ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color:
                      isDark ? const Color(0xFF7F1D1D) : AppColors.errorSoft,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Text(
                  vm.errorMessage!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isDark ? const Color(0xFFFCA5A5) : AppColors.error,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            if (vm.statusMessage != null) ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color:
                      isDark ? const Color(0xFF14532D) : AppColors.successSoft,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Text(
                  vm.statusMessage!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color:
                        isDark ? const Color(0xFF86EFAC) : AppColors.success,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppTextField(
                      label: 'Full name',
                      hintText: 'Your display name',
                      controller: _nameController,
                      prefixIcon: Icons.person_outline,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: 'Phone',
                      hintText: 'Optional contact number',
                      controller: _phoneController,
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: 'Bio',
                      hintText: 'Short note about your role',
                      controller: _bioController,
                      prefixIcon: Icons.notes_outlined,
                      maxLines: 2,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    PrimaryButton(
                      label: 'Save profile',
                      icon: Icons.save_outlined,
                      fullWidth: true,
                      isLoading: vm.isSaving,
                      onPressed: vm.canEditProfile ? _save : null,
                    ),
                    if (!vm.canEditProfile) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Sign in with a Member or Admin account to save profile edits.',
                        style: theme.textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const SectionHeader(
              title: 'Security & privacy',
              subtitle: 'Active local protections in this build',
            ),
            const SizedBox(height: AppSpacing.md),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  children: [
                    _PermissionRow(
                      label: 'Salted SHA-256 local auth',
                      allowed: true,
                    ),
                    SizedBox(height: AppSpacing.sm),
                    _PermissionRow(
                      label: 'CSV formula injection guard',
                      allowed: true,
                    ),
                    SizedBox(height: AppSpacing.sm),
                    _PermissionRow(
                      label: 'Cleartext HTTP blocked (Android)',
                      allowed: true,
                    ),
                    SizedBox(height: AppSpacing.sm),
                    _PermissionRow(
                      label: 'Failed-attempt brute-force lockout',
                      allowed: true,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: vm.isAuthenticated ? 'Sign out' : 'Sign in',
              icon: vm.isAuthenticated
                  ? Icons.logout_rounded
                  : Icons.login_rounded,
              variant: ButtonVariant.outlined,
              fullWidth: true,
              onPressed: () async {
                await vm.authViewModel.signOut();
                if (context.mounted) {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    AppRoutes.login,
                    (route) => false,
                  );
                }
              },
            ),
          ],
        );
      },
    );

    if (!widget.showAppBar) return body;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Access')),
      body: body,
    );
  }
}

class _PermissionRow extends StatelessWidget {
  const _PermissionRow({
    required this.label,
    required this.allowed,
  });

  final String label;
  final bool allowed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
        ),
        StatusBadge(
          label: allowed ? 'Allowed' : 'Restricted',
          tone: allowed ? BadgeTone.success : BadgeTone.error,
        ),
      ],
    );
  }
}
