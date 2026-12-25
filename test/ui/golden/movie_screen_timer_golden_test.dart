import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/components/playback_control.dart';
import 'package:jump_scare_app/ui/screens/movie_screen.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import 'golden_test_case.dart';

/// The second scare is past a third of the way, so the bar shows clearly.
final _movie = movieWithScaresAt('The Haunting', [seconds(5), seconds(65)]);

final _screen = find.byType(MovieScreen);

/// Plays to [elapsed]: 23 s reads 00:42 and 58 s reads 00:07, as in the #99
/// mockups.
Future<void> _playTo(WidgetTester tester, Duration elapsed) async {
  final app = AppHarness([_movie]);
  await app.pump(tester);
  await app.openMovie(tester, _movie.title);
  await tester.tap(find.text(MovieScreen.watchLabel));
  await tester.pumpAndSettle();
  app.clock.tickAt(elapsed);
  await tester.pumpAndSettle();
}

void main() {
  testGolden(
    '#105 AC-6: playing, the hero counts down to the next scare',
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
    '#105 AC-6: playing at 2x text',
    goldenFile: 'goldens/movie_screen_playing_2x_text.png',
    subject: _screen,
    pumpState: (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _playTo(tester, seconds(23));
    },
  );

  testGolden(
    'AC-7, E-3: paused, the control shows a play icon',
    goldenFile: 'goldens/movie_screen_paused.png',
    subject: _screen,
    pumpState: (tester) async {
      await _playTo(tester, seconds(23));
      await tester.tap(find.byTooltip(PlaybackControl.pauseLabel));
      await tester.pumpAndSettle();
    },
  );
}
