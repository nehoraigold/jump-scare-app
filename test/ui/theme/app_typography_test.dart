import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/theme/app_theme.dart';
import 'package:jump_scare_app/ui/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

const _textTheme = AppTypography.textTheme;

void main() {
  test('AC-4: the text theme maps the spec roles onto Material slots', () {
    void expectRole(TextStyle? style, double size, FontWeight weight) {
      expect(style?.fontSize, size);
      expect(style?.fontWeight, weight);
      expect(style?.color, isNull, reason: 'colors come from the scheme');
    }

    expectRole(_textTheme.displaySmall, 28, FontWeight.w700);
    expectRole(_textTheme.headlineSmall, 24, FontWeight.w700);
    expectRole(_textTheme.titleLarge, 18, FontWeight.w600);
    expectRole(_textTheme.bodyLarge, 16, FontWeight.w400);
    expectRole(_textTheme.labelLarge, 13, FontWeight.w500);
    expect(_textTheme.displaySmall?.letterSpacing, 1.5);
    expect(_textTheme.labelLarge?.letterSpacing, 1.2);
  });

  test('#105: the countdown is 72/w600 with tabular figures, system font', () {
    const style = AppTypography.countdown;

    expect(style.fontFamily, isNull);
    expect(style.fontSize, 72);
    expect(style.fontWeight, FontWeight.w600);
    expect(style.fontFeatures, [const FontFeature.tabularFigures()]);
    expect(style.color, isNull, reason: 'the hero picks the color');
  });

  test('the label style is labelLarge in onSurfaceVariant', () {
    final theme = AppTheme.build();

    final style = AppTypography.label(theme);

    expect(style.fontSize, theme.textTheme.labelLarge?.fontSize);
    expect(style.letterSpacing, theme.textTheme.labelLarge?.letterSpacing);
    expect(style.color, theme.colorScheme.onSurfaceVariant);
  });

  test('the muted style is bodyLarge in onSurfaceVariant', () {
    final theme = AppTheme.build();

    final style = AppTypography.muted(theme);

    expect(style.fontSize, theme.textTheme.bodyLarge?.fontSize);
    expect(style.fontWeight, theme.textTheme.bodyLarge?.fontWeight);
    expect(style.color, theme.colorScheme.onSurfaceVariant);
  });
}
