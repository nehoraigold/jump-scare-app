import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/theme/app_colors.dart';
import 'package:jump_scare_app/ui/theme/app_radius.dart';
import 'package:jump_scare_app/ui/theme/app_shadows.dart';
import 'package:jump_scare_app/ui/theme/app_sizes.dart';
import 'package:jump_scare_app/ui/theme/app_spacing.dart';
import 'package:jump_scare_app/ui/theme/app_theme.dart';
import 'package:jump_scare_app/ui/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('AC-1: AppTheme seeds its color scheme from AppColors.seed', () {
    final theme = AppTheme.build();

    expect(AppColors.seed, Colors.greenAccent);
    expect(theme.useMaterial3, isTrue);
    expect(theme.colorScheme, ColorScheme.fromSeed(seedColor: AppColors.seed));
  });

  test('AC-2: AppSpacing keeps the scale and today\'s role values', () {
    expect(AppSpacing.xs, 4);
    expect(AppSpacing.sm, 8);
    expect(AppSpacing.md, 16);
    expect(AppSpacing.lg, 24);
    expect(AppSpacing.xl, 32);
    expect(AppSpacing.screenEdge, 20);
    expect(AppSpacing.stackGap, 16);
    expect(AppSpacing.screenTop, 100);
  });

  test('AC-2: radius, sizes and colors keep today\'s values', () {
    expect(AppRadius.card, 20);
    expect(AppSizes.statusIcon, 48);
    expect(AppSizes.timerPanelWidth, 300);
    expect(AppSizes.timerPanelWidthFactor, 0.9);
    expect(AppColors.playToggle, Colors.yellow);
  });

  test('AC-2: the timer panel has today\'s single shadow', () {
    final shadow = AppShadows.timerPanel.single;

    expect(shadow.spreadRadius, 2);
    expect(shadow.blurRadius, 8);
    expect(shadow.offset, const Offset(-3, 3));
    expect(shadow.color, Colors.grey.withValues(alpha: 0.8));
  });

  test('AC-2: the timer style is displaySmall in E1234 on onPrimary', () {
    final theme = AppTheme.build();

    final style = AppTypography.timer(theme);

    expect(style.fontFamily, 'E1234');
    expect(style.color, theme.colorScheme.onPrimary);
    expect(
      style,
      theme.textTheme.displaySmall!.copyWith(
        fontFamily: 'E1234',
        color: theme.colorScheme.onPrimary,
      ),
    );
  });
}
