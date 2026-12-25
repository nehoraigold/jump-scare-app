import 'package:jump_scare_app/ui/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// The app's [ThemeData], in one place so the app and golden tests share it.
abstract final class AppTheme {
  static ThemeData build() => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.seed),
  );
}
