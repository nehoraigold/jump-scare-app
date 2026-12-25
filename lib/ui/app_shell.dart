import 'package:jump_scare_app/ui/navigation/app_destination.dart';
import 'package:material_ui/material_ui.dart';

/// The root page: the selected tab's screen above a bottom navigation bar.
class AppShell extends StatefulWidget {
  const AppShell({required this.destinations, super.key});

  final List<AppDestination> destinations;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  var _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final destinations = widget.destinations;
    return Scaffold(
      body: destinations[_selectedIndex].builder(context),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: [
          for (final destination in destinations)
            NavigationDestination(
              icon: Icon(destination.icon),
              selectedIcon: Icon(destination.selectedIcon),
              label: destination.label,
            ),
        ],
      ),
    );
  }
}
