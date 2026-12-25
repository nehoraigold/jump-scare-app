// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:jump_scare_app/application/movie_selection.dart';
import 'package:jump_scare_app/domain/movie.dart';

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
        onPressed: () => context.read<MovieSelection>().select(movie),
        child: Text(movie.title),
      ),
    );
  }
}
