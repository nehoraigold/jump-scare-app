import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/theme/app_theme.dart';

void main() {
  test('AC-3: the theme turns off tap feedback everywhere it can', () {
    final theme = AppTheme.build();

    final buttonStyles = {
      'filled': theme.filledButtonTheme.style,
      'elevated': theme.elevatedButtonTheme.style,
      'outlined': theme.outlinedButtonTheme.style,
      'text': theme.textButtonTheme.style,
      'icon': theme.iconButtonTheme.style,
    };
    for (final MapEntry(key: name, value: style) in buttonStyles.entries) {
      expect(style?.enableFeedback, isFalse, reason: '$name button');
    }
    expect(theme.listTileTheme.enableFeedback, isFalse);
    expect(theme.tooltipTheme.enableFeedback, isFalse);
  });
}
