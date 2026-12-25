import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/theme/app_colors.dart';
import 'package:jump_scare_app/ui/theme/app_radius.dart';
import 'package:jump_scare_app/ui/theme/app_sizes.dart';
import 'package:jump_scare_app/ui/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

const _palette = {
  'background': (AppColors.background, Color(0xFF0B0B0D)),
  'surface': (AppColors.surface, Color(0xFF16161A)),
  'surfaceHigh': (AppColors.surfaceHigh, Color(0xFF1F1F25)),
  'outline': (AppColors.outline, Color(0xFF2E2E36)),
  'signal': (AppColors.signal, Color(0xFFB3202A)),
  'onSignal': (AppColors.onSignal, Color(0xFFF5F1EC)),
  'textPrimary': (AppColors.textPrimary, Color(0xFFE8E4DE)),
  'textMuted': (AppColors.textMuted, Color(0xFFA09A92)),
  'error': (AppColors.error, Color(0xFFE5736F)),
};

void main() {
  test('AC-1: AppColors holds the design spec palette', () {
    _palette.forEach((name, pair) {
      final (actual, expected) = pair;

      expect(actual, expected, reason: name);
    });
  });

  test('E-4: every palette color is fully opaque', () {
    _palette.forEach((name, pair) {
      expect(pair.$1.a, 1.0, reason: '$name is translucent');
    });
  });

  test('AC-5: radii are 12, spacing and sizes are unchanged', () {
    expect(AppRadius.card, 12);
    expect(AppRadius.button, 12);
    expect(AppSpacing.xs, 4);
    expect(AppSpacing.sm, 8);
    expect(AppSpacing.md, 16);
    expect(AppSpacing.lg, 24);
    expect(AppSpacing.xl, 32);
    expect(AppSpacing.screenEdge, 20);
    expect(AppSpacing.stackGap, 16);
    expect(AppSpacing.screenTop, 100);
    expect(AppSizes.statusIcon, 48);
    expect(AppSizes.timerPanelWidth, 300);
    expect(AppSizes.timerPanelWidthFactor, 0.9);
  });

  test('AC-9: the shadow and seed-era color tokens are gone', () {
    final colors = File('lib/ui/theme/app_colors.dart').readAsStringSync();

    expect(File('lib/ui/theme/app_shadows.dart').existsSync(), isFalse);
    for (final removed in ['seed', 'playToggle', 'timerShadow']) {
      expect(colors, isNot(contains(removed)), reason: removed);
    }
  });
}
