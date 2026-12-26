import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/theme/app_radius.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

/// The field that filters the movie list by title.
class MovieSearchField extends StatelessWidget {
  const MovieSearchField({required this.onChanged, super.key});

  static const hint = 'Search movies';

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SearchBar(
      hintText: hint,
      leading: const Icon(Icons.search_rounded),
      onChanged: onChanged,
      elevation: const WidgetStatePropertyAll(0),
      backgroundColor: WidgetStatePropertyAll(
        colorScheme.surfaceContainerHighest,
      ),
      constraints: const BoxConstraints(minHeight: AppSizes.searchFieldHeight),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
      ),
    );
  }
}
