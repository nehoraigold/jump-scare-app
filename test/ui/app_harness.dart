import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/app/jump_scare_app.dart';
import 'package:jump_scare_app/domain/movie.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/fake_movie_reader.dart';
import '../fakes/fake_playback_clock.dart';
import '../fakes/recording_haptic_device.dart';
import '../fakes/recording_jump_scare_alert.dart';
import '../fakes/recording_tap_feedback.dart';

/// [JumpScareApp] built over fakes, so tests control time and observe alerts.
class AppHarness {
  AppHarness(List<Movie> movies) : reader = FakeMovieReader.returning(movies);

  final FakeMovieReader reader;
  final alert = RecordingJumpScareAlert();
  final hapticDevice = RecordingHapticDevice();
  final tapFeedback = RecordingTapFeedback();

  /// Every clock the app has asked for, oldest first.
  final createdClocks = <FakePlaybackClock>[];

  /// The clock the current mount's controller owns.
  FakePlaybackClock get clock => createdClocks.last;

  FakePlaybackClock createClock() {
    final clock = FakePlaybackClock();
    createdClocks.add(clock);
    return clock;
  }

  JumpScareApp build() => JumpScareApp(
    movieReader: reader,
    createPlaybackClock: createClock,
    jumpScareAlert: alert,
    hapticDevice: hapticDevice,
    tapFeedback: tapFeedback,
  );

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(build());
    await tester.pump();
  }

  /// Taps [title] in the list, which builds the playback controller and so
  /// asks for its clock (providers are lazy), and waits for the movie route's
  /// transition to finish.
  Future<void> openMovie(WidgetTester tester, String title) async {
    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
  }

  /// Goes Back through the system back path (Android back, browser Back) and
  /// waits for the pop transition to finish.
  Future<void> systemBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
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
