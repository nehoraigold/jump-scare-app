import 'package:jump_scare_app/domain/movie.dart';
import 'package:jump_scare_app/ui/navigation/movie_route.dart';
import 'package:material_ui/material_ui.dart';

class MovieTile extends StatelessWidget {
  final Movie movie;

  const MovieTile(this.movie, {super.key});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Theme.of(context).colorScheme.onPrimary,
        ),
        onPressed: () => MovieRoute.open(context, movie),
        child: Text(movie.title),
      ),
    );
  }
}
