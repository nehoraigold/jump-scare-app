import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/theme/app_color_scheme.dart';
import 'package:jump_scare_app/ui/theme/app_navigation_bar_theme.dart';
import 'package:jump_scare_app/ui/theme/app_theme.dart';
import 'package:jump_scare_app/ui/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

const _colors = AppColorScheme.dark;
const _selected = {WidgetState.selected};
const _unselected = <WidgetState>{};

void main() {
  final theme = AppNavigationBarTheme.of(_colors, AppTypography.textTheme);

  test('AC-14: the bar is flat on surfaceContainer', () {
    expect(theme.backgroundColor, _colors.surfaceContainer);
    expect(theme.elevation, 0);
    expect(theme.indicatorColor, _colors.surfaceContainerHighest);
    expect(theme.labelBehavior, NavigationDestinationLabelBehavior.alwaysShow);
  });

  test('AC-14: selected is primary, unselected is onSurfaceVariant', () {
    expect(theme.iconTheme!.resolve(_selected)!.color, _colors.primary);
    expect(
      theme.iconTheme!.resolve(_unselected)!.color,
      _colors.onSurfaceVariant,
    );
    expect(theme.labelTextStyle!.resolve(_selected)!.color, _colors.primary);
    expect(
      theme.labelTextStyle!.resolve(_unselected)!.color,
      _colors.onSurfaceVariant,
    );
  });

  test('AC-14: selected and unselected labels differ in weight', () {
    final selected = theme.labelTextStyle!.resolve(_selected)!;
    final unselected = theme.labelTextStyle!.resolve(_unselected)!;

    expect(selected.fontWeight, isNot(unselected.fontWeight));
  });

  test('AC-14: AppTheme uses the navigation bar theme', () {
    expect(AppTheme.build().navigationBarTheme, theme);
  });
}
