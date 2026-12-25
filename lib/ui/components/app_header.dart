import 'package:jump_scare_app/ui/app_name.dart';
import 'package:material_ui/material_ui.dart';

/// The product name as a heading. Only the visible text is upper case, so
/// screen readers say the name instead of spelling it out.
class AppHeader extends StatelessWidget {
  const AppHeader({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      appName.toUpperCase(),
      semanticsLabel: appName,
      style: Theme.of(context).textTheme.displaySmall,
    ),
  );
}
