import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scaredy_cat/application/movie_list_controller.dart';
import 'package:scaredy_cat/application/movie_list_state.dart';
import 'package:scaredy_cat/ui/components/movie_list_loading_view.dart';
import 'package:scaredy_cat/ui/components/movie_load_error_view.dart';
import 'package:scaredy_cat/ui/screens/movies_screen.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final movieList = context.watch<MovieListController>();
    return switch (movieList.state) {
      MovieListLoading() => const MovieListLoadingView(),
      MovieListLoaded(:final movies) => MoviesScreen(movies),
      MovieListFailed(:final failure) => MovieLoadErrorView(
        failure,
        onRetry: movieList.load,
      ),
    };
  }
}
