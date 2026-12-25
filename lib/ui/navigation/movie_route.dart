import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../application/movie_selection.dart';
import '../../domain/movie.dart';
import '../screens/movie_screen.dart';

/// The page that shows one movie, pushed over the app shell.
class MovieRoute extends MaterialPageRoute<void> {
  MovieRoute._(Movie movie) : super(builder: (_) => MovieScreen(movie));

  /// Selects [movie] and pushes its screen, unless this context's route is no
  /// longer on top.
  static void open(BuildContext context, Movie movie) {
    // A second tap in the same frame would otherwise push a second route.
    if (ModalRoute.isCurrentOf(context) != true) return;
    context.read<MovieSelection>().select(movie);
    Navigator.of(context).push(MovieRoute._(movie));
  }
}
