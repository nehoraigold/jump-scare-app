import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/domain/movie.dart';
import 'package:jump_scare_app/main.dart';

import '../fakes/fake_movie_reader.dart';
import '../fakes/fake_playback_clock.dart';
import '../fakes/recording_jump_scare_alert.dart';

/// [MyApp] built over fakes, so tests control time and observe alerts.
class AppHarness {
  AppHarness(List<Movie> movies) : reader = FakeMovieReader.returning(movies);

  final FakeMovieReader reader;
  final clock = FakePlaybackClock();
  final alert = RecordingJumpScareAlert();

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(MyApp(
      movieReader: reader,
      playbackClock: clock,
      jumpScareAlert: alert,
    ));
    await tester.pump();
  }
}
