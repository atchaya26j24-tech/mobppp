import 'package:material_ui/material_ui.dart';

/// Semantic color palette and Material 3 color schemes for Dropora.
class AppColors {
  AppColors._();

  // Brand palette
  static const Color primary = Color(0xFF3154D6);
  static const Color primaryContainerLight = Color(0xFFDCE3FF);
  static const Color onPrimaryContainerLight = Color(0xFF0A1D66);
  static const Color primaryContainerDark = Color(0xFF1D358F);
  static const Color onPrimaryContainerDark = Color(0xFFDCE3FF);

  static const Color secondary = Color(0xFF0D9488);
  static const Color secondaryContainerLight = Color(0xFFCCFBF1);
  static const Color onSecondaryContainerLight = Color(0xFF042F2E);
  static const Color secondaryContainerDark = Color(0xFF115E59);
  static const Color onSecondaryContainerDark = Color(0xFFCCFBF1);

  static const Color accent = Color(0xFFF59E0B);

  // Neutral surfaces (Light)
  static const Color lightBackground = Color(0xFFF6F7FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFECEFF6);
  static const Color lightOutline = Color(0xFFD5DCE8);
  static const Color lightTextPrimary = Color(0xFF111827);
  static const Color lightTextSecondary = Color(0xFF4B5563);

  // Neutral surfaces (Dark)
  static const Color darkBackground = Color(0xFF0D111A);
  static const Color darkSurface = Color(0xFF151B28);
  static const Color darkSurfaceVariant = Color(0xFF1E2636);
  static const Color darkOutline = Color(0xFF2E3A50);
  static const Color darkTextPrimary = Color(0xFFF3F4F6);
  static const Color darkTextSecondary = Color(0xFF9CA3AF);

  // Semantic feedback
  static const Color success = Color(0xFF15803D);
  static const Color successSoft = Color(0xFFDCFCE7);
  static const Color warning = Color(0xFFB45309);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFDC2626);
  static const Color errorSoft = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF1D4ED8);
  static const Color infoSoft = Color(0xFFDBEAFE);

  static const ColorScheme lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: primary,
    onPrimary: Colors.white,
    primaryContainer: primaryContainerLight,
    onPrimaryContainer: onPrimaryContainerLight,
    secondary: secondary,
    onSecondary: Colors.white,
    secondaryContainer: secondaryContainerLight,
    onSecondaryContainer: onSecondaryContainerLight,
    tertiary: accent,
    onTertiary: Color(0xFF1F1600),
    error: error,
    onError: Colors.white,
    surface: lightSurface,
    onSurface: lightTextPrimary,
    onSurfaceVariant: lightTextSecondary,
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: lightBackground,
    surfaceContainer: lightSurfaceVariant,
    surfaceContainerHigh: Color(0xFFE4E8F1),
    outline: lightOutline,
    outlineVariant: Color(0xFFE5EAF2),
  );

  static const ColorScheme darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF8FA8FF),
    onPrimary: Color(0xFF0A1D66),
    primaryContainer: primaryContainerDark,
    onPrimaryContainer: onPrimaryContainerDark,
    secondary: Color(0xFF5EEAD4),
    onSecondary: Color(0xFF042F2E),
    secondaryContainer: secondaryContainerDark,
    onSecondaryContainer: onSecondaryContainerDark,
    tertiary: Color(0xFFFBBF24),
    onTertiary: Color(0xFF2E1E00),
    error: Color(0xFFF87171),
    onError: Color(0xFF450A0A),
    surface: darkSurface,
    onSurface: darkTextPrimary,
    onSurfaceVariant: darkTextSecondary,
    surfaceContainerLowest: Color(0xFF090C12),
    surfaceContainerLow: darkBackground,
    surfaceContainer: darkSurfaceVariant,
    surfaceContainerHigh: Color(0xFF253044),
    outline: darkOutline,
    outlineVariant: Color(0xFF232D40),
  );
}
