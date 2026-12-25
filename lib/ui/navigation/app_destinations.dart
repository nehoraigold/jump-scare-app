import 'package:material_ui/material_ui.dart';

import '../screens/about_screen.dart';
import '../screens/main_screen.dart';
import 'app_destination.dart';

/// The app's bottom-navigation tabs, in display order.
final List<AppDestination> appDestinations = [
  AppDestination(
    label: 'Movies',
    icon: Icons.movie,
    builder: (_) => const MainScreen(),
  ),
  AppDestination(
    label: 'About',
    icon: Icons.info,
    builder: (_) => const AboutScreen(),
  ),
];
