import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movie_selection.dart';
import 'package:scaredy_cat/application/playback_controller.dart';
import 'package:scaredy_cat/domain/movie.dart';
import 'package:scaredy_cat/ui/screens/movie_screen.dart';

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

  /// Pushes the screen of [movie], the one already playing, leaving its
  /// timer as it is, so a finished movie still shows its finished screen.
  static void resume(BuildContext context, Movie movie) {
    if (ModalRoute.isCurrentOf(context) != true) return;
    Navigator.of(context).push(MovieRoute._(movie));
  }
}
