import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/screens/movies_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import 'golden_test_case.dart';

/// Matches no title in [SampleMovies.two], so the empty state shows.
const _queryWithNoMatch = 'Zombie';

const _textScales = {'1x': 1.0, '2x': 2.0};

/// Pumps the whole app at [textScale]. [SampleMovies.two] has a movie with a
/// year and one scare and a movie with no year and no scares.
Future<void> _pumpMovies(WidgetTester tester, double textScale) async {
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await AppHarness(SampleMovies.two).pump(tester);
  await tester.pumpAndSettle();
}

Future<void> _searchForNothing(WidgetTester tester) async {
  await tester.enterText(find.byType(SearchBar), _queryWithNoMatch);
  // Unfocused, so a blinking cursor can't make the image flaky.
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  expect(find.text(MoviesScreen.emptyTitle), findsOneWidget);
}

void main() {
  for (final MapEntry(key: scaleName, value: scale) in _textScales.entries) {
    testGolden(
      'AC-27, AC-28: the movie list at text scale $scaleName',
      goldenFile: 'goldens/movies_list_$scaleName.png',
      pumpState: (tester) => _pumpMovies(tester, scale),
    );

    testGolden(
      'AC-29, AC-30: the empty search at text scale $scaleName',
      goldenFile: 'goldens/movies_empty_$scaleName.png',
      pumpState: (tester) async {
        await _pumpMovies(tester, scale);
        await _searchForNothing(tester);
      },
    );
  }
}
