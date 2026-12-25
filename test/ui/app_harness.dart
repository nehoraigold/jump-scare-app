import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/app/my_app.dart';
import 'package:jump_scare_app/domain/movie.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/fake_movie_reader.dart';
import '../fakes/fake_playback_clock.dart';
import '../fakes/recording_jump_scare_alert.dart';

/// [MyApp] built over fakes, so tests control time and observe alerts.
class AppHarness {
  AppHarness(List<Movie> movies) : reader = FakeMovieReader.returning(movies);

  final FakeMovieReader reader;
  final alert = RecordingJumpScareAlert();

  /// Every clock the app has asked for, oldest first.
  final createdClocks = <FakePlaybackClock>[];

  /// The clock the current mount's controller owns.
  FakePlaybackClock get clock => createdClocks.last;

  FakePlaybackClock createClock() {
    final clock = FakePlaybackClock();
    createdClocks.add(clock);
    return clock;
  }

  MyApp build() => MyApp(
    movieReader: reader,
    createPlaybackClock: createClock,
    jumpScareAlert: alert,
  );

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(build());
    await tester.pump();
  }

  /// Taps [title] in the list, which builds the playback controller and so
  /// asks for its clock (providers are lazy).
  Future<void> openMovie(WidgetTester tester, String title) async {
    await tester.tap(find.text(title));
    await tester.pump();
  }

  /// Replaces the app with an empty tree, so its providers dispose.
  Future<void> unmount(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox());

  /// Unmounts the app and pumps a new one built from the same harness.
  Future<void> remount(WidgetTester tester) async {
    await unmount(tester);
    await pump(tester);
  }
}
