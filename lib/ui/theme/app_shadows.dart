import 'package:jump_scare_app/ui/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Shadow tokens.
abstract final class AppShadows {
  static final List<BoxShadow> timerPanel = [
    BoxShadow(
      color: AppColors.timerShadow,
      spreadRadius: 2,
      blurRadius: 8,
      offset: const Offset(-3, 3),
    ),
  ];
}
