import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/application/movie_selection.dart';
import 'package:jump_scare_app/ui/screens/movie_screen.dart';
import 'package:jump_scare_app/ui/screens/movies_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'material_app_harness.dart';

void main() {
  group('AC-10: select a movie, start the timer and go back', () {
    testWidgets('AC-10: tapping a movie tile selects that movie', (
      tester,
    ) async {
      final selection = MovieSelection();
      await pumpInMaterialApp(
        tester,
        const MoviesScreen([testMovie]),
        selection: selection,
      );

      await tester.tap(find.text(testMovie.title));
      await tester.pump();

      expect(selection.value, same(testMovie));
    });

    testWidgets('AC-10: the movie screen starts the timer and goes back', (
      tester,
    ) async {
      final selection = MovieSelection()..select(testMovie);
      final playback = await pumpInMaterialApp(
        tester,
        MovieScreen(testMovie, selection.clear),
        selection: selection,
      );

      await tester.tap(find.text('Watch Movie'));
      await tester.pump(const Duration(seconds: 2));
      expect(playback.isPlaying, isTrue);
      expect(find.byIcon(Icons.pause), findsOneWidget);

      playback.pause();
      await tester.tap(find.byType(BackButton));
      await tester.pump();

      expect(selection.value, isNull);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('E-6: tapping a movie tile twice keeps a single route', (
    tester,
  ) async {
    final selection = MovieSelection();
    await pumpInMaterialApp(
      tester,
      const MoviesScreen([testMovie]),
      selection: selection,
    );

    await tester.tap(find.text(testMovie.title));
    await tester.tap(find.text(testMovie.title));
    await tester.pump();

    expect(selection.value, same(testMovie));
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    expect(navigator.canPop(), isFalse);
  });
}
