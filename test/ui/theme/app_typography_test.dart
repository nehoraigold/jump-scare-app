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

  test('AC-4: the countdown style is 96 in E1234', () {
    expect(AppTypography.countdown.fontFamily, 'E1234');
    expect(AppTypography.countdown.fontSize, 96);
  });

  test('AC-4: the timer style is 28/w700 in E1234 on onPrimary', () {
    final theme = AppTheme.build();

    final style = AppTypography.timer(theme);

    expect(style.fontFamily, 'E1234');
    expect(style.fontSize, 28);
    expect(style.fontWeight, FontWeight.w700);
    expect(style.color, theme.colorScheme.onPrimary);
  });

  test('the muted style is bodyLarge in onSurfaceVariant', () {
    final theme = AppTheme.build();

    final style = AppTypography.muted(theme);

    expect(style.fontSize, theme.textTheme.bodyLarge?.fontSize);
    expect(style.fontWeight, theme.textTheme.bodyLarge?.fontWeight);
    expect(style.color, theme.colorScheme.onSurfaceVariant);
  });
}
