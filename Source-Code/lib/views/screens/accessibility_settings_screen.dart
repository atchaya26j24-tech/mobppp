import 'package:dropora/core/localization/app_localizations.dart';
import 'package:dropora/core/theme/app_spacing.dart';
import 'package:dropora/viewmodels/settings_viewmodel.dart';
import 'package:dropora/views/widgets/primary_button.dart';
import 'package:dropora/views/widgets/section_header.dart';
import 'package:dropora/views/widgets/status_badge.dart';
import 'package:material_ui/material_ui.dart';

class AccessibilitySettingsScreen extends StatelessWidget {
  const AccessibilitySettingsScreen({
    super.key,
    required this.viewModel,
  });

  final SettingsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.settingsTitle),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.xxl,
            ),
            children: [
              SectionHeader(
                title: l10n.languageSectionTitle,
                subtitle: l10n.languageSectionSubtitle,
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SegmentedButton<String>(
                        segments: [
                          ButtonSegment(
                            value: 'en',
                            label: Text(l10n.englishLabel),
                          ),
                          ButtonSegment(
                            value: 'ta',
                            label: Text(l10n.tamilLabel),
                          ),
                        ],
                        selected: {viewModel.locale.languageCode},
                        onSelectionChanged: (selection) {
                          viewModel.setLanguage(selection.first);
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.translate_outlined,
                                  size: 18,
                                  color: scheme.onPrimaryContainer,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Text(
                                    l10n.previewCardTitle,
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: scheme.onPrimaryContainer,
                                    ),
                                  ),
                                ),
                                StatusBadge(
                                  label: viewModel.locale.languageCode
                                      .toUpperCase(),
                                  tone: BadgeTone.info,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              l10n.previewCardBody,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onPrimaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              SectionHeader(
                title: l10n.textSizeTitle,
                subtitle: l10n.textSizeSubtitle,
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      ChoiceChip(
                        label: Text(l10n.textNormal),
                        selected: (viewModel.textScaleFactor - 1.0).abs() < 0.05,
                        onSelected: (_) => viewModel.setTextScale(1.0),
                      ),
                      ChoiceChip(
                        label: Text(l10n.textLarge),
                        selected:
                            (viewModel.textScaleFactor - 1.15).abs() < 0.05,
                        onSelected: (_) => viewModel.setTextScale(1.15),
                      ),
                      ChoiceChip(
                        label: Text(l10n.textExtraLarge),
                        selected: (viewModel.textScaleFactor - 1.3).abs() < 0.05,
                        onSelected: (_) => viewModel.setTextScale(1.3),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              SectionHeader(
                title: l10n.visualAccessTitle,
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const Icon(Icons.contrast_outlined),
                      title: Text(l10n.highContrastTitle),
                      subtitle: Text(l10n.highContrastSubtitle),
                      value: viewModel.highContrast,
                      onChanged: viewModel.setHighContrast,
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const Icon(Icons.motion_photos_off_outlined),
                      title: Text(l10n.reducedMotionTitle),
                      subtitle: Text(l10n.reducedMotionSubtitle),
                      value: viewModel.reducedMotion,
                      onChanged: viewModel.setReducedMotion,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Semantics(
                label: l10n.screenReaderTitle,
                child: Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: scheme.secondaryContainer,
                      foregroundColor: scheme.onSecondaryContainer,
                      child: const Icon(Icons.accessibility_new_outlined),
                    ),
                    title: Text(
                      l10n.screenReaderTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                    subtitle: Text(
                      l10n.screenReaderSubtitle,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                label: l10n.resetDefaults,
                icon: Icons.restart_alt,
                variant: ButtonVariant.outlined,
                fullWidth: true,
                onPressed: viewModel.resetDefaults,
              ),
            ],
          ),
        );
      },
    );
  }
}
