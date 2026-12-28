import 'package:dropora/core/theme/app_colors.dart';
import 'package:dropora/core/theme/app_spacing.dart';
import 'package:dropora/data/models/emergency_info.dart';
import 'package:dropora/viewmodels/emergency_info_viewmodel.dart';
import 'package:dropora/views/widgets/empty_state_view.dart';
import 'package:dropora/views/widgets/section_header.dart';
import 'package:dropora/views/widgets/status_badge.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class EmergencyInfoScreen extends StatelessWidget {
  const EmergencyInfoScreen({
    super.key,
    required this.viewModel,
  });

  final EmergencyInfoViewModel viewModel;

  Future<void> _copyPhone(
    BuildContext context,
    EmergencyContact contact,
  ) async {
    await Clipboard.setData(ClipboardData(text: contact.phone));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text('Copied ${contact.name} (${contact.phone}).')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final contacts = viewModel.filteredContacts;
        final guidelines = viewModel.filteredGuidelines;
        final percent = (viewModel.readinessProgress * 100).round();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Emergency & Safety'),
            actions: [
              if (viewModel.completedStepCount > 0)
                TextButton(
                  onPressed: viewModel.resetChecklist,
                  child: const Text('Reset'),
                ),
            ],
          ),
          body: viewModel.isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    AppSpacing.xxl,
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
                                Container(
                                  padding: const EdgeInsets.all(AppSpacing.sm),
                                  decoration: BoxDecoration(
                                    color: AppColors.errorSoft,
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.md),
                                  ),
                                  child: const Icon(
                                    Icons.health_and_safety_outlined,
                                    color: AppColors.error,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Safety readiness checklist',
                                        style: theme.textTheme.titleMedium,
                                      ),
                                      Text(
                                        '${viewModel.completedStepCount} of ${viewModel.totalSteps} steps reviewed',
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                                StatusBadge(
                                  label: '$percent%',
                                  tone: percent == 100 &&
                                          viewModel.totalSteps > 0
                                      ? BadgeTone.success
                                      : BadgeTone.error,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(AppRadius.pill),
                              child: LinearProgressIndicator(
                                minHeight: 8,
                                value: viewModel.readinessProgress,
                                color: percent == 100
                                    ? AppColors.success
                                    : AppColors.error,
                                backgroundColor: scheme.surfaceContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    TextField(
                      onChanged: viewModel.setSearchQuery,
                      decoration: const InputDecoration(
                        hintText: 'Search hotlines or safety guidelines...',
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
                          selected: viewModel.categoryFilter == null,
                          onSelected: (_) => viewModel.setCategoryFilter(null),
                        ),
                        ...EmergencyCategory.values.map((category) {
                          return ChoiceChip(
                            label: Text(category.label),
                            selected: viewModel.categoryFilter == category,
                            onSelected: (_) =>
                                viewModel.setCategoryFilter(category),
                          );
                        }),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    if (contacts.isEmpty && guidelines.isEmpty)
                      EmptyStateView(
                        icon: Icons.search_off_outlined,
                        title: 'No matching safety info',
                        description:
                            'Try clearing your search or category filter.',
                        actionLabel: 'Clear filters',
                        onActionPressed: viewModel.clearFilters,
                      )
                    else ...[
                      if (contacts.isNotEmpty) ...[
                        const SectionHeader(
                          title: 'Emergency hotlines',
                          subtitle: 'Tap copy to save a number for quick dial',
                        ),
                        const SizedBox(height: AppSpacing.md),
                        ...contacts.map(
                          (contact) => Padding(
                            padding:
                                const EdgeInsets.only(bottom: AppSpacing.sm),
                            child: Card(
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: scheme.primaryContainer,
                                  foregroundColor: scheme.onPrimaryContainer,
                                  child: Icon(contact.category.icon, size: 20),
                                ),
                                title: Text(
                                  contact.name,
                                  style: theme.textTheme.titleMedium,
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(
                                      contact.description,
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    Wrap(
                                      spacing: AppSpacing.sm,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Text(
                                          contact.phone,
                                          style: theme.textTheme.labelLarge
                                              ?.copyWith(color: scheme.primary),
                                        ),
                                        if (contact.is24x7)
                                          const StatusBadge(
                                            label: '24/7',
                                            tone: BadgeTone.success,
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                                trailing: IconButton(
                                  tooltip: 'Copy ${contact.name}',
                                  icon: const Icon(Icons.copy_outlined),
                                  onPressed: () => _copyPhone(context, contact),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                      ],
                      if (guidelines.isNotEmpty) ...[
                        const SectionHeader(
                          title: 'Safety guidelines',
                          subtitle: 'Check off actions as your team prepares',
                        ),
                        const SizedBox(height: AppSpacing.md),
                        ...guidelines.map(
                          (guideline) => Padding(
                            padding:
                                const EdgeInsets.only(bottom: AppSpacing.md),
                            child: _GuidelineCard(
                              guideline: guideline,
                              viewModel: viewModel,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
        );
      },
    );
  }
}

class _GuidelineCard extends StatelessWidget {
  const _GuidelineCard({
    required this.guideline,
    required this.viewModel,
  });

  final SafetyGuideline guideline;
  final EmergencyInfoViewModel viewModel;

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
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(
                    guideline.category.icon,
                    color: scheme.onSecondaryContainer,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        guideline.title,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        guideline.summary,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                if (guideline.isCritical)
                  const StatusBadge(
                    label: 'Critical',
                    tone: BadgeTone.error,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.xs),
            ...List.generate(guideline.steps.length, (index) {
              final step = guideline.steps[index];
              final checked = viewModel.isStepCompleted(guideline.id, index);
              return CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                controlAffinity: ListTileControlAffinity.leading,
                value: checked,
                onChanged: (_) => viewModel.toggleStep(guideline.id, index),
                title: Text(
                  step,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    decoration: checked ? TextDecoration.lineThrough : null,
                    color: checked
                        ? scheme.onSurfaceVariant
                        : scheme.onSurface,
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
