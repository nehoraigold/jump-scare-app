import 'package:material_ui/material_ui.dart';

/// The palette. This file is the only home of its values: `docs/DESIGN.md`
/// describes the token classes only. Widgets don't read it directly: they
/// get colors through [ColorScheme], which `AppColorScheme` builds from it.
abstract final class AppColors {
  static const Color background = Color(0xFF08090D);
  static const Color surface = Color(0xFF171923);
  static const Color surfaceHigh = Color(0xFF20212B);
  static const Color outline = Color(0xFF2D2F3D);
  static const Color accent = Color(0xFFA78BFA);
  static const Color onAccent = Color(0xFF08090D);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textMuted = Color(0xFFA1A1AA);
  static const Color error = Color(0xFFF87171);

  /// Black, because a lighter shadow would glow on the dark background.
  static const Color shadow = Color(0x99000000);
}
