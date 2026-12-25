import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/domain/jump_scare.dart';
import 'package:jump_scare_app/domain/jump_scare_type.dart';
import 'package:jump_scare_app/domain/movie.dart';
import 'package:jump_scare_app/ui/components/jump_scare_tile.dart';
import 'package:jump_scare_app/ui/components/playback_component.dart';
import 'package:jump_scare_app/ui/screens/movie_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import 'golden_test_case.dart';

/// Both types, so the images show both icons and both labels.
const _movie = Movie(
  title: 'The Haunting',
  jumpScares: [
    JumpScare(
      time: Duration(seconds: 5),
      description: 'A door slams behind her',
      type: JumpScareType.major,
    ),
    JumpScare(
      time: Duration(seconds: 65),
      description: 'A face in the mirror',
      type: JumpScareType.minor,
    ),
  ],
);

/// Non-zero, so the clock's digits show up in the image (E-2).
final _playingAt = seconds(42);

final _screen = find.byType(MovieScreen);

Future<AppHarness> _openMovie(
  WidgetTester tester, [
  Movie movie = _movie,
]) async {
  final app = AppHarness([movie]);
  await app.pump(tester);
  await app.openMovie(tester, movie.title);
  return app;
}

Future<void> _play(WidgetTester tester) async {
  final app = await _openMovie(tester);
  await tester.tap(find.text(MovieScreen.watchLabel));
  await tester.pumpAndSettle();
  app.clock.tickAt(_playingAt);
  await tester.pumpAndSettle();
}

void main() {
  testGolden(
    '#104 AC-24, AC-5, E-10: idle, summary, Watch, hint and collapsed tiles',
    goldenFile: 'goldens/movie_screen_idle.png',
    subject: _screen,
    pumpState: (tester) async {
      await _openMovie(tester);
      final page = find.byType(Scaffold);
      expect(page, findsOneWidget);
      expect(tester.widget<Scaffold>(page).backgroundColor, isNull);
    },
  );

  testGolden(
    '#104 AC-25: idle, with the first tile expanded',
    goldenFile: 'goldens/movie_screen_tile_expanded.png',
    subject: _screen,
    pumpState: (tester) async {
      await _openMovie(tester);
      final tile = find.byType(JumpScareTile).first;
      await tester.ensureVisible(tile);
      await tester.tap(tile);
      await tester.pumpAndSettle();
    },
  );

  testGolden(
    '#104 AC-26: idle at 2x text',
    goldenFile: 'goldens/movie_screen_idle_2x_text.png',
    subject: _screen,
    pumpState: (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _openMovie(tester);
    },
  );

  testGolden(
    '#104 AC-27: a movie with no scares has no summary and no list',
    goldenFile: 'goldens/movie_screen_no_scares.png',
    subject: _screen,
    pumpState: (tester) =>
        _openMovie(tester, movieWithScaresAt('Quiet Film', const [])),
  );

  testGolden(
    'AC-6, E-2: playing, the movie screen shows the time and a pause icon',
    goldenFile: 'goldens/movie_screen_playing.png',
    subject: _screen,
    pumpState: _play,
  );

  testGolden(
    'AC-7, E-3: paused, the movie screen shows the time and a play icon',
    goldenFile: 'goldens/movie_screen_paused.png',
    subject: _screen,
    pumpState: (tester) async {
      await _play(tester);
      await tester.tap(find.byTooltip(PlaybackComponent.pauseLabel));
      await tester.pumpAndSettle();
    },
  );
}
