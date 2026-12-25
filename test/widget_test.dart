import 'package:flutter_test/flutter_test.dart';

import 'fakes/sample_movies.dart';
import 'ui/app_harness.dart';

void main() {
  testWidgets('AC-2: MyApp renders the movie list from the injected reader', (
    tester,
  ) async {
    final app = AppHarness(SampleMovies.two);

    await app.pump(tester);

    expect(app.reader.callCount, 1);
    for (final movie in SampleMovies.two) {
      expect(find.text(movie.title), findsOneWidget);
    }
  });
}
