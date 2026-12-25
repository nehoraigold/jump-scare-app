import 'package:jump_scare_app/domain/jump_scare_schedule.dart';
import 'package:jump_scare_app/domain/movie.dart';

/// When playback of a movie is over.
final class MovieEnd {
  /// The runtime, but never before the last jump scare, so a runtime that is
  /// too short in the data still lets every scare alert.
  MovieEnd(Movie movie) : time = _endOf(movie);

  const MovieEnd._(this.time);

  static const unknown = MovieEnd._(null);

  /// Null when the runtime is unknown: the movie never finishes on its own.
  final Duration? time;

  bool hasPassed(Duration elapsed) {
    final time = this.time;
    return time != null && elapsed >= time;
  }

  static Duration? _endOf(Movie movie) {
    final runtime = movie.runtime;
    if (runtime == null) return null;
    final scares = JumpScareSchedule(movie.jumpScares).inTimeOrder;
    final lastScare = scares.lastOrNull?.time ?? Duration.zero;
    return runtime < lastScare ? lastScare : runtime;
  }
}
