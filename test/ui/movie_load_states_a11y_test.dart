import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/domain/movie_load_failure.dart';
import 'package:jump_scare_app/ui/components/movie_list_loading_view.dart';
import 'package:jump_scare_app/ui/components/movie_load_error_view.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/fake_movie_reader.dart';
import '../fakes/pending_movie_reader.dart';
import '../fakes/sample_movies.dart';
import 'main_screen_harness.dart';

const _networkMessage =
    "Can't reach the movie server. Check your connection and try again.";

Future<void> _pumpFailed(WidgetTester tester, FakeMovieReader reader) async {
  await tester.pumpWidget(MainScreenHarness(reader));
  await tester.pump();
}

void main() {
  testWidgets('Retry reloads the movie list after a failure', (tester) async {
    final reader = FakeMovieReader.failing(const MovieNetworkFailure());
    await _pumpFailed(tester, reader);
    reader.returnNext(SampleMovies.two);

    await tester.tap(find.text(MovieLoadErrorView.retryLabel));
    await tester.pump();

    expect(reader.callCount, 2);
    expect(find.byType(MovieLoadErrorView), findsNothing);
    for (final movie in SampleMovies.two) {
      expect(find.text(movie.title), findsOneWidget);
    }
  });

  testWidgets('the Retry button is at least 48 by 48 dp', (tester) async {
    await _pumpFailed(
      tester,
      FakeMovieReader.failing(const MovieNetworkFailure()),
    );

    final size = tester.getSize(find.byType(FilledButton));

    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
  });

  testWidgets('screen readers announce the failure message', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpFailed(
      tester,
      FakeMovieReader.failing(const MovieNetworkFailure()),
    );

    expect(
      tester.getSemantics(find.text(_networkMessage)),
      isSemantics(label: _networkMessage, isLiveRegion: true),
    );
    semantics.dispose();
  });

  testWidgets('loading shows a progress indicator with a spoken label', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(MainScreenHarness(PendingMovieReader()));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.bySemanticsLabel(MovieListLoadingView.message), findsOneWidget);
    semantics.dispose();
  });
}
