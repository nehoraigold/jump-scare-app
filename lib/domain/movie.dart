import 'package:jump_scare_app/domain/jump_scare.dart';

class Movie {
  const Movie({
    required this.title,
    required this.jumpScares,
    this.director,
    this.year,
  });

  final String title;
  final String? director;
  final String? year;
  final List<JumpScare> jumpScares;
}
