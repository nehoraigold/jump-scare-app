import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/components/playback_component.dart';
import 'package:jump_scare_app/ui/screens/movie_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import 'golden_test_case.dart';

final _movie = movieWithScaresAt('The Haunting', [seconds(5), seconds(65)]);

/// Non-zero, so the clock's digits show up in the image (E-2).
final _playingAt = seconds(42);

Future<AppHarness> _openMovie(WidgetTester tester) async {
  final app = AppHarness([_movie]);
  await app.pump(tester);
  await app.openMovie(tester, _movie.title);
  return app;
}

Future<void> _play(WidgetTester tester) async {
  final app = await _openMovie(tester);
  await tester.tap(find.text('Watch Movie'));
  await tester.pumpAndSettle();
  app.clock.tickAt(_playingAt);
  await tester.pumpAndSettle();
}

void main() {
  testGolden(
    'AC-5, E-10: idle, the movie screen is one page on the theme background',
    goldenFile: 'goldens/movie_page.png',
    subject: find.byType(MovieScreen),
    pumpState: (tester) async {
      await _openMovie(tester);
      final page = find.byType(Scaffold);
      expect(page, findsOneWidget);
      expect(tester.widget<Scaffold>(page).backgroundColor, isNull);
    },
  );

  testGolden(
    'AC-6, E-2: playing, the movie screen shows the time and a pause icon',
    goldenFile: 'goldens/movie_screen_playing.png',
    subject: find.byType(MovieScreen),
    pumpState: _play,
  );

  testGolden(
    'AC-7, E-3: paused, the movie screen shows the time and a play icon',
    goldenFile: 'goldens/movie_screen_paused.png',
    subject: find.byType(MovieScreen),
    pumpState: (tester) async {
      await _play(tester);
      await tester.tap(find.byTooltip(PlaybackComponent.pauseLabel));
      await tester.pumpAndSettle();
    },
  );
}
