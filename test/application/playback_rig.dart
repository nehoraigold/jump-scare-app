import 'package:flutter/foundation.dart';
import 'package:jump_scare_app/application/playback_controller.dart';
import 'package:jump_scare_app/domain/movie.dart';

import '../fakes/fake_playback_clock.dart';
import '../fakes/recording_jump_scare_alert.dart';

/// A [PlaybackController] wired to fakes, counting its notifications.
class PlaybackRig {
  PlaybackRig([Movie? movie]) : selection = ValueNotifier(movie) {
    controller = PlaybackController(
      selection: selection,
      clock: clock,
      alert: alert,
    )..addListener(() => notifications++);
  }

  final ValueNotifier<Movie?> selection;
  final clock = FakePlaybackClock();
  final alert = RecordingJumpScareAlert();
  late final PlaybackController controller;
  int notifications = 0;

  /// Starts playback and ticks once at each of [times].
  void playThrough(List<Duration> times) {
    controller.start();
    times.forEach(clock.tickAt);
  }

  List<Duration> get warnedTimes =>
      alert.warned.map((scare) => scare.time).toList();
}
