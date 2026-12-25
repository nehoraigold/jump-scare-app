import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/domain/movie.dart';
import 'package:jump_scare_app/ui/components/movie_card.dart';
import 'package:jump_scare_app/ui/screens/movie_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/sample_movies.dart';
import 'movies_screen_harness.dart';

const _alien = Movie(title: 'Alien', jumpScares: []);
const _three = [SampleMovies.haunting, _alien, SampleMovies.quietFilm];

Finder _inCard(Movie movie, Finder part) =>
    find.descendant(of: movieCardFor(movie.title), matching: part);

final _cardParts = <String, Finder Function(Movie)>{
  'title': (movie) => _inCard(movie, find.text(movie.title)),
  'subtitle': (movie) => _inCard(movie, find.textContaining('jump scare')),
  'chevron': (movie) =>
      _inCard(movie, find.byIcon(Icons.chevron_right_rounded)),
};

void main() {
  group('AC-2: a tap anywhere on the card opens the movie', () {
    for (final MapEntry(key: part, value: finderFor) in _cardParts.entries) {
      testWidgets('AC-2: tapping the $part', (tester) async {
        final selection = await pumpMoviesScreen(tester, _three);

        await tester.tap(finderFor(_alien));
        await tester.pumpAndSettle();

        expect(
          tester.widget<MovieScreen>(find.byType(MovieScreen)).movie,
          _alien,
        );
        expect(selection.value, _alien);
      });
    }

    testWidgets('AC-2: tapping the padding', (tester) async {
      final selection = await pumpMoviesScreen(tester, _three);
      final card = tester.getRect(movieCardFor(_alien.title));

      await tester.tapAt(card.topLeft + const Offset(4, 4));
      await tester.pumpAndSettle();

      expect(selection.value, _alien);
      expect(find.byType(MovieScreen), findsOneWidget);
    });
  });

  testWidgets('AC-3: the 2nd card opens the 2nd movie', (tester) async {
    await pumpMoviesScreen(tester, _three);

    await tester.tap(find.byType(MovieCard).at(1));
    await tester.pumpAndSettle();

    expect(
      tester.widget<MovieScreen>(find.byType(MovieScreen)).movie,
      _three[1],
    );
  });

  testWidgets('AC-4: two quick taps push only one movie screen', (
    tester,
  ) async {
    await pumpMoviesScreen(tester, _three);

    await tester.tap(movieCardFor(_alien.title));
    await tester.tap(movieCardFor(_alien.title), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.byType(MovieScreen), findsOneWidget);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pop();
    await tester.pumpAndSettle();
    expect(find.byType(MovieScreen), findsNothing);
    expect(navigator.canPop(), isFalse);
  });

  testWidgets('AC-6: every card is at least the minimum tap height', (
    tester,
  ) async {
    const shortNoYear = Movie(title: 'It', jumpScares: []);
    await pumpMoviesScreen(tester, const [..._three, shortNoYear]);

    for (final card in tester.widgetList(find.byType(MovieCard))) {
      expect(
        tester.getSize(find.byWidget(card)).height,
        greaterThanOrEqualTo(kMinInteractiveDimension),
      );
    }
  });
}
