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
    filledButtonTheme: const FilledButtonThemeData(style: _silent),
    elevatedButtonTheme: const ElevatedButtonThemeData(style: _silent),
    outlinedButtonTheme: const OutlinedButtonThemeData(style: _silent),
    textButtonTheme: const TextButtonThemeData(style: _silent),
    iconButtonTheme: const IconButtonThemeData(style: _silent),
    listTileTheme: const ListTileThemeData(enableFeedback: false),
    tooltipTheme: const TooltipThemeData(enableFeedback: false),
  );

  // Android's tap feedback is a click sound and its long-press feedback is
  // the same buzz as a scare alert; the app must stay silent in a theater.
  static const _silent = ButtonStyle(enableFeedback: false);
}
