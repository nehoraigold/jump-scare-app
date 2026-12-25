// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/application/movie_selection.dart';
import 'package:jump_scare_app/components/movie_tile.dart';
import 'package:jump_scare_app/domain/movie.dart';
import 'package:jump_scare_app/screens/movies_screen.dart';
import 'package:provider/provider.dart';

import '../fakes/sample_movies.dart';

const _alien = Movie(title: 'Alien', jumpScares: []);
const _hauntingAgain = Movie(title: 'Haunted Hill', jumpScares: []);

Widget _host(List<Movie> movies) => ChangeNotifierProvider(
      create: (_) => MovieSelection(),
      child: MaterialApp(home: Scaffold(body: MoviesScreen(movies))),
    );

Future<void> _search(WidgetTester tester, String query) async {
  await tester.enterText(find.byType(SearchBar), query);
  await tester.pump();
}

void _expectOnlyTitles(List<String> titles) {
  expect(find.byType(MovieTile), findsNWidgets(titles.length));
  for (final title in titles) {
    expect(find.text(title), findsOneWidget);
  }
}

void main() {
  testWidgets('AC-9: every movie shows on first build', (tester) async {
    await tester.pumpWidget(_host(SampleMovies.two));

    _expectOnlyTitles(['The Haunting', 'Quiet Film']);
  });

  testWidgets('AC-10: typing filters the list, ignoring case', (tester) async {
    await tester.pumpWidget(_host(SampleMovies.two));

    for (final partial in ['h', 'ha', 'hau', 'haun', 'haunt']) {
      await _search(tester, partial);
    }
    _expectOnlyTitles(['The Haunting']);

    await _search(tester, 'HAUNT');
    _expectOnlyTitles(['The Haunting']);
  });

  testWidgets('AC-11: clearing the query shows every movie again', (
    tester,
  ) async {
    await tester.pumpWidget(_host(SampleMovies.two));
    await _search(tester, 'haunt');

    await _search(tester, '');

    _expectOnlyTitles(['The Haunting', 'Quiet Film']);
  });

  testWidgets('AC-12: a query matching nothing shows "No movies."', (
    tester,
  ) async {
    await tester.pumpWidget(_host(SampleMovies.two));

    await _search(tester, 'zzz');

    expect(find.text('No movies.'), findsOneWidget);
    expect(find.byType(MovieTile), findsNothing);
  });

  testWidgets('AC-13: new movies from the parent keep the current query', (
    tester,
  ) async {
    await tester.pumpWidget(_host(SampleMovies.two));
    await _search(tester, 'haunt');

    await tester.pumpWidget(_host([_alien, _hauntingAgain]));

    _expectOnlyTitles(['Haunted Hill']);
  });
}
