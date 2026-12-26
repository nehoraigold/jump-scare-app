import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/components/status_view.dart';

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
