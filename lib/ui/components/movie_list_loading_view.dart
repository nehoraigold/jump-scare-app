import 'package:jump_scare_app/ui/components/status_view.dart';
import 'package:material_ui/material_ui.dart';

class MovieListLoadingView extends StatelessWidget {
  const MovieListLoadingView({super.key});

  static const message = 'Loading movies...';

  @override
  Widget build(BuildContext context) => StatusView(
    leading: CircularProgressIndicator(
      color: Theme.of(context).colorScheme.primary,
    ),
    detail: message,
  );
}
