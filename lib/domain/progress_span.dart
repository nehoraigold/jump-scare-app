import 'package:jump_scare_app/domain/jump_scare_schedule.dart';
import 'package:jump_scare_app/domain/movie.dart';
import 'package:jump_scare_app/domain/movie_end.dart';

/// How far playback is through the stretch the timer bar covers.
final class ProgressSpan {
  const ProgressSpan({required this.end});

  /// To the movie's end when it is known, otherwise to the last jump scare.
  /// [MovieEnd] rather than the raw runtime, so the bar is full on the same
  /// tick the movie finishes and never while scares are still coming.
  factory ProgressSpan.of(Movie movie) => ProgressSpan(
    end: MovieEnd(movie).time ?? JumpScareSchedule(movie.jumpScares).end,
  );

  static const empty = ProgressSpan(end: Duration.zero);

  final Duration end;

  /// How far [elapsed] is from 0 to [end], clamped to 0..1.
  /// 1.0 when [end] is zero.
  double at(Duration elapsed) {
    final endMicroseconds = end.inMicroseconds;
    if (endMicroseconds <= 0) return 1;
    return (elapsed.inMicroseconds / endMicroseconds).clamp(0, 1).toDouble();
  }
}
