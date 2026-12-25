import 'package:jump_scare_app/application/movie_selection.dart';
import 'package:jump_scare_app/application/playback_controller.dart';
import 'package:jump_scare_app/domain/movie.dart';
import 'package:jump_scare_app/ui/screens/movie_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// The page that shows one movie, pushed over the app shell.
class MovieRoute extends MaterialPageRoute<void> {
  MovieRoute._(Movie movie) : super(builder: (_) => MovieScreen(movie));

  /// Selects [movie] and pushes its screen, unless this context's route is no
  /// longer on top.
  static void open(BuildContext context, Movie movie) {
    // A second tap in the same frame would otherwise push a second route.
    if (ModalRoute.isCurrentOf(context) != true) return;
    context.read<MovieSelection>().select(movie);
    // Selecting the same movie again doesn't notify, so a finished session
    // has to be cleared here or the movie couldn't be watched again.
    context.read<PlaybackController>().dismissFinished();
    Navigator.of(context).push(MovieRoute._(movie));
  }
}
