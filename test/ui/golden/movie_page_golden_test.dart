import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/screens/movie_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/scare_at.dart';
import 'app_harness.dart';
import 'small_test_text.dart';

const _surfaceSize = Size(360, 640);
final _movie = movieWithScaresAt('The Haunting', [seconds(5), seconds(65)]);

void main() {
  useSmallTestText();

  testWidgets('E-10: the movie screen is one page on the theme background', (
    tester,
  ) async {
    tester.view.physicalSize = _surfaceSize;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final app = AppHarness([_movie]);
    await app.pump(tester);

    await app.openMovie(tester, _movie.title);

    final page = find.byType(Scaffold);
    expect(page, findsOneWidget);
    expect(tester.widget<Scaffold>(page).backgroundColor, isNull);
    await expectLater(
      find.byType(MovieScreen),
      matchesGoldenFile('goldens/movie_page.png'),
    );
  });
}
