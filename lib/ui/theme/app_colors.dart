import 'package:material_ui/material_ui.dart';

/// Raw colors that aren't part of the [ColorScheme]. The only place widgets'
/// `Colors.*` constants live.
abstract final class AppColors {
  static const Color seed = Colors.greenAccent;
  static const Color playToggle = Colors.yellow;
  static final Color timerShadow = Colors.grey.withValues(alpha: 0.8);
}
