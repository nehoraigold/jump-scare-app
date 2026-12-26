import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/navigation/app_destination.dart';
import 'package:scaredy_cat/ui/screens/about_screen.dart';
import 'package:scaredy_cat/ui/screens/main_screen.dart';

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
