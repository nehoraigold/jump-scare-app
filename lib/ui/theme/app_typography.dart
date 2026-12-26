import 'package:material_ui/material_ui.dart';

/// Text style tokens: the design's type roles mapped onto Material 3 slots.
/// Sizes and weights only, because [ThemeData] merges in the scheme's text
/// colors. Upper-casing `label` text is the widget's job, since [TextStyle]
/// can't transform case.
abstract final class AppTypography {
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

  /// Tabular figures keep every digit the same width, so the countdown
  /// doesn't jitter as it ticks.
  static const TextStyle countdown = TextStyle(
    fontSize: 72,
    fontWeight: FontWeight.w600,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// The now-playing bar's time: `title` size and weight, with tabular
  /// figures like [countdown].
  static final TextStyle countdownCompact = textTheme.titleLarge!.copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  /// From this text scale, layouts switch to their compact large-text variant.
  static const double largeTextScale = 1.5;

  /// Secondary body text: hints, labels and descriptions.
  static TextStyle muted(ThemeData theme) => theme.textTheme.bodyLarge!
      .copyWith(color: theme.colorScheme.onSurfaceVariant);

  /// The `label` role: small muted headings, upper-cased by the widget.
  static TextStyle label(ThemeData theme) => theme.textTheme.labelLarge!
      .copyWith(color: theme.colorScheme.onSurfaceVariant);
}
