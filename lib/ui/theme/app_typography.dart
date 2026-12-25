import 'package:material_ui/material_ui.dart';

/// Text style tokens: the design's type roles mapped onto Material 3 slots.
/// Sizes and weights only, because [ThemeData] merges in the scheme's text
/// colors. Upper-casing `label` text is the widget's job, since [TextStyle]
/// can't transform case.
abstract final class AppTypography {
  /// Must match the family declared under `fonts:` in `pubspec.yaml`.
  static const String countdownFontFamily = 'E1234';

  static const TextTheme textTheme = TextTheme(
    displaySmall: TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.5,
    ),
    headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
    titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
    bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
    labelLarge: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      letterSpacing: 1.2,
    ),
  );

  static const TextStyle countdown = TextStyle(
    fontFamily: countdownFontFamily,
    fontSize: 96,
  );

  static TextStyle timer(ThemeData theme) =>
      theme.textTheme.displaySmall!.copyWith(
        fontFamily: countdownFontFamily,
        color: theme.colorScheme.onPrimary,
      );

  /// Secondary body text: hints, labels and descriptions.
  static TextStyle muted(ThemeData theme) => theme.textTheme.bodyLarge!
      .copyWith(color: theme.colorScheme.onSurfaceVariant);
}
