import 'package:jump_scare_app/ui/app_name.dart';
import 'package:jump_scare_app/ui/components/caps_heading.dart';
import 'package:material_ui/material_ui.dart';

/// The product name as a heading, in the display style.
class AppHeader extends StatelessWidget {
  const AppHeader({super.key});

  @override
  Widget build(BuildContext context) =>
      CapsHeading(appName, style: Theme.of(context).textTheme.displaySmall);
}
