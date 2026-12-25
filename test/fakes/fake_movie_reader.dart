import 'package:jump_scare_app/domain/movie.dart';
import 'package:jump_scare_app/domain/movie_load_failure.dart';
import 'package:jump_scare_app/domain/movie_reader.dart';

/// Answers every `readAll()` immediately with the scripted outcome.
class FakeMovieReader implements MovieReader {
  FakeMovieReader.returning(List<Movie> movies) : _movies = movies;

  FakeMovieReader.failing(MovieLoadFailure failure)
    : _movies = const [],
      _failure = failure;

  List<Movie> _movies;
  MovieLoadFailure? _failure;
  int _callCount = 0;

  int get callCount => _callCount;

  void returnNext(List<Movie> movies) {
    _movies = movies;
    _failure = null;
  }

  void failNext(MovieLoadFailure failure) => _failure = failure;

  @override
  Future<List<Movie>> readAll() async {
    _callCount++;
    final failure = _failure;
    if (failure != null) throw failure;
    return _movies;
  }
}
