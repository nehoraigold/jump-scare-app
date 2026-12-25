// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:jump_scare_app/application/movie_list_controller.dart';
import 'package:jump_scare_app/application/movie_list_state.dart';
import 'package:jump_scare_app/application/movie_selection.dart';
import 'package:jump_scare_app/components/movie_list_loading_view.dart';
import 'package:jump_scare_app/components/movie_load_error_view.dart';
import 'package:jump_scare_app/screens/movie_screen.dart';
import 'package:jump_scare_app/screens/movies_screen.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final selection = context.watch<MovieSelection>();
    final selectedMovie = selection.value;
    if (selectedMovie != null) {
      return MovieScreen(selectedMovie, selection.clear);
    }
    final movieList = context.watch<MovieListController>();
    return switch (movieList.state) {
      MovieListLoading() => const MovieListLoadingView(),
      MovieListLoaded(:final movies) => MoviesScreen(movies),
      MovieListFailed(:final failure) =>
        MovieLoadErrorView(failure, onRetry: movieList.load),
    };
  }
}
