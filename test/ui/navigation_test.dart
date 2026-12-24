import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jump_scare_app/app_state.dart';
import 'package:jump_scare_app/screens/movie_screen.dart';
import 'package:jump_scare_app/screens/movies_screen.dart';

import 'material_app_harness.dart';

void main() {
  group('AC-10: select a movie, start the timer and go back', () {
    testWidgets('AC-10: tapping a movie tile selects that movie', (
      tester,
    ) async {
      final appState = AppState();
      await pumpInMaterialApp(
        tester,
        MoviesScreen([testMovie]),
        appState: appState,
      );

      await tester.tap(find.text(testMovie.title));
      await tester.pump();

      expect(appState.selectedMovie, same(testMovie));
    });

    testWidgets('AC-10: the movie screen starts the timer and goes back', (
      tester,
    ) async {
      final appState = AppState()..setMovie(testMovie);
      await pumpInMaterialApp(
        tester,
        MovieScreen(testMovie, () => appState.setMovie(null)),
        appState: appState,
      );

      await tester.tap(find.text('Watch Movie'));
      await tester.pump(const Duration(seconds: 2));
      expect(appState.isPlaying(), isTrue);
      expect(find.byIcon(Icons.pause), findsOneWidget);

      appState.pauseMovie();
      await tester.tap(find.byType(BackButton));
      await tester.pump();

      expect(appState.selectedMovie, isNull);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('E-6: tapping a movie tile twice keeps a single route', (
    tester,
  ) async {
    final appState = AppState();
    await pumpInMaterialApp(
      tester,
      MoviesScreen([testMovie]),
      appState: appState,
    );

    await tester.tap(find.text(testMovie.title));
    await tester.tap(find.text(testMovie.title));
    await tester.pump();

    expect(appState.selectedMovie, same(testMovie));
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    expect(navigator.canPop(), isFalse);
  });
}
