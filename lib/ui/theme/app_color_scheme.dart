import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_colors.dart';

/// The app's only [ColorScheme], built role by role from [AppColors] and
/// never seeded, so no Material default drifts to a seed-derived color.
abstract final class AppColorScheme {
  /// No elevation tint and no Material shadows: depth comes from surface
  /// steps, and the one floating surface uses `AppElevation`.
  static const Color _none = Color(0x00000000);

  static const ColorScheme dark = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.accent,
    onPrimary: AppColors.onAccent,
    secondary: AppColors.surfaceHigh,
    onSecondary: AppColors.textPrimary,
    error: AppColors.error,
    onError: AppColors.background,
    surface: AppColors.background,
    surfaceContainerLowest: AppColors.background,
    surfaceContainerLow: AppColors.surface,
    surfaceContainer: AppColors.surface,
    surfaceContainerHigh: AppColors.surface,
    surfaceContainerHighest: AppColors.surfaceHigh,
    onSurface: AppColors.textPrimary,
    onSurfaceVariant: AppColors.textMuted,
    outline: AppColors.outline,
    outlineVariant: AppColors.outline,
    surfaceTint: _none,
    shadow: _none,
  );
}
