import 'package:scaredy_cat/domain/jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare_type.dart';
import 'package:scaredy_cat/domain/movie.dart';

abstract final class SampleMovies {
  static const haunting = Movie(
    title: 'The Haunting',
    director: 'Jane Doe',
    year: '1999',
    runtime: Duration(minutes: 90),
    jumpScares: [
      JumpScare(
        time: Duration(minutes: 10),
        description: 'Door slams',
        type: JumpScareType.minor,
      ),
    ],
  );

  static const quietFilm = Movie(title: 'Quiet Film', jumpScares: []);

  static const two = [haunting, quietFilm];
}
