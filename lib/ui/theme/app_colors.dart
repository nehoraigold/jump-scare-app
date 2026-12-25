import 'package:material_ui/material_ui.dart';

/// The palette from `docs/DESIGN.md`. Widgets don't read it directly: they
/// get colors through [ColorScheme], which `AppColorScheme` builds from it.
abstract final class AppColors {
  static const Color background = Color(0xFF0B0B0D);
  static const Color surface = Color(0xFF16161A);
  static const Color surfaceHigh = Color(0xFF1F1F25);
  static const Color outline = Color(0xFF2E2E36);
  static const Color signal = Color(0xFFB3202A);
  static const Color onSignal = Color(0xFFF5F1EC);
  static const Color textPrimary = Color(0xFFE8E4DE);
  static const Color textMuted = Color(0xFFA09A92);
  static const Color error = Color(0xFFE5736F);
}
