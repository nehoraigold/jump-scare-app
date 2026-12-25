import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/application/movie_selection.dart';
import 'package:jump_scare_app/ui/screens/movie_screen.dart';
import 'package:jump_scare_app/ui/screens/movies_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'material_app_harness.dart';

NavigatorState _navigator(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator));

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
      await tester.pumpAndSettle();

      expect(selection.value, same(testMovie));
      expect(find.byType(MovieScreen), findsOneWidget);
    });

    testWidgets('AC-10: Back keeps the selection and the running timer', (
      tester,
    ) async {
      final selection = MovieSelection();
      final playback = await pumpInMaterialApp(
        tester,
        const MoviesScreen([testMovie]),
        selection: selection,
      );
      await tester.tap(find.text(testMovie.title));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Watch Movie'));
      await tester.pump();
      expect(find.byIcon(Icons.pause_rounded), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.byType(MoviesScreen), findsOneWidget);
      expect(selection.value, same(testMovie));
      expect(playback.isPlaying, isTrue);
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
    await tester.pumpAndSettle();
    _navigator(tester).pop();
    await tester.pumpAndSettle();

    expect(selection.value, same(testMovie));
    expect(_navigator(tester).canPop(), isFalse);
  });
}
