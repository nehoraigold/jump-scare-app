// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:jump_scare_app/app_state.dart';
import 'package:jump_scare_app/application/movie_list_controller.dart';
import 'package:jump_scare_app/application/movie_list_state.dart';
import 'package:jump_scare_app/components/movie_load_error_view.dart';
import 'package:jump_scare_app/screens/movie_screen.dart';
import 'package:jump_scare_app/screens/movies_screen.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  static const _loadingMessage = 'Loading movies...';

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final selectedMovie = appState.selectedMovie;
    if (selectedMovie != null) {
      return MovieScreen(selectedMovie, () => appState.setMovie(null));
    }
    return switch (context.watch<MovieListController>().state) {
      MovieListLoading() => const Center(child: Text(_loadingMessage)),
      MovieListLoaded(:final movies) => MoviesScreen(movies),
      MovieListFailed(:final failure) => MovieLoadErrorView(failure),
    };
  }
}
