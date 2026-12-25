import 'package:material_ui/material_ui.dart';

/// Text style tokens that the [TextTheme] doesn't cover.
abstract final class AppTypography {
  /// Must match the family declared under `fonts:` in `pubspec.yaml`.
  static const String countdownFontFamily = 'E1234';

  static TextStyle timer(ThemeData theme) =>
      theme.textTheme.displaySmall!.copyWith(
        fontFamily: countdownFontFamily,
        color: theme.colorScheme.onPrimary,
      );
}
