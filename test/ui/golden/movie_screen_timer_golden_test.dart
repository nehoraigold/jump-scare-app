import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/domain/movie.dart';
import 'package:jump_scare_app/ui/components/playback_control.dart';
import 'package:jump_scare_app/ui/screens/movie_screen.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../watch_movie.dart';
import 'golden_test_case.dart';

/// The second scare is past a third of the way, so the bar shows clearly.
final _scares = [seconds(5), seconds(65)];

final _movie = movieWithScaresAt('The Haunting', _scares, runtime: _runtime);

/// The same scares with no runtime: the bar runs to the last scare.
final _noRuntime = movieWithScaresAt('The Haunting', _scares);

/// Past the last scare, so the bar is still short of full after it.
final _runtime = seconds(90);

final _afterLastScare = seconds(75);

final _screen = find.byType(MovieScreen);

/// Plays [movie] to [elapsed]: 23 s reads 00:42 and 58 s reads 00:07, as in
/// the #99 mockups.
Future<void> _playTo(
  WidgetTester tester,
  Duration elapsed, {
  Movie? movie,
}) async {
  final shown = movie ?? _movie;
  final app = AppHarness([shown]);
  await app.pump(tester);
  await app.openMovie(tester, shown.title);
  await watchMovie(tester);
  app.clock.tickAt(elapsed);
  await tester.pumpAndSettle();
}

void main() {
  testGolden(
    '#105 AC-6, #132 AC-13: playing, the bar runs to the runtime',
    goldenFile: 'goldens/movie_screen_playing.png',
    subject: _screen,
    pumpState: (tester) => _playTo(tester, seconds(23)),
  );

  testGolden(
    '#105 AC-6: imminent, the countdown is red and says Jump scare now',
    goldenFile: 'goldens/movie_screen_imminent.png',
    subject: _screen,
    pumpState: (tester) => _playTo(tester, seconds(58)),
  );

  testGolden(
    '#132 AC-13: after the last scare with a runtime, the bar is not full',
    goldenFile: 'goldens/movie_screen_after_last_scare.png',
    subject: _screen,
    pumpState: (tester) => _playTo(tester, _afterLastScare),
  );

  testGolden(
    '#132 AC-13: after the last scare with no runtime, the bar is full',
    goldenFile: 'goldens/movie_screen_after_last_scare_no_runtime.png',
    subject: _screen,
    pumpState: (tester) => _playTo(tester, _afterLastScare, movie: _noRuntime),
  );

  testGolden(
    '#106 AC-9: paused, the label says Paused and the control shows play',
    goldenFile: 'goldens/movie_screen_paused.png',
    subject: _screen,
    pumpState: (tester) async {
      await _playTo(tester, seconds(23));
      await tester.tap(find.byTooltip(PlaybackControl.pauseLabel));
      await tester.pumpAndSettle();
    },
  );

  testGolden(
    '#106 AC-9, #132 AC-13: finished, a check, Back to movies, a full bar',
    goldenFile: 'goldens/movie_screen_finished.png',
    subject: _screen,
    pumpState: (tester) => _playTo(tester, _runtime),
  );
}
