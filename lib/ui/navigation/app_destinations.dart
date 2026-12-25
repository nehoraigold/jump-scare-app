import 'package:jump_scare_app/ui/navigation/app_destination.dart';
import 'package:jump_scare_app/ui/screens/about_screen.dart';
import 'package:jump_scare_app/ui/screens/main_screen.dart';
import 'package:material_ui/material_ui.dart';

/// The app's bottom-navigation tabs, in display order.
final List<AppDestination> appDestinations = [
  AppDestination(
    label: 'Movies',
    icon: Icons.movie_outlined,
    selectedIcon: Icons.movie,
    builder: (_) => const MainScreen(),
  ),
  AppDestination(
    label: 'About',
    icon: Icons.info_outline,
    selectedIcon: Icons.info,
    builder: (_) => const AboutScreen(),
  ),
];
