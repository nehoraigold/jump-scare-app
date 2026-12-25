import 'package:jump_scare_app/domain/movie.dart';
import 'package:jump_scare_app/ui/formatting/format_scare_count.dart';
import 'package:jump_scare_app/ui/theme/app_radius.dart';
import 'package:material_ui/material_ui.dart';

/// One movie in the list, as a card that opens the movie when tapped
/// anywhere on it.
class MovieCard extends StatelessWidget {
  const MovieCard({required this.movie, required this.onTap, super.key});

  static const _visibleSeparator = ' · ';
  static const _spokenSeparator = ', ';

  final Movie movie;
  final VoidCallback onTap;

  /// The year, when known, and the scare count.
  List<String> get _details => [
    ?movie.year,
    formatScareCount(movie.jumpScares.length),
  ];

  @override
  Widget build(BuildContext context) {
    // One node with one label, so the visible separator is never read out.
    return Semantics(
      button: true,
      label: [movie.title, ..._details].join(_spokenSeparator),
      onTap: onTap,
      excludeSemantics: true,
      child: _tile(Theme.of(context)),
    );
  }

  Widget _tile(ThemeData theme) => ListTile(
    onTap: onTap,
    tileColor: theme.colorScheme.surfaceContainer,
    shape: RoundedRectangleBorder(
      side: BorderSide(color: theme.colorScheme.outline),
      borderRadius: BorderRadius.circular(AppRadius.card),
    ),
    title: Text(movie.title, style: theme.textTheme.titleLarge),
    subtitle: Text(
      _details.join(_visibleSeparator),
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    ),
    trailing: Icon(
      Icons.chevron_right_rounded,
      color: theme.colorScheme.onSurfaceVariant,
    ),
  );
}
