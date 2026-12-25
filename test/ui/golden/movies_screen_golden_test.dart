import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import 'golden_test_case.dart';

/// Matches no title in [SampleMovies.two], so the empty view shows (E-1).
const _queryWithNoMatch = 'Zombie';

Future<void> _pumpMovies(WidgetTester tester) async {
  await AppHarness(SampleMovies.two).pump(tester);
  await tester.pumpAndSettle();
}

void main() {
  testGolden(
    'AC-1: the Movies tab lists the movies above the nav bar',
    goldenFile: 'goldens/movies_screen_list.png',
    pumpState: _pumpMovies,
  );

  testGolden(
    'AC-2, E-1: a search that matches nothing shows the empty view',
    goldenFile: 'goldens/movies_screen_empty_search.png',
    pumpState: (tester) async {
      await _pumpMovies(tester);
      await tester.enterText(find.byType(SearchBar), _queryWithNoMatch);
      // Unfocused, so a blinking cursor can't make the image flaky.
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      expect(find.text('No movies.'), findsOneWidget);
    },
  );
}
