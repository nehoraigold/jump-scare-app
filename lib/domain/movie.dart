import 'package:jump_scare_app/domain/jump_scare.dart';

class Movie {
  const Movie({
    required this.title,
    required this.jumpScares,
    this.director,
    this.year,
    this.runtime,
  });

  final String title;
  final String? director;
  final String? year;
  final List<JumpScare> jumpScares;

  /// Null when the movie data has no runtime.
  final Duration? runtime;
}
