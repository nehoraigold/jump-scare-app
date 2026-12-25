import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/components/playback_control.dart';
import 'package:jump_scare_app/ui/screens/movie_screen.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../watch_movie.dart';
import 'golden_test_case.dart';

/// Its last scare is at 1:05 and its runtime is 1:30, like the 1x timer
/// goldens.
final _movie = movieWithScaresAt('The Haunting', [
  seconds(5),
  seconds(65),
], runtime: _runtime);

final _runtime = seconds(90);

final _screen = find.byType(MovieScreen);

/// Plays to [elapsed] at 2x text, with the controls pinned at the bottom.
Future<void> _playTo(WidgetTester tester, Duration elapsed) async {
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final app = AppHarness([_movie]);
  await app.pump(tester);
  await app.openMovie(tester, _movie.title);
  await watchMovie(tester);
  app.clock.tickAt(elapsed);
  await tester.pumpAndSettle();
}

void main() {
  testGolden(
    'AC-17: playing at 2x text, the control is fully on screen',
    goldenFile: 'goldens/movie_screen_playing_2x_text.png',
    subject: _screen,
    pumpState: (tester) => _playTo(tester, seconds(23)),
  );

  testGolden(
    'AC-18, #106 AC-9: paused at 2x text',
    goldenFile: 'goldens/movie_screen_paused_2x_text.png',
    subject: _screen,
    pumpState: (tester) async {
      await _playTo(tester, seconds(23));
      await tester.tap(find.byTooltip(PlaybackControl.pauseLabel));
      await tester.pumpAndSettle();
    },
  );

  testGolden(
    'AC-18: at 0:00 and 2x text, the minus buttons are disabled',
    goldenFile: 'goldens/movie_screen_adjust_at_start_2x_text.png',
    subject: _screen,
    pumpState: (tester) => _playTo(tester, Duration.zero),
  );

  testGolden(
    'AC-18: at the end and 2x text, the plus buttons are disabled',
    goldenFile: 'goldens/movie_screen_adjust_at_end_2x_text.png',
    subject: _screen,
    pumpState: (tester) => _playTo(tester, seconds(65)),
  );

  testGolden(
    '#106 AC-9: finished at 2x text, Back to movies is pinned',
    goldenFile: 'goldens/movie_screen_finished_2x_text.png',
    subject: _screen,
    pumpState: (tester) => _playTo(tester, _runtime),
  );
}
