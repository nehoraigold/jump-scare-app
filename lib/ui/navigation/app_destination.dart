import 'package:material_ui/material_ui.dart';

/// One bottom-navigation tab.
class AppDestination {
  const AppDestination({
    required this.label,
    required this.icon,
    required this.builder,
  });

  final String label;
  final IconData icon;
  final WidgetBuilder builder;
}
