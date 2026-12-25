import 'package:jump_scare_app/ui/theme/app_color_scheme.dart';
import 'package:jump_scare_app/ui/theme/app_navigation_bar_theme.dart';
import 'package:jump_scare_app/ui/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

/// The app's [ThemeData], in one place so the app and golden tests share it.
abstract final class AppTheme {
  static ThemeData build() => ThemeData(
    useMaterial3: true,
    colorScheme: AppColorScheme.dark,
    textTheme: AppTypography.textTheme,
    navigationBarTheme: AppNavigationBarTheme.of(
      AppColorScheme.dark,
      AppTypography.textTheme,
    ),
  );
}
