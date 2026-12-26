import 'package:scaredy_cat/application/background_warnings.dart';
import 'package:scaredy_cat/domain/movie.dart';

import '../fakes/fake_app_visibility.dart';
import '../fakes/recording_background_warning_scheduler.dart';
import '../fakes/scare_at.dart';
import 'playback_rig.dart';

/// [BackgroundWarnings] over a [PlaybackRig], a fake visibility and a fake
/// wall clock that moves with playback.
class BackgroundWarningsRig {
  BackgroundWarningsRig(List<Duration> scareTimes, {Duration? runtime})
    : this.forMovie(movieWithScaresAt('Movie', scareTimes, runtime: runtime));

  BackgroundWarningsRig.forMovie(Movie movie) : playback = PlaybackRig(movie) {
    warnings = BackgroundWarnings(
      playback: playback.controller,
      scheduler: scheduler,
      visibility: visibility,
      now: () => now,
    );
  }

  final PlaybackRig playback;
  final scheduler = RecordingBackgroundWarningScheduler();
  final visibility = FakeAppVisibility();
  DateTime now = DateTime.utc(2026, 12, 26, 20);
  late final BackgroundWarnings warnings;

  /// Moves playback to [elapsed] and the wall clock on by as much, then
  /// ticks.
  void tickAt(Duration elapsed) {
    if (playback.clock.isRunning) {
      now = now.add(elapsed - playback.clock.elapsed);
    }
    playback.clock.tickAt(elapsed);
  }

  /// Wall time passes, as while paused, and the clock ticks.
  void wait(Duration duration) {
    now = now.add(duration);
    playback.clock.emitTick();
  }

  /// The wall-clock moments for scares at [scareTimes] from [elapsed].
  List<DateTime> momentsOf(List<Duration> scareTimes, {Duration? from}) {
    final elapsed = from ?? playback.clock.elapsed;
    return [for (final time in scareTimes) now.add(time - elapsed)];
  }
}
