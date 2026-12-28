import 'package:dropora/core/theme/app_colors.dart';
import 'package:dropora/core/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

enum BadgeTone { neutral, info, success, warning, error }

/// Compact semantic status pill used across cards and headers.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.tone = BadgeTone.neutral,
  });

  final String label;
  final BadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final (Color bg, Color fg) = switch (tone) {
      BadgeTone.success => (
          isDark ? const Color(0xFF14532D) : AppColors.successSoft,
          isDark ? const Color(0xFF86EFAC) : AppColors.success,
        ),
      BadgeTone.warning => (
          isDark ? const Color(0xFF78350F) : AppColors.warningSoft,
          isDark ? const Color(0xFFFCD34D) : AppColors.warning,
        ),
      BadgeTone.error => (
          isDark ? const Color(0xFF7F1D1D) : AppColors.errorSoft,
          isDark ? const Color(0xFFFCA5A5) : AppColors.error,
        ),
      BadgeTone.info => (
          isDark ? AppColors.primaryContainerDark : AppColors.infoSoft,
          isDark ? AppColors.onPrimaryContainerDark : AppColors.info,
        ),
      BadgeTone.neutral => (
          theme.colorScheme.surfaceContainer,
          theme.colorScheme.onSurfaceVariant,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(color: fg),
      ),
    );
  }
}
