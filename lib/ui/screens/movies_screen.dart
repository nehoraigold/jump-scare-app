import 'package:material_ui/material_ui.dart';

import "package:jump_scare_app/ui/components/movie_tile.dart";
import "package:jump_scare_app/domain/movie.dart";
import "package:jump_scare_app/domain/movies_matching_title.dart";
import "package:jump_scare_app/ui/theme/app_spacing.dart";

class MoviesScreen extends StatefulWidget {
  final List<Movie> allMovies;

  const MoviesScreen(this.allMovies, {super.key});

  @override
  State<MoviesScreen> createState() => _MoviesScreenState();
}

class _MoviesScreenState extends State<MoviesScreen> {
  String _query = '';

  Widget _movieTitles(List<Movie> movies) {
    if (movies.isEmpty) {
      return const Center(child: Text("No movies."));
    }
    return Wrap(children: [for (final movie in movies) MovieTile(movie)]);
  }

  @override
  Widget build(BuildContext context) {
    final movies = moviesMatchingTitle(widget.allMovies, _query);
    return SafeArea(
      child: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.screenEdge),
            child: SearchBar(
              leading: const Icon(Icons.search_rounded),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          _movieTitles(movies),
        ],
      ),
    );
  }
}
