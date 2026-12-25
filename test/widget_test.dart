import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/main.dart';

import 'fakes/fake_movie_reader.dart';
import 'fakes/sample_movies.dart';

void main() {
  testWidgets('AC-2: MyApp renders the movie list from the injected reader',
      (tester) async {
    final reader = FakeMovieReader.returning(SampleMovies.two);

    await tester.pumpWidget(MyApp(movieReader: reader));
    await tester.pump();

    expect(reader.callCount, 1);
    for (final movie in SampleMovies.two) {
      expect(find.text(movie.title), findsOneWidget);
    }
  });
}
